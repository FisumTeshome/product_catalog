import uuid
from datetime import UTC, datetime
from decimal import Decimal
from typing import Any

from fastapi import APIRouter, Depends, Query, WebSocket, WebSocketDisconnect, status
from sqlalchemy import and_, or_, select, update
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy.orm import selectinload

from app.api.deps import _load_user_from_token, get_current_user
from app.core.config import get_settings
from app.core.errors import AppError
from app.core.rate_limit import rate_limiter
from app.db.session import AsyncSessionLocal, get_db
from app.models.chat import Conversation, Message
from app.models.community import Notification, Review
from app.models.listing import Listing
from app.models.user import Block, User
from app.schemas.chat import (
    ConversationCreateRequest,
    ConversationListingPreview,
    ConversationOut,
    MessageCreateRequest,
    MessageOut,
)
from app.schemas.common import MessageResponse
from app.schemas.user import UserPublicOut
from app.services.connection_manager import connection_manager
from app.services.push import get_push_service

router = APIRouter(tags=["Chat"])


async def _is_blocked_between(db: AsyncSession, user_a: uuid.UUID, user_b: uuid.UUID) -> bool:
    res = await db.execute(
        select(Block).where(
            or_(
                and_(Block.blocker_id == user_a, Block.blocked_id == user_b),
                and_(Block.blocker_id == user_b, Block.blocked_id == user_a),
            )
        )
    )
    return res.scalar_one_or_none() is not None


async def _load_conversation_full(
    db: AsyncSession, conversation_id: uuid.UUID
) -> Conversation | None:
    stmt = (
        select(Conversation)
        .options(
            selectinload(Conversation.listing).selectinload(Listing.images),
            selectinload(Conversation.buyer),
            selectinload(Conversation.seller),
        )
        .where(Conversation.id == conversation_id)
    )
    return (await db.execute(stmt)).scalar_one_or_none()


async def _serialize_conversation(
    db: AsyncSession,
    conv: Conversation,
    viewer_id: uuid.UUID,
) -> ConversationOut:
    images = list(conv.listing.images or []) if conv.listing else []
    cover = next((img for img in images if img.is_cover), images[0] if images else None)
    other = conv.seller if conv.buyer_id == viewer_id else conv.buyer
    unread = conv.buyer_unread_count if conv.buyer_id == viewer_id else conv.seller_unread_count
    blocked = await _is_blocked_between(db, conv.buyer_id, conv.seller_id)

    can_review = False
    if conv.buyer_id == viewer_id and conv.listing and conv.listing.status == "sold":
        existing_review = (
            await db.execute(
                select(Review.id).where(
                    Review.listing_id == conv.listing_id,
                    Review.reviewer_id == viewer_id,
                )
            )
        ).scalar_one_or_none()
        can_review = existing_review is None

    return ConversationOut(
        id=conv.id,
        listing=ConversationListingPreview(
            id=conv.listing.id,
            title=conv.listing.title,
            price=conv.listing.price,
            currency=conv.listing.currency,
            status=conv.listing.status,
            cover_thumbnail_url=cover.thumbnail_url if cover else None,
            seller_id=conv.listing.seller_id,
        ),
        buyer=UserPublicOut.model_validate(conv.buyer),
        seller=UserPublicOut.model_validate(conv.seller),
        other_user=UserPublicOut.model_validate(other),
        last_message_at=conv.last_message_at,
        last_message_preview=conv.last_message_preview,
        unread_count=unread,
        is_blocked=blocked,
        can_review=can_review,
        created_at=conv.created_at,
    )


def _message_preview(msg_type: str, body: str | None, offer_amount: Decimal | None) -> str:
    if msg_type == "image":
        return "📷 Sent an image"
    if msg_type == "offer" and offer_amount is not None:
        return f"💰 Made an offer: ${offer_amount:,.2f}"
    text = (body or "").strip()
    return text[:220] if text else "New message"


