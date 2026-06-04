"""All languages supported by Google Translate via deep-translator (133+)."""

import json
from functools import lru_cache
from pathlib import Path
from typing import Dict, List

from deep_translator import GoogleTranslator

# Shown first in dropdowns
PRIORITY_LANGUAGE_CODES = ["en", "hi"]

# Display-name overrides for codes where auto-formatting is poor
DISPLAY_NAME_OVERRIDES: Dict[str, str] = {
    "zh-CN": "Chinese (Simplified)",
    "zh-TW": "Chinese (Traditional)",
    "fil": "Filipino",
    "he": "Hebrew",
    "jw": "Javanese",
    "pt": "Portuguese",
    "or": "Odia",
    "doi": "Dogri",
    "mai": "Maithili",
    "ckb": "Kurdish (Sorani)",
    "kmr": "Kurdish (Kurmanji)",
}


def _format_language_name(raw_name: str, code: str) -> str:
    if code in DISPLAY_NAME_OVERRIDES:
        return DISPLAY_NAME_OVERRIDES[code]

    cleaned = raw_name.replace("(oriya)", "").replace("(oriya)", "").strip()
    if not cleaned:
        return code.upper()

    return " ".join(part.capitalize() for part in cleaned.split())


@lru_cache(maxsize=1)
def get_language_map() -> Dict[str, str]:
    """code -> display name for all supported languages."""
    try:
        json_path = Path(__file__).parent / "languages_data.json"
        if json_path.exists():
            with open(json_path, "r", encoding="utf-8") as f:
                data = json.load(f)
                return {item["code"]: item["name"] for item in data}
    except Exception:
        pass

    try:
        raw = GoogleTranslator().get_supported_languages(as_dict=True)
        language_map: Dict[str, str] = {}

        for raw_name, code in raw.items():
            language_map[code] = _format_language_name(raw_name, code)

        return language_map
    except Exception:
        return {"en": "English", "hi": "Hindi", "es": "Spanish", "fr": "French"}


def get_supported_languages() -> List[dict[str, str]]:
    """Return language list for API responses (English & Hindi first, then A–Z)."""
    language_map = get_language_map()
    priority = [code for code in PRIORITY_LANGUAGE_CODES if code in language_map]
    remaining = sorted(
        (code for code in language_map if code not in priority),
        key=lambda code: language_map[code],
    )

    return [
        {"code": code, "name": language_map[code]}
        for code in priority + remaining
    ]


def get_language_name(code: str) -> str:
    return get_language_map().get(code, code)
