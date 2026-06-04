"""TranslationService using Deep Translator for text translation and local language detection."""

import asyncio
from typing import Dict, List, Optional

from deep_translator import GoogleTranslator
from langdetect import DetectorFactory, detect

from app.languages import get_language_name, get_supported_languages as fetch_supported_languages


DetectorFactory.seed = 0


class TranslationService:
    def __init__(self):
        self.refresh_languages()

    def refresh_languages(self) -> None:
        self.supported_languages = fetch_supported_languages()

    async def _run_blocking(self, fn, *args, **kwargs):
        loop = asyncio.get_running_loop()
        return await loop.run_in_executor(None, lambda: fn(*args, **kwargs))

    async def translate(self, text: str, source: Optional[str], target: str) -> Dict:
        source_lang = source if source else "auto"
        translator = GoogleTranslator(source=source_lang, target=target)

        translated_text = await self._run_blocking(translator.translate, text)
        detected_source = source_lang if source_lang != "auto" else await self.detect_language(text)

        return {
            "translated_text": translated_text,
            "source_language": detected_source["language"] if isinstance(detected_source, dict) else source_lang,
            "target_language": target,
            "confidence": float(detected_source.get("confidence", 0.0) if isinstance(detected_source, dict) else 0.0),
        }

    async def detect_language(self, text: str) -> Dict:
        language = await self._run_blocking(detect, text)
        return {
            "language": language,
            "confidence": 0.0,
        }

    async def batch_translate(self, texts: List[str], source_lang: str, target_lang: str) -> List[Dict]:
        responses = []
        for text in texts:
            responses.append(await self.translate(text, source_lang, target_lang))
        return responses

    def get_supported_languages(self) -> List[Dict]:
        return fetch_supported_languages()

    def get_language_name(self, code: str) -> str:
        return get_language_name(code)
