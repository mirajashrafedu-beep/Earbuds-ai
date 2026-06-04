"""
API Routes for Translation Earbuds Backend
"""
from fastapi import APIRouter, UploadFile, File, HTTPException, WebSocket, WebSocketDisconnect, Form
from fastapi.responses import HTMLResponse
from typing import Optional, List
import base64
import uuid

from app.models.schemas import TranslateRequest, TTSRequest, LanguageDetectRequest
from app.services.whisper_service import WhisperService
from app.services.translation_service import TranslationService
from app.services.tts_service import TTSService
from app.services.websocket_manager import TranslationWebSocketManager
from app.config import settings

# Initialize services
whisper_service = WhisperService(model_size=settings.WHISPER_MODEL, device=settings.WHISPER_DEVICE)
translation_service = TranslationService()
tts_service = TTSService()
ws_manager = TranslationWebSocketManager(whisper_service, translation_service, tts_service)

# Create router
router = APIRouter()


# Health check
@router.get("/health")
async def health_check():
    """Health check endpoint"""
    return {
        "status": "healthy",
        "services": {
            "whisper": "ready",
            "translation": "ready",
            "tts": "ready"
        }
    }


# Speech-to-Text endpoint
@router.post("/speech-to-text")
async def speech_to_text(
    audio_file: UploadFile = File(...),
    language: Optional[str] = None
):
    """
    Convert speech to text using Whisper AI
    
    Args:
        audio_file: Audio file (WAV, MP3, M4A, etc.)
        language: Source language code (optional, auto-detect if not provided)
    
    Returns:
        JSON with transcribed text and metadata
    """
    try:
        # Read audio file
        audio_bytes = await audio_file.read()
        
        # Transcribe
        result = await whisper_service.transcribe(audio_bytes, language=language)
        
        return {
            "success": True,
            "text": result["text"],
            "language": result["language"],
            "duration": result["duration"],
            "segments": result.get("segments", [])
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# Translation endpoint
@router.post("/translate")
async def translate_text(request: TranslateRequest):
    """
    Translate text from source to target language
    
    Args:
        request: Translation request with text and languages
    
    Returns:
        JSON with translated text
    """
    try:
        result = await translation_service.translate(
            request.text,
            request.source_language,
            request.target_language
        )
        
        return {
            "success": True,
            **result
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# Text-to-Speech endpoint
@router.post("/text-to-speech")
async def text_to_speech(request: TTSRequest):
    """
    Convert text to speech audio
    
    Args:
        request: TTS request with text and language
    
    Returns:
        JSON with base64 encoded audio
    """
    try:
        # Synthesize audio
        audio_bytes = await tts_service.synthesize(
            request.text,
            language=request.language,
            voice=request.voice
        )
        
        # Encode to base64
        audio_base64 = base64.b64encode(audio_bytes).decode('utf-8')
        
        return {
            "success": True,
            "audio_data": audio_base64,
            "format": "mp3",
            "language": request.language
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# Complete translation pipeline
@router.post("/translate-audio")
async def translate_audio(
    audio_file: UploadFile = File(...),
    source_language: Optional[str] = None,
    target_language: str = "en"
):
    """
    Complete translation pipeline: Speech-to-Text → Translate → Text-to-Speech
    
    Args:
        audio_file: Input audio file
        source_language: Source language (auto-detect if not provided)
        target_language: Target language
    
    Returns:
        JSON with original text, translated text, and translated audio
    """
    try:
        # Read audio
        audio_bytes = await audio_file.read()
        
        # Step 1: Speech-to-Text
        stt_result = await whisper_service.transcribe(audio_bytes, language=source_language)
        source_text = stt_result["text"]
        detected_language = stt_result["language"]
        
        # Step 2: Translate
        translation_result = await translation_service.translate(
            source_text,
            detected_language,
            target_language
        )
        translated_text = translation_result["translated_text"]
        
        # Step 3: Text-to-Speech
        tts_audio = await tts_service.synthesize(translated_text, language=target_language)
        audio_base64 = base64.b64encode(tts_audio).decode('utf-8')
        
        return {
            "success": True,
            "original_text": source_text,
            "translated_text": translated_text,
            "source_language": detected_language,
            "target_language": target_language,
            "audio_data": audio_base64,
            "audio_format": "mp3"
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# Language detection
@router.post("/detect-language")
async def detect_language(request: LanguageDetectRequest):
    """
    Detect language of text
    
    Args:
        request: Text to analyze
    
    Returns:
        JSON with detected language
    """
    try:
        result = await translation_service.detect_language(request.text)
        
        return {
            "success": True,
            **result
        }
    
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# Get supported languages
@router.get("/languages")
async def get_supported_languages():
    """
    Get list of supported languages
    
    Returns:
        JSON with supported languages
    """
    return {
        "success": True,
        "languages": translation_service.get_supported_languages()
    }


# Simple HTML form page for manual testing / demo
@router.get("/form", response_class=HTMLResponse)
async def form_page():
    html = """
    <!doctype html>
    <html>
      <head>
        <meta charset="utf-8" />
        <title>Translation Earbuds - Test Form</title>
      </head>
      <body>
        <h1>Translation Earbuds - Test Form</h1>

        <h2>Text Translation</h2>
        <form method="post" action="/api/form/translate-text">
          <label>Source language (optional): <input name="source_language"/></label><br/>
          <label>Target language: <input name="target_language" value="en"/></label><br/>
          <label>Text:<br/><textarea name="text" rows="4" cols="60">Hello world</textarea></label><br/>
          <button type="submit">Translate Text</button>
        </form>

        <h2>Audio Translation (upload)</h2>
        <form method="post" action="/api/form/translate-audio" enctype="multipart/form-data">
          <label>Source language (optional): <input name="source_language"/></label><br/>
          <label>Target language: <input name="target_language" value="en"/></label><br/>
          <label>Audio file: <input type="file" name="audio_file" accept="audio/*"/></label><br/>
          <button type="submit">Translate Audio</button>
        </form>

      </body>
    </html>
    """
    return HTMLResponse(content=html)


# Form handler: translate text
@router.post("/form/translate-text", response_class=HTMLResponse)
async def form_translate_text(text: str = Form(...), source_language: Optional[str] = Form(None), target_language: str = Form(...)):
    try:
        result = await translation_service.translate(text, source_language, target_language)
        translated_text = result.get("translated_text") or result.get("translated") or ""
        html = f"""
        <html><body>
          <h1>Translation Result</h1>
          <p><strong>Original:</strong> {text}</p>
          <p><strong>Translated:</strong> {translated_text}</p>
          <p><a href='/api/form'>Back</a></p>
        </body></html>
        """
        return HTMLResponse(content=html)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# Form handler: translate uploaded audio (full pipeline)
@router.post("/form/translate-audio", response_class=HTMLResponse)
async def form_translate_audio(audio_file: UploadFile = File(...), source_language: Optional[str] = Form(None), target_language: str = Form("en")):
    try:
        audio_bytes = await audio_file.read()

        # Speech-to-text
        stt_result = await whisper_service.transcribe(audio_bytes, language=source_language)
        source_text = stt_result.get("text", "")
        detected_language = stt_result.get("language")

        # Translate
        translation_result = await translation_service.translate(source_text, detected_language, target_language)
        translated_text = translation_result.get("translated_text") or ""

        # Text-to-speech
        tts_audio = await tts_service.synthesize(translated_text, language=target_language)
        audio_b64 = base64.b64encode(tts_audio).decode('utf-8')

        html = f"""
        <html><body>
          <h1>Audio Translation Result</h1>
          <p><strong>Original text:</strong> {source_text}</p>
          <p><strong>Translated text:</strong> {translated_text}</p>
          <audio controls src="data:audio/mpeg;base64,{audio_b64}"></audio>
          <p><a href='/api/form'>Back</a></p>
        </body></html>
        """
        return HTMLResponse(content=html)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


# WebSocket endpoint for real-time translation
@router.websocket("/ws/translate")
async def websocket_translate(websocket: WebSocket):
    """
    WebSocket endpoint for real-time audio translation
    
    Protocol:
        Client sends:
            - {"type": "start_session", "source_language": "en", "target_language": "hi"}
            - {"type": "audio_chunk", "audio_data": "base64_encoded_audio"}
            - {"type": "end_session"}
        
        Server sends:
            - {"type": "session_started", ...}
            - {"type": "transcription", "text": "..."}
            - {"type": "translation", "translated_text": "..."}
            - {"type": "audio", "audio_data": "base64_encoded_audio"}
            - {"type": "complete"}
    """
    client_id = str(uuid.uuid4())
    
    try:
        await ws_manager.handle_connection(websocket, client_id)
    except WebSocketDisconnect:
        ws_manager.connection_manager.disconnect(client_id)
    except Exception as e:
        print(f"WebSocket error: {e}")
        ws_manager.connection_manager.disconnect(client_id)


# Get WebSocket connection stats
@router.get("/ws/stats")
async def websocket_stats():
    """Get WebSocket connection statistics"""
    return {
        "active_connections": ws_manager.connection_manager.get_active_connections_count()
    }
