# 🎙️ Real-Time AI Translation Earbuds Backend

Complete FastAPI backend for real-time speech translation with Whisper AI, Google Translate, and Text-to-Speech.

## Features

- Speech-to-Text using Whisper AI
- Real-time translation with multi-language support
- Text-to-Speech audio via Google TTS and ElevenLabs
- WebSocket live audio streaming
- REST APIs with JSON responses
- Swagger UI at `/docs`
- Modular backend architecture for production

## Quick Start

1. Install dependencies
```bash
cd backend
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

2. Copy environment example
```bash
copy .env.example .env
```

3. Start server
```bash
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

4. Open docs
- http://localhost:8000/docs

## Folder structure

```text
backend/
├── app/
│   ├── api/
│   │   └── routes.py
│   ├── models/
│   │   └── schemas.py
│   ├── services/
│   │   ├── audio_utils.py
│   │   ├── tts_service.py
│   │   ├── translation_service.py
│   │   ├── websocket_manager.py
│   │   └── whisper_service.py
│   ├── config.py
│   ├── database.py
│   └── main.py
├── requirements.txt
├── requirements-minimal.txt
├── README.md
├── .env.example
└── START_SERVER.bat
```

## API Endpoints

### POST /api/speech-to-text
Convert audio to text using Whisper AI.

### POST /api/translate
Translate text between languages.

### POST /api/text-to-speech
Convert text into speech audio.

### POST /api/translate-audio
Complete pipeline: audio → transcription → translation → speech.

### POST /api/detect-language
Detect the language of input text.

### GET /api/languages
List supported languages.

### WebSocket /api/ws/translate
Live translation over a persistent WebSocket connection.

## WebSocket Protocol

Client messages:

```json
{
  "type": "start_session",
  "source_language": "en",
  "target_language": "hi"
}
```

```json
{
  "type": "audio_chunk",
  "audio_data": "<base64 audio chunk>"
}
```

```json
{
  "type": "end_session"
}
```

Server messages:

```json
{
  "type": "session_started",
  "source_language": "en",
  "target_language": "hi"
}
```

```json
{
  "type": "transcription",
  "text": "Hello",
  "language": "en"
}
```

```json
{
  "type": "translation",
  "original_text": "Hello",
  "translated_text": "नमस्ते",
  "source_language": "en",
  "target_language": "hi"
}
```

```json
{
  "type": "audio",
  "audio_data": "<base64 audio>",
  "format": "mp3"
}
```

```json
{
  "type": "complete",
  "original_text": "Hello",
  "translated_text": "नमस्ते"
}
```

## Production Deployment

Run with Uvicorn in production mode:

```bash
uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers 4 --proxy-headers
```

Install `ffmpeg` for audio decoding and content validation.

### Docker

```dockerfile
FROM python:3.11-slim
WORKDIR /app
RUN apt-get update && apt-get install -y ffmpeg
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app/ ./app/
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

## Configuration

Create a `.env` file from `.env.example` and adjust values.

Key values:

- `WHISPER_MODEL`: `tiny`, `base`, `small`, `medium`, `large`
- `WHISPER_DEVICE`: `cpu` or `cuda`
- `ELEVENLABS_API_KEY`: set for ElevenLabs TTS
- `CORS_ORIGINS`: update for frontend domains

## Notes

- Use smaller Whisper models for lower latency.
- ElevenLabs TTS is optional and falls back to Google TTS when API key is missing.
- Live WebSocket streaming requires chunked, base64-encoded audio payloads.

## Testing

```bash
curl -X POST "http://localhost:8000/api/translate" \
  -H "Content-Type: application/json" \
  -d '{"text":"Hello","source_language":"en","target_language":"hi"}'
```

## Troubleshooting

- Install PyTorch with CUDA support if using GPU.
- Install `ffmpeg` for audio conversions.
- Verify `.env` variables and keys.

## Docs

- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc
- OpenAPI JSON: http://localhost:8000/openapi.json

## License

MIT License
