"""WhisperService for speech transcription and language detection."""

import asyncio
import logging
import os
from datetime import datetime
from typing import Any, Dict, Optional

import whisper

from app.services.audio_utils import save_audio_bytes_to_temp_file, cleanup_temp_file
from app.config import settings

logger = logging.getLogger(__name__)


class WhisperService:
    def __init__(self, model_size: str = "tiny", device: str = "cpu"):
        self.model_size = model_size
        self.device = device
        self._model = None

    @property
    def model(self):
        if self._model is None:
            logger.info(f"Loading Whisper model '{self.model_size}' on device '{self.device}'...")
            self._model = whisper.load_model(self.model_size, device=self.device)
            logger.info(f"Whisper model '{self.model_size}' loaded successfully!")
        return self._model

    async def _run_blocking(self, fn, *args, **kwargs):
        loop = asyncio.get_running_loop()
        return await loop.run_in_executor(None, lambda: fn(*args, **kwargs))

    async def transcribe(self, audio_data: bytes, language: Optional[str] = None) -> Dict[str, Any]:
        temp_path = save_audio_bytes_to_temp_file(audio_data, suffix=".wav")
        try:
            result = await self._run_blocking(
                self.model.transcribe,
                temp_path,
                language=language,
                task="transcribe",
                temperature=0.0,
                best_of=1,
                beam_size=5,
            )

            text = result.get("text", "").strip()
            segments = result.get("segments", [])
            detected_language = result.get("language", language or result.get("language", "en"))
            duration = float(result.get("duration", 0.0)) if result.get("duration") is not None else 0.0

            return {
                "text": text,
                "language": detected_language,
                "segments": segments,
                "duration": duration,
                "raw": result,
            }

        finally:
            cleanup_temp_file(temp_path)

    async def detect_language(self, audio_data: bytes) -> Dict[str, Any]:
        temp_path = save_audio_bytes_to_temp_file(audio_data, suffix=".wav")
        try:
            audio = whisper.load_audio(temp_path)
            audio = whisper.pad_or_trim(audio)
            mel = whisper.log_mel_spectrogram(audio).to(self.model.device)

            result = await self._run_blocking(self.model.detect_language, mel)
            if isinstance(result, tuple) and len(result) == 2:
                _, probs = result
            else:
                probs = result

            language = max(probs, key=probs.get) if isinstance(probs, dict) else "en"
            confidence = float(probs.get(language, 0.0)) if isinstance(probs, dict) else 0.0

            return {
                "language": language,
                "confidence": confidence,
            }

        finally:
            cleanup_temp_file(temp_path)
