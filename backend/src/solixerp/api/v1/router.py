from fastapi import APIRouter

from solixerp.shared.db import check_db_connection

api_router = APIRouter()


@api_router.get("/core/ping", tags=["core"])
def core_ping() -> dict[str, str]:
    return {"message": "core-ready"}


@api_router.get("/core/health/db", tags=["core"])
async def health_db() -> dict[str, str]:
    db_ok = await check_db_connection()
    return {
        "status": "ok" if db_ok else "error",
        "database": "connected" if db_ok else "disconnected",
    }
