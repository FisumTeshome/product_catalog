import pytest
from fastapi.testclient import TestClient
from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.main import app
from tests.conftest import register_and_auth, seed_test_categories


@pytest.mark.asyncio
async def test_chat_rest_fallback_deduplication_and_blocking(
    client: AsyncClient,
    db_session: AsyncSession,
) -> None:
    cats = await seed_test_categories(db_session)
    seller = await register_and_auth(
        client, email="chatseller@example.com", full_name="Chat Seller"
    )
    buyer = await register_and_auth(client, email="chatbuyer@example.com", full_name="Chat Buyer")

    listing_resp = await client.post(
        "/api/v1/listings",
        headers=seller["headers"],
        json={
            "category_id": str(cats["electronics"].id),
            "title": "Bose QuietComfort Earbuds",
            "description": "Clean earbuds with wireless charging case and extra tips.",
            "price": "160.00",
            "negotiable": True,
            "city": "Austin",
            "contact_name": "Chat Seller",
        },
    )
    listing_id = listing_resp.json()["id"]

    # Buyer starts conversation with initial text message
    c1 = await client.post(
        "/api/v1/conversations",
        headers=buyer["headers"],
        json={"listing_id": listing_id, "initial_message": "Is this still available?"},
    )
    assert c1.status_code == 201
    conv_id = c1.json()["id"]

    # Calling POST /conversations again returns the SAME conversation (1 per listing+buyer+seller)
    c2 = await client.post(
        "/api/v1/conversations",
        headers=buyer["headers"],
        json={"listing_id": listing_id},
    )
    assert c2.status_code == 201
    assert c2.json()["id"] == conv_id

    # Buyer sends an offer via REST fallback
    offer_resp = await client.post(
        f"/api/v1/conversations/{conv_id}/messages",
        headers=buyer["headers"],
        json={"message_type": "offer", "body": "Cash pickup today", "offer_amount": "140.00"},
    )
    assert offer_resp.status_code == 201
    assert offer_resp.json()["message_type"] == "offer"

    # Seller sees unread count = 2, then marks read -> unread count = 0
    seller_convs = await client.get("/api/v1/conversations", headers=seller["headers"])
    assert seller_convs.status_code == 200
    assert seller_convs.json()[0]["unread_count"] == 2

    read_resp = await client.post(
        f"/api/v1/conversations/{conv_id}/read", headers=seller["headers"]
    )
    assert read_resp.status_code == 200

    msgs = await client.get(f"/api/v1/conversations/{conv_id}/messages", headers=buyer["headers"])
    assert msgs.status_code == 200
    assert len(msgs.json()) == 2
    assert all(m["status"] == "read" for m in msgs.json())

    # Seller blocks buyer -> buyer can no longer send messages
    block_resp = await client.post(
        f"/api/v1/blocks/{buyer['user']['id']}", headers=seller["headers"]
    )
    assert block_resp.status_code == 201

    blocked_send = await client.post(
        f"/api/v1/conversations/{conv_id}/messages",
        headers=buyer["headers"],
        json={"message_type": "text", "body": "Hello?"},
    )
    assert blocked_send.status_code == 403
    assert blocked_send.json()["error"]["code"] == "user_blocked"


@pytest.mark.asyncio
async def test_websocket_real_time_chat_delivery_and_typing(
    client: AsyncClient,
    db_session: AsyncSession,
) -> None:
    cats = await seed_test_categories(db_session)
    seller = await register_and_auth(client, email="wsseller@example.com", full_name="WS Seller")
    buyer = await register_and_auth(client, email="wsbuyer@example.com", full_name="WS Buyer")

    listing_resp = await client.post(
        "/api/v1/listings",
        headers=seller["headers"],
        json={
            "category_id": str(cats["sports"].id),
            "title": "Road Bike Helmet Medium",
            "description": "MIPS certified road cycling helmet, matte black, never crashed.",
            "price": "75.00",
            "city": "Denver",
            "contact_name": "WS Seller",
        },
    )
    listing_id = listing_resp.json()["id"]

    conv_resp = await client.post(
        "/api/v1/conversations",
        headers=buyer["headers"],
        json={"listing_id": listing_id},
    )
    conv_id = conv_resp.json()["id"]

    # Real-time WebSocket test with two simultaneous authenticated sockets
    with (
        TestClient(app) as sync_client,
        sync_client.websocket_connect(
            f"/api/v1/ws/chat?token={seller['access_token']}"
        ) as ws_seller,
        sync_client.websocket_connect(f"/api/v1/ws/chat?token={buyer['access_token']}") as ws_buyer,
    ):
        assert ws_seller.receive_json()["type"] == "connected"
        assert ws_buyer.receive_json()["type"] == "connected"

        # Buyer sends typing indicator -> Seller receives it immediately
        ws_buyer.send_json({"type": "typing.start", "conversation_id": conv_id})
        typing_evt = ws_seller.receive_json()
        assert typing_evt["type"] == "typing"
        assert typing_evt["is_typing"] is True

        # Buyer sends real-time chat message -> persisted in Postgres & pushed to both
        ws_buyer.send_json(
            {
                "type": "message.send",
                "conversation_id": conv_id,
                "message_type": "text",
                "body": "Can we meet at Union Station?",
                "client_temp_id": "tmp-123",
            }
        )
        ack = ws_buyer.receive_json()
        assert ack["type"] == "message.ack"
        assert ack["message"]["client_temp_id"] == "tmp-123"
        assert ack["message"]["status"] == "delivered"

        incoming = ws_seller.receive_json()
        assert incoming["type"] == "message.new"
        assert incoming["message"]["body"] == "Can we meet at Union Station?"

        # Seller marks conversation read via WS -> Buyer receives read receipt
        ws_seller.send_json({"type": "message.read", "conversation_id": conv_id})
        status_evt = ws_buyer.receive_json()
        assert status_evt["type"] == "message.status"
        assert status_evt["status"] == "read"
