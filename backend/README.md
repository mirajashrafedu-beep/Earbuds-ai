# 🚀 AI Translation Earbuds Backend

A modular FastAPI backend for real-time speech translation and audio output.

## What’s included

- **Speech-to-Text** using Whisper AI
- **Real-time translation** with multi-language support
- **Text-to-Speech** using Google TTS or ElevenLabs
- **WebSocket** audio streaming endpoint for live translation
- **REST APIs** for STT, translation, TTS, audio translation, and language detection
- **Swagger docs** at `/docs`
- **Low-latency architecture** built for earbuds and live subtitles

---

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
├── INSTALL.bat
├── START_SERVER.bat
├── CHECK_STATUS.bat
├── .env.example
└── README.md
```

---

## Quick start

### 1. Install dependencies

```powershell
cd backend
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

### 2. Configure environment

Copy `.env.example` to `.env` and update keys as needed.

### 3. Start the server

```powershell
cd backend
python -m uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

If you prefer direct execution, this also works from `backend`:

```powershell
cd backend
python -m app.main
```

> Avoid running `python app/main.py` from the `backend` folder unless the backend root is on `PYTHONPATH`.

### 4. Open docs

Open **http://localhost:8000/docs** in your browser.

---

## AWS deployment guide

For AWS-specific deployment steps, container registry, and ECS/Fargate setup, see `aws-deployment.md`.

---

## API endpoints

| Endpoint | Method | Description |
|---|---|---|
| `/api/health` | GET | Health check |
| `/api/languages` | GET | Supported languages |
| `/api/speech-to-text` | POST | Audio → text |
| `/api/translate` | POST | Translate text |
| `/api/text-to-speech` | POST | Text → speech |
| `/api/translate-audio` | POST | Audio → translated text + audio |
| `/api/detect-language` | POST | Detect language of text |
| `/api/ws/translate` | WebSocket | Live translation stream |

---

## Sample API requests

### Speech-to-Text

```bash
curl -X POST "http://localhost:8000/api/speech-to-text" \
  -H "Content-Type: multipart/form-data" \
  -F "audio_file=@audio.wav" \
  -F "language=en"
```

### Translate text

```bash
curl -X POST "http://localhost:8000/api/translate" \
  -H "Content-Type: application/json" \
  -d '{"text":"Hello, how are you?","source_language":"en","target_language":"hi"}'
```

### Text-to-Speech

```bash
curl -X POST "http://localhost:8000/api/text-to-speech" \
  -H "Content-Type: application/json" \
  -d '{"text":"नमस्ते","language":"hi"}'
```

### Translate audio

```bash
curl -X POST "http://localhost:8000/api/translate-audio" \
  -H "Content-Type: multipart/form-data" \
  -F "audio_file=@audio.wav" \
  -F "source_language=en" \
  -F "target_language=hi"
```

### Detect language

```bash
curl -X POST "http://localhost:8000/api/detect-language" \
  -H "Content-Type: application/json" \
  -d '{"text":"नमस्ते"}'
```

---

## Production deployment guide

### 1. Use a production server

```bash
uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers 4 --proxy-headers
```

### 2. Configure environment variables

Set `.env` values for:
- `WHISPER_MODEL` (e.g. `medium` or `small`)
- `WHISPER_DEVICE` (`cpu` or `cuda`)
- `GOOGLE_TRANSLATE_API_KEY`
- `ELEVENLABS_API_KEY`
- `SECRET_KEY`
- `CORS_ORIGINS`

### 3. Use Docker / containerization

Use a container image with Python, ffmpeg, and dependencies installed.

### 4. Use a load balancer or API gateway

Keep API host behind a secure gateway and route WebSocket traffic to `/api/ws/translate`.

### 5. Enable monitoring

Add Sentry or Prometheus and monitor request latency, memory, and active WebSocket sessions.

---

## Notes

- Whisper requires `ffmpeg` for audio decoding. Install `ffmpeg` globally.
- ElevenLabs is optional; the service falls back to `gTTS` if no API key is configured.
- This backend is designed to support AI earbuds and real-time streaming clients.

- [ ] http://localhost:8000/docs loads
- [ ] Translation endpoint works
- [ ] Health check returns "healthy"

---

## 🎉 You're Ready!

Run `START_SERVER.bat` and open http://localhost:8000/docs

**Your AI Translation API is live!**

---

**Need help?** Check `../QUICK_START_GUIDE.md` for detailed troubleshooting.
