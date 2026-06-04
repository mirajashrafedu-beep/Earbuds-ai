"""Text-to-Speech service supporting Google TTS and ElevenLabs."""

import asyncio
import io
import logging
from typing import Dict, Optional

from gtts import gTTS

from app.languages import get_language_map

try:
    from elevenlabs import set_api_key, generate, voices
    ELEVENLABS_AVAILABLE = True
except ImportError:
    ELEVENLABS_AVAILABLE = False

logger = logging.getLogger(__name__)


class TTSService:
    def __init__(self, use_elevenlabs: bool = False, elevenlabs_api_key: Optional[str] = None):
        self.use_elevenlabs = use_elevenlabs and bool(elevenlabs_api_key) and ELEVENLABS_AVAILABLE
        self.elevenlabs_api_key = elevenlabs_api_key
        if self.use_elevenlabs and self.elevenlabs_api_key:
            set_api_key(self.elevenlabs_api_key)
            logger.info("Configured ElevenLabs TTS service")

    async def _run_blocking(self, fn, *args, **kwargs):
        loop = asyncio.get_running_loop()
        return await loop.run_in_executor(None, lambda: fn(*args, **kwargs))

    async def synthesize(self, text: str, language: str = "en", voice: Optional[str] = None) -> bytes:
        if self.use_elevenlabs:
            return await self._run_blocking(self._synthesize_elevenlabs, text, language, voice)
        return await self._run_blocking(self._synthesize_gtts, text, language)

    def _synthesize_gtts(self, text: str, language: str = "en") -> bytes:
        try:
            if not language:
                language = "en"
            tts = gTTS(text=text, lang=language)
            output = io.BytesIO()
            tts.write_to_fp(output)
            return output.getvalue()
        except Exception as e:
            logger.warning(f"gTTS failed: {e}, falling back to English")
            output = io.BytesIO()
            gTTS(text=text, lang="en").write_to_fp(output)
            return output.getvalue()

    def _synthesize_elevenlabs(self, text: str, language: str = "en", voice: Optional[str] = None) -> bytes:
        if not ELEVENLABS_AVAILABLE:
            raise RuntimeError("ElevenLabs package is not installed")

        selected_voice = voice or "alloy"
        try:
            audio_bytes = generate(
                text=text,
                voice=selected_voice,
                model="eleven_multilingual_v1",
            )
            return audio_bytes
        except Exception as e:
            logger.error(f"ElevenLabs synthesis failed: {e}")
            return self._synthesize_gtts(text, language)

    def get_supported_languages(self) -> Dict[str, str]:
        return get_language_map()
