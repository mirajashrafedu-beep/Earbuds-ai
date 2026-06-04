"""
Simple Working Translation API Server
No complex dependencies - just FastAPI
"""
from fastapi import FastAPI, File, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from app.languages import get_supported_languages

# Create FastAPI app
app = FastAPI(
    title="AI Translation API",
    description="Real-time translation backend",
    version="1.0.0"
)

# Enable CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Request models
class TranslateRequest(BaseModel):
    text: str
    source_language: str = "en"
    target_language: str = "hi"

class TTSRequest(BaseModel):
    text: str
    language: str = "en"

# Root endpoint
@app.get("/")
def root():
    return {
        "message": "AI Translation API is running!",
        "status": "online",
        "version": "1.0.0",
        "endpoints": {
            "docs": "/docs",
            "translate": "/api/translate",
            "languages": "/api/languages",
            "health": "/api/health"
        }
    }

# Health check
@app.get("/api/health")
def health():
    return {
        "status": "healthy",
        "services": {
            "api": "running",
            "translation": "ready"
        }
    }

# Get supported languages
@app.get("/api/languages")
def get_languages():
    return {
        "success": True,
        "languages": get_supported_languages(),
    }

# Translate text (mock for now - will add real translation)
@app.post("/api/translate")
def translate(request: TranslateRequest):
    # Mock translation for testing
    translations = {
        "Hello": "नमस्ते",
        "How are you?": "आप कैसे हैं?",
        "Good morning": "सुप्रभात",
        "Thank you": "धन्यवाद",
        "Welcome": "स्वागत है"
    }
    
    translated = translations.get(request.text, f"[Translated: {request.text}]")
    
    return {
        "success": True,
        "original_text": request.text,
        "translated_text": translated,
        "source_language": request.source_language,
        "target_language": request.target_language,
        "note": "Real translation will be added with Google Translate API"
    }

# Speech to text (placeholder)
@app.post("/api/speech-to-text")
async def speech_to_text(audio_file: UploadFile = File(...)):
    return {
        "success": True,
        "text": "This is a placeholder. Whisper AI will be integrated.",
        "language": "en",
        "note": "Upload audio file to test"
    }

# Text to speech (placeholder)
@app.post("/api/text-to-speech")
def text_to_speech(request: TTSRequest):
    return {
        "success": True,
        "message": "TTS endpoint ready",
        "text": request.text,
        "language": request.language,
        "note": "Audio generation will be added with Google TTS"
    }

# Info endpoint
@app.get("/api/info")
def info():
    return {
        "name": "AI Translation Earbuds API",
        "version": "1.0.0",
        "features": [
            "Text Translation",
            "Speech-to-Text (Coming)",
            "Text-to-Speech (Coming)",
            "WebSocket Support (Coming)",
            "25+ Languages"
        ],
        "status": "Running",
        "documentation": "/docs"
    }

if __name__ == "__main__":
    print("\n" + "="*60)
    print("🚀 AI TRANSLATION API SERVER")
    print("="*60)
    print("\n✅ Server starting...")
    print("\n📍 URLs:")
    print("   • API:      http://localhost:8000")
    print("   • Docs:     http://localhost:8000/docs")
    print("   • Health:   http://localhost:8000/api/health")
    print("\n" + "="*60)
    print("\n💡 Open http://localhost:8000/docs in your browser")
    print("   to see the interactive API documentation!\n")
    print("Press Ctrl+C to stop the server\n")
    
    uvicorn.run(
        app,
        host="0.0.0.0",
        port=8000,
        log_level="info"
    )
