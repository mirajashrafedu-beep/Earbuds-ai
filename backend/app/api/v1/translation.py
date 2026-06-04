from fastapi import APIRouter, Depends, HTTPException, status, UploadFile, File
from sqlalchemy.ext.asyncio import AsyncSession
from typing import List, Optional

from app.database import get_db
from app.models.user import User
from app.schemas.translation import (
    TranslationRequest,
    TranslationResponse,
    LanguageDetectionRequest,
    LanguageDetectionResponse,
    SupportedLanguagesResponse
)
from app.services.translation_service import TranslationService
from app.services.whisper_service import WhisperService
from app.services.tts_service import TTSService
from app.api.v1.auth import get_current_user
from app.config import settings

router = APIRouter()


@router.get("/languages", response_model=SupportedLanguagesResponse)
async def get_supported_languages():
    """Get list of supported languages"""
    return {
        "languages": settings.SUPPORTED_LANGUAGES,
        "count": len(settings.SUPPORTED_LANGUAGES)
    }


@router.post("/detect-language", response_model=LanguageDetectionResponse)
async def detect_language(
    request: LanguageDetectionRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Detect language from text"""
    translation_service = TranslationService(db)
    detected_language = await translation_service.detect_language(request.text)
    
    return {
        "detected_language": detected_language,
        "confidence": 0.95  # Placeholder
    }


@router.post("/text", response_model=TranslationResponse)
async def translate_text(
    request: TranslationRequest,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Translate text from source to target language"""
    translation_service = TranslationService(db)
    
    # Check user's daily limit
    usage_ok = await translation_service.check_usage_limit(current_user.id)
    if not usage_ok:
        raise HTTPException(
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            detail="Daily translation limit exceeded. Please upgrade your plan."
        )
    
    # Perform translation
    result = await translation_service.translate_text(
        text=request.text,
        source_language=request.source_language,
        target_language=request.target_language,
        user_id=current_user.id
    )
    
    return result


@router.post("/audio", response_model=TranslationResponse)
async def translate_audio(
    audio_file: UploadFile = File(...),
    source_language: Optional[str] = None,
    target_language: str = "en",
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Translate audio file"""
    translation_service = TranslationService(db)
    whisper_service = WhisperService()
    tts_service = TTSService()
    
    # Check user's daily limit
    usage_ok = await translation_service.check_usage_limit(current_user.id)
    if not usage_ok:
        raise HTTPException(
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            detail="Daily translation limit exceeded"
        )
    
    # Read audio file
    audio_data = await audio_file.read()
    
    # Step 1: Speech-to-Text
    stt_result = await whisper_service.transcribe(
        audio_data,
        language=source_language
    )
    
    source_text = stt_result["text"]
    detected_language = stt_result.get("language", source_language)
    
    # Step 2: Translate text
    translation_result = await translation_service.translate_text(
        text=source_text,
        source_language=detected_language,
        target_language=target_language,
        user_id=current_user.id
    )
    
    # Step 3: Text-to-Speech
    audio_url = await tts_service.synthesize(
        text=translation_result["translated_text"],
        language=target_language,
        user_id=current_user.id
    )
    
    return {
        **translation_result,
        "source_audio_url": None,  # Original audio
        "translated_audio_url": audio_url
    }


@router.post("/batch", response_model=List[TranslationResponse])
async def translate_batch(
    requests: List[TranslationRequest],
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Translate multiple texts in batch"""
    translation_service = TranslationService(db)
    
    # Check user's daily limit
    usage_ok = await translation_service.check_usage_limit(
        current_user.id,
        count=len(requests)
    )
    if not usage_ok:
        raise HTTPException(
            status_code=status.HTTP_429_TOO_MANY_REQUESTS,
            detail="Daily translation limit exceeded"
        )
    
    # Perform batch translation
    results = []
    for request in requests:
        result = await translation_service.translate_text(
            text=request.text,
            source_language=request.source_language,
            target_language=request.target_language,
            user_id=current_user.id
        )
        results.append(result)
    
    return results
