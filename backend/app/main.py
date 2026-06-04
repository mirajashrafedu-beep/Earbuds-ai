"""
AI Translation Earbuds Backend - Main Application
FastAPI server for real-time speech translation
"""
import logging
import os
import sys
from pathlib import Path

# Ensure the backend package root is importable when running with `python app/main.py`
ROOT_DIR = Path(__file__).resolve().parent.parent
if str(ROOT_DIR) not in sys.path:
    sys.path.insert(0, str(ROOT_DIR))

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.middleware.gzip import GZipMiddleware
from fastapi.responses import JSONResponse

from app.api.routes import router

# Configure logging
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)
logger = logging.getLogger(__name__)

# Initialize FastAPI app
app = FastAPI(
    title="AI Translation Earbuds API",
    description="Real-time speech translation backend with Whisper AI, Google Translate, and TTS",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
)

# CORS Middleware - use an explicit allowlist to avoid issues when credentials are sent from the browser
origins = [
    "http://localhost:3000",
    "http://127.0.0.1:3000",
    "http://localhost:8000",
    "http://127.0.0.1:8000",
    "http://localhost:5287",
]

# Also allow any localhost/127.0.0.1 origin on any port using a regex so
# development frontends that use random ports are accepted while still
# returning a concrete Access-Control-Allow-Origin header (required when
# allow_credentials=True).
allow_origin_regex = r"^https?://(localhost|127\.0\.0\.1)(:[0-9]+)?$"

app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_origin_regex=allow_origin_regex,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
    expose_headers=["*"],
)

# GZip compression
app.add_middleware(GZipMiddleware, minimum_size=1000)

# Include API routes
app.include_router(router, prefix="/api")


@app.get("/")
async def root():
    """Root endpoint"""
    return {
        "message": "AI Translation Earbuds API",
        "version": "1.0.0",
        "docs": "/docs",
        "endpoints": {
            "speech_to_text": "/api/speech-to-text",
            "translate": "/api/translate",
            "text_to_speech": "/api/text-to-speech",
            "translate_audio": "/api/translate-audio",
            "websocket": "/api/ws/translate",
            "languages": "/api/languages"
        }
    }


@app.on_event("startup")
async def startup_event():
    """Startup event"""
    logger.info("🚀 AI Translation Earbuds API starting...")
    logger.info("📚 API Documentation: http://localhost:8000/docs")
    logger.info("🔌 WebSocket endpoint: ws://localhost:8000/api/ws/translate")
    logger.info("🌐 CORS allowed origins: http://localhost:8000, http://127.0.0.1:8000, http://localhost:5287")


@app.on_event("shutdown")
async def shutdown_event():
    """Shutdown event"""
    logger.info("👋 AI Translation Earbuds API shutting down...")


@app.exception_handler(Exception)
async def global_exception_handler(request, exc):
    """Global exception handler"""
    logger.error(f"Global exception: {str(exc)}")
    return JSONResponse(
        status_code=500,
        content={
            "success": False,
            "error": str(exc)
        }
    )


if __name__ == "__main__":
    import uvicorn
    uvicorn.run(
        "app.main:app",
        host="0.0.0.0",
        port=8000,
        reload=True,
        log_level="info"
    )
