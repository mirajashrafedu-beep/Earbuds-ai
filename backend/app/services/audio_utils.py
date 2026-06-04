import tempfile
import os
from typing import Optional

from app.config import settings


def save_audio_bytes_to_temp_file(audio_bytes: bytes, suffix: Optional[str] = ".wav") -> str:
    temp_file = tempfile.NamedTemporaryFile(delete=False, suffix=suffix)
    temp_file.write(audio_bytes)
    temp_file.flush()
    temp_file.close()
    return temp_file.name


def cleanup_temp_file(file_path: str):
    try:
        if os.path.exists(file_path):
            os.remove(file_path)
    except Exception:
        pass


def validate_audio_format(filename: str) -> bool:
    extension = filename.split(".")[-1].lower()
    return extension in [fmt.lower() for fmt in settings.ALLOWED_AUDIO_FORMATS]