async def _persist_and_broadcast_message(
    db: AsyncSession,
    conv: Conversation,
    sender: User,
    *,
    message_type: str,
    body: str | None = None,
    image_url: str | None = None,
    offer_amount: Decimal | None = None,
    client_temp_id: str | None = None,
) -> Message:
    settings = get_settings()
    rate_limiter.check(
        key=f"chat_msg:{sender.id}",
        limit=settings.chat_rate_limit_per_minute,
        window_seconds=60,
    )

    if sender.id not in (conv.buyer_id, conv.seller_id):
        raise AppError("forbidden", "You are not a participant in this conversation.", 403)

    recipient_id = conv.seller_id if sender.id == conv.buyer_id else conv.buyer_id
    if await _is_blocked_between(db, sender.id, recipient_id):
        raise AppError("user_blocked", "Messaging is unavailable because a user is blocked.", 403)

    now = datetime.now(UTC)
    recipient_online = connection_manager.is_user_online(recipient_id)

    msg = Message(
        conversation_id=conv.id,
        sender_id=sender.id,
        message_type=message_type,
        body=body.strip() if body else None,
        image_url=image_url,
        offer_amount=offer_amount,
        status="delivered" if recipient_online else "sent",
        client_temp_id=client_temp_id,
        created_at=now,
        delivered_at=now if recipient_online else None,
    )
    db.add(msg)

    preview = _message_preview(message_type, body, offer_amount)
    conv.last_message_at = now
    conv.last_message_preview = preview
    if recipient_id == conv.buyer_id:
        conv.buyer_unread_count += 1
    else:
        conv.seller_unread_count += 1

    # Record in-app notification for recipient
    db.add(
        Notification(
            user_id=recipient_id,
            type="new_message",
            title=f"New message from {sender.full_name}",
            body=preview,
            data={
                "conversation_id": str(conv.id),
                "listing_id": str(conv.listing_id),
            },
        )
    )

    await db.commit()
    await db.refresh(msg)

    msg_dict = MessageOut.model_validate(msg).model_dump(mode="json")
    await connection_manager.send_to_user(
        recipient_id,
        {"type": "message.new", "conversation_id": str(conv.id), "message": msg_dict},
    )
    await connection_manager.send_to_user(
        sender.id,
        {"type": "message.ack", "conversation_id": str(conv.id), "message": msg_dict},
    )

    # Trigger push notification (FCM / dev console)
    await get_push_service().notify_user(
        db=db,
        user_id=recipient_id,
        title=f"{sender.full_name} on Bazaar",
        body=preview,
        data={"conversation_id": str(conv.id), "listing_id": str(conv.listing_id)},
    )
    return msg


async def _mark_conversation_read(
    db: AsyncSession,
    conv: Conversation,
    reader_id: uuid.UUID,
) -> int:
    now = datetime.now(UTC)
    other_id = conv.seller_id if reader_id == conv.buyer_id else conv.buyer_id
    res = await db.execute(
        update(Message)
        .where(
            Message.conversation_id == conv.id,
            Message.sender_id == other_id,
            Message.status != "read",
        )
        .values(
            status="read",
            delivered_at=now,
            read_at=now,
        )
        .returning(Message.id)
    )
    updated_ids = [str(r[0]) for r in res.all()]
    if reader_id == conv.buyer_id:
        conv.buyer_unread_count = 0
    else:
        conv.seller_unread_count = 0
    await db.commit()

    if updated_ids:
        await connection_manager.send_to_user(
            other_id,
            {
                "type": "message.status",
                "conversation_id": str(conv.id),
                "message_ids": updated_ids,
                "status": "read",
                "read_at": now.isoformat(),
            },
        )
    return len(updated_ids)


