import logging
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse

from solixerp.api.v1.router import api_router
from solixerp.core.exceptions import (
    SolixERPException,
    solixerp_exception_handler,
    validation_exception_handler,
    generic_exception_handler,
)
from solixerp.core.config.settings import settings

logging.basicConfig(
    level=logging.DEBUG if settings.debug else logging.INFO,
    format="%(asctime)s - %(name)s - %(levelname)s - %(message)s",
)

logger = logging.getLogger(__name__)


@asynccontextmanager
async def lifespan(app: FastAPI):
    logger.info(f"Starting SolixERP API - Environment: {settings.app_env}")
    yield
    logger.info("Shutting down SolixERP API")


app = FastAPI(
    title="SolixERP API",
    version="1.0.0",
    debug=settings.debug,
    lifespan=lifespan,
)

app.include_router(api_router, prefix="/api/v1")

app.add_exception_handler(SolixERPException, solixerp_exception_handler)
app.add_exception_handler(RequestValidationError, validation_exception_handler)
app.add_exception_handler(Exception, generic_exception_handler)


@app.get("/health")
async def health() -> dict[str, str]:
    return {"status": "ok", "app": settings.app_name}
