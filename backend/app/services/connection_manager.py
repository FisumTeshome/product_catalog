import asyncio
import logging
import uuid
from abc import ABC, abstractmethod
from collections import defaultdict
from typing import Any

from fastapi import WebSocket

logger = logging.getLogger("bazaar.ws")


class BaseConnectionManager(ABC):
    """Abstract WebSocket connection manager.

    Default implementation stores sockets in memory for single-instance deployment.
    For multi-instance horizontal scaling, implement a RedisPubSubConnectionManager
    subclass that publishes events to per-user Redis channels (`ws:user:{user_id}`)
    and fans out received events to locally connected sockets.
    """

    @abstractmethod
    async def connect(self, user_id: uuid.UUID, websocket: WebSocket) -> None:
        """Register an authenticated WebSocket for a user."""

    @abstractmethod
    async def disconnect(self, user_id: uuid.UUID, websocket: WebSocket) -> None:
        """Remove a closed WebSocket."""

    @abstractmethod
    async def send_to_user(self, user_id: uuid.UUID, event: dict[str, Any]) -> bool:
        """Deliver a JSON event to all active connections of user_id. Returns True if delivered."""

    @abstractmethod
    def is_user_online(self, user_id: uuid.UUID) -> bool:
        """Return True if the user has at least one active connection."""


class InMemoryConnectionManager(BaseConnectionManager):
    def __init__(self) -> None:
        self._connections: dict[uuid.UUID, set[WebSocket]] = defaultdict(set)
        self._lock = asyncio.Lock()

    async def connect(self, user_id: uuid.UUID, websocket: WebSocket) -> None:
        async with self._lock:
            self._connections[user_id].add(websocket)

    async def disconnect(self, user_id: uuid.UUID, websocket: WebSocket) -> None:
        async with self._lock:
            sockets = self._connections.get(user_id)
            if sockets:
                sockets.discard(websocket)
                if not sockets:
                    self._connections.pop(user_id, None)

    async def send_to_user(self, user_id: uuid.UUID, event: dict[str, Any]) -> bool:
        async with self._lock:
            sockets = list(self._connections.get(user_id, set()))
        if not sockets:
            return False

        delivered = False
        stale: list[WebSocket] = []
        for ws in sockets:
            try:
                await ws.send_json(event)
                delivered = True
            except Exception:
                stale.append(ws)
        for ws in stale:
            await self.disconnect(user_id, ws)
        return delivered

    def is_user_online(self, user_id: uuid.UUID) -> bool:
        return bool(self._connections.get(user_id))


connection_manager: BaseConnectionManager = InMemoryConnectionManager()