@router.get("/conversations", response_model=list[ConversationOut])
async def list_conversations(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> list[ConversationOut]:
    stmt = (
        select(Conversation)
        .options(
            selectinload(Conversation.listing).selectinload(Listing.images),
            selectinload(Conversation.buyer),
            selectinload(Conversation.seller),
        )
        .where(
            or_(
                Conversation.buyer_id == current_user.id,
                Conversation.seller_id == current_user.id,
            )
        )
        .order_by(Conversation.last_message_at.desc())
    )
    convs = list((await db.execute(stmt)).scalars().all())
    return [await _serialize_conversation(db, c, current_user.id) for c in convs]


@router.post(
    "/conversations",
    response_model=ConversationOut,
    status_code=status.HTTP_201_CREATED,
)
async def start_or_get_conversation(
    payload: ConversationCreateRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> ConversationOut:
    listing = (
        await db.execute(
            select(Listing)
            .options(selectinload(Listing.images))
            .where(Listing.id == payload.listing_id)
        )
    ).scalar_one_or_none()
    if listing is None or listing.status in ("draft", "removed"):
        raise AppError("listing_not_found", "Listing not found.", status_code=404)
    if listing.seller_id == current_user.id:
        raise AppError("cannot_chat_self", "You cannot start a chat on your own listing.", 400)
    if await _is_blocked_between(db, current_user.id, listing.seller_id):
        raise AppError("user_blocked", "Cannot message this seller.", status_code=403)

    existing = (
        await db.execute(
            select(Conversation).where(
                Conversation.listing_id == listing.id,
                Conversation.buyer_id == current_user.id,
                Conversation.seller_id == listing.seller_id,
            )
        )
    ).scalar_one_or_none()

    if existing is None:
        conv = Conversation(
            listing_id=listing.id,
            buyer_id=current_user.id,
            seller_id=listing.seller_id,
            last_message_at=datetime.now(UTC),
        )
        db.add(conv)
        await db.commit()
        await db.refresh(conv)
    else:
        conv = existing

    if payload.offer_amount is not None:
        await _persist_and_broadcast_message(
            db,
            conv,
            current_user,
            message_type="offer",
            body=payload.initial_message,
            offer_amount=payload.offer_amount,
        )
    elif payload.initial_message:
        await _persist_and_broadcast_message(
            db,
            conv,
            current_user,
            message_type="text",
            body=payload.initial_message,
        )

    full = await _load_conversation_full(db, conv.id)
    assert full is not None
    return await _serialize_conversation(db, full, current_user.id)


@router.get("/conversations/{conversation_id}", response_model=ConversationOut)
async def get_conversation(
    conversation_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> ConversationOut:
    conv = await _load_conversation_full(db, conversation_id)
    if conv is None:
        raise AppError("conversation_not_found", "Conversation not found.", status_code=404)
    if current_user.id not in (conv.buyer_id, conv.seller_id):
        raise AppError("forbidden", "You do not have access to this conversation.", 403)
    return await _serialize_conversation(db, conv, current_user.id)


@router.get("/conversations/{conversation_id}/messages", response_model=list[MessageOut])
async def list_messages(
    conversation_id: uuid.UUID,
    before: datetime | None = Query(default=None),
    limit: int = Query(default=50, ge=1, le=100),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> list[MessageOut]:
    conv = (
        await db.execute(select(Conversation).where(Conversation.id == conversation_id))
    ).scalar_one_or_none()
    if conv is None:
        raise AppError("conversation_not_found", "Conversation not found.", status_code=404)
    if current_user.id not in (conv.buyer_id, conv.seller_id):
        raise AppError("forbidden", "You do not have access to this conversation.", 403)

    stmt = select(Message).where(Message.conversation_id == conversation_id)
    if before is not None:
        stmt = stmt.where(Message.created_at < before)
    stmt = stmt.order_by(Message.created_at.desc()).limit(limit)
    rows = list((await db.execute(stmt)).scalars().all())
    rows.reverse()  # Chronological order for display
    return [MessageOut.model_validate(m) for m in rows]


@router.post(
    "/conversations/{conversation_id}/messages",
    response_model=MessageOut,
    status_code=status.HTTP_201_CREATED,
)
async def send_message_rest(
    conversation_id: uuid.UUID,
    payload: MessageCreateRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageOut:
    """REST fallback for sending messages when WebSocket is disconnected."""
    conv = (
        await db.execute(select(Conversation).where(Conversation.id == conversation_id))
    ).scalar_one_or_none()
    if conv is None:
        raise AppError("conversation_not_found", "Conversation not found.", status_code=404)

    msg = await _persist_and_broadcast_message(
        db,
        conv,
        current_user,
        message_type=payload.message_type,
        body=payload.body,
        image_url=payload.image_url,
        offer_amount=payload.offer_amount,
        client_temp_id=payload.client_temp_id,
    )
    return MessageOut.model_validate(msg)


@router.post("/conversations/{conversation_id}/read", response_model=MessageResponse)
async def mark_read_rest(
    conversation_id: uuid.UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
) -> MessageResponse:
    conv = (
        await db.execute(select(Conversation).where(Conversation.id == conversation_id))
    ).scalar_one_or_none()
    if conv is None:
        raise AppError("conversation_not_found", "Conversation not found.", status_code=404)
    if current_user.id not in (conv.buyer_id, conv.seller_id):
        raise AppError("forbidden", "You do not have access to this conversation.", 403)
    count = await _mark_conversation_read(db, conv, current_user.id)
    return MessageResponse(message=f"Marked {count} messages as read.")


@router.websocket("/ws/chat")
async def websocket_chat(websocket: WebSocket) -> None:
    """JWT-authenticated real-time WebSocket chat endpoint.

    Accepts `?token=<access_jwt>` (for browser WebSocket compatibility) or an
    initial `{"type": "auth", "token": "<access_jwt>"}` message after connect.
    """
    await websocket.accept()

    token = websocket.query_params.get("token")
    if not token:
        try:
            auth_frame = await websocket.receive_json()
            if isinstance(auth_frame, dict) and auth_frame.get("type") == "auth":
                token = str(auth_frame.get("token") or "")
        except Exception:
            await websocket.close(code=4401)
            return

    if not token:
        await websocket.send_json(
            {"type": "error", "code": "unauthorized", "message": "Missing token."}
        )
        await websocket.close(code=4401)
        return

    async with AsyncSessionLocal() as db:
        try:
            user = await _load_user_from_token(token, db)
        except AppError as exc:
            await websocket.send_json({"type": "error", "code": exc.code, "message": exc.message})
            await websocket.close(code=4401)
            return
        user_id = user.id

    await connection_manager.connect(user_id, websocket)
    await websocket.send_json({"type": "connected", "user_id": str(user_id)})

    try:
        while True:
            raw: Any = await websocket.receive_json()
            if not isinstance(raw, dict):
                continue
            event_type = str(raw.get("type") or "")

            if event_type == "ping":
                await websocket.send_json({"type": "pong"})
                continue

            conv_id_raw = raw.get("conversation_id")
            if not conv_id_raw:
                await websocket.send_json(
                    {"type": "error", "code": "bad_request", "message": "Missing conversation_id."}
                )
                continue
            try:
                conv_id = uuid.UUID(str(conv_id_raw))
            except ValueError:
                await websocket.send_json(
                    {"type": "error", "code": "bad_request", "message": "Invalid conversation_id."}
                )
                continue

            async with AsyncSessionLocal() as db:
                conv = (
                    await db.execute(select(Conversation).where(Conversation.id == conv_id))
                ).scalar_one_or_none()
                if conv is None or user_id not in (conv.buyer_id, conv.seller_id):
                    await websocket.send_json(
                        {
                            "type": "error",
                            "code": "forbidden",
                            "message": "Conversation unavailable.",
                        }
                    )
                    continue

                other_id = conv.seller_id if user_id == conv.buyer_id else conv.buyer_id

                if event_type in ("typing.start", "typing.stop"):
                    await connection_manager.send_to_user(
                        other_id,
                        {
                            "type": "typing",
                            "conversation_id": str(conv.id),
                            "user_id": str(user_id),
                            "is_typing": event_type == "typing.start",
                        },
                    )
                elif event_type == "message.read":
                    await _mark_conversation_read(db, conv, user_id)
                elif event_type == "message.delivered":
                    msg_id_raw = raw.get("message_id")
                    if msg_id_raw:
                        try:
                            msg_uuid = uuid.UUID(str(msg_id_raw))
                            now = datetime.now(UTC)
                            await db.execute(
                                update(Message)
                                .where(
                                    Message.id == msg_uuid,
                                    Message.conversation_id == conv.id,
                                    Message.status == "sent",
                                )
                                .values(status="delivered", delivered_at=now)
                            )
                            await db.commit()
                            await connection_manager.send_to_user(
                                other_id,
                                {
                                    "type": "message.status",
                                    "conversation_id": str(conv.id),
                                    "message_ids": [str(msg_uuid)],
                                    "status": "delivered",
                                },
                            )
                        except ValueError:
                            pass
                elif event_type == "message.send":
                    try:
                        req = MessageCreateRequest(
                            message_type=raw.get("message_type", "text"),
                            body=raw.get("body"),
                            image_url=raw.get("image_url"),
                            offer_amount=raw.get("offer_amount"),
                            client_temp_id=raw.get("client_temp_id"),
                        )
                        sender_obj = (
                            await db.execute(select(User).where(User.id == user_id))
                        ).scalar_one()
                        await _persist_and_broadcast_message(
                            db,
                            conv,
                            sender_obj,
                            message_type=req.message_type,
                            body=req.body,
                            image_url=req.image_url,
                            offer_amount=req.offer_amount,
                            client_temp_id=req.client_temp_id,
                        )
                    except AppError as exc:
                        await websocket.send_json(
                            {"type": "error", "code": exc.code, "message": exc.message}
                        )
                    except Exception as exc:
                        await websocket.send_json(
                            {"type": "error", "code": "validation_error", "message": str(exc)}
                        )
    except WebSocketDisconnect:
        pass
    finally:
        await connection_manager.disconnect(user_id, websocket)
