from pydantic import BaseModel
from typing import Optional


class TranslateRequest(BaseModel):
    text: str
    source_language: str
    target_language: str


class TTSRequest(BaseModel):
    text: str
    language: str = "en"
    voice: Optional[str] = None


class LanguageDetectRequest(BaseModel):
    text: str


class TranslateAudioRequest(BaseModel):
    source_language: Optional[str] = None
    target_language: str = "en"
