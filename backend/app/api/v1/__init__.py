from fastapi import APIRouter

from app.api.v1 import (
    admin,
    auth,
    categories,
    chat,
    config,
    favorites,
    listings,
    notifications,
    reports,
    reviews,
    saved_searches,
    uploads,
    users,
)

api_v1_router = APIRouter(prefix="/api/v1")
api_v1_router.include_router(config.router)
api_v1_router.include_router(auth.router)
api_v1_router.include_router(users.router)
api_v1_router.include_router(categories.router)
api_v1_router.include_router(listings.router)
api_v1_router.include_router(uploads.router)
api_v1_router.include_router(favorites.router)
api_v1_router.include_router(saved_searches.router)
api_v1_router.include_router(chat.router)
api_v1_router.include_router(reviews.router)
api_v1_router.include_router(reports.router)
api_v1_router.include_router(notifications.router)
api_v1_router.include_router(admin.router)
