import time
from abc import ABC, abstractmethod
from collections import defaultdict, deque

from app.core.errors import AppError


class BaseRateLimiter(ABC):
    """Rate limiter abstraction (default InMemory; swap to Redis for multi-instance)."""

    @abstractmethod
    def check(self, key: str, limit: int, window_seconds: int) -> None:
        """Raise AppError(429) if the caller exceeded the limit."""

    @abstractmethod
    def reset(self) -> None:
        """Clear stored rate-limit counters (primarily for tests)."""


class InMemoryRateLimiter(BaseRateLimiter):
    def __init__(self) -> None:
        self._buckets: dict[str, deque[float]] = defaultdict(deque)

    def check(self, key: str, limit: int, window_seconds: int) -> None:
        now = time.monotonic()
        cutoff = now - window_seconds
        bucket = self._buckets[key]
        while bucket and bucket[0] <= cutoff:
            bucket.popleft()
        if len(bucket) >= limit:
            retry_after = max(1, int(window_seconds - (now - bucket[0])))
            raise AppError(
                code="rate_limited",
                message="Too many requests. Please slow down and try again shortly.",
                status_code=429,
                details={"retry_after_seconds": retry_after},
            )
        bucket.append(now)

    def reset(self) -> None:
        self._buckets.clear()


rate_limiter: BaseRateLimiter = InMemoryRateLimiter()
