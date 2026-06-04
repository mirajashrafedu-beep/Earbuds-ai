# 🚀 Quick Start Guide - AI Translation API

## Get Your Server Running in 3 Steps

### Step 1: Check System Status
```bash
cd backend
CHECK_STATUS.bat
```

This will check if:
- ✅ Python is installed
- ✅ FastAPI is installed
- ✅ Uvicorn is installed
- ✅ Server files exist

### Step 2: Install Dependencies (if needed)
```bash
INSTALL.bat
```

This installs only the minimal packages needed:
- FastAPI (web framework)
- Uvicorn (server)
- Python-multipart (file uploads)
- Pydantic (data validation)

**Installation takes ~1-2 minutes**

### Step 3: Start the Server
```bash
START_SERVER.bat
```

The server will start at:
- **API**: http://localhost:8000
- **Docs**: http://localhost:8000/docs

---

## 🎯 What You Get

### Working Endpoints:
1. **GET /** - Server info
2. **GET /api/health** - Health check
3. **GET /api/languages** - Supported languages (16 languages)
4. **POST /api/translate** - Text translation (mock data for now)
5. **POST /api/speech-to-text** - Audio upload (placeholder)
6. **POST /api/text-to-speech** - TTS (placeholder)

### Interactive Documentation:
Open http://localhost:8000/docs to:
- See all endpoints
- Test APIs directly in browser
- View request/response formats

---

## 🔧 Troubleshooting

### Problem: "Python not found"
**Solution**: Install Python 3.8+ from https://www.python.org/

### Problem: "FastAPI not installed"
**Solution**: Run `INSTALL.bat`

### Problem: "Port 8000 already in use"
**Solution**: 
1. Close other programs using port 8000
2. Or edit `simple_server.py` and change port to 8001

### Problem: "Module not found"
**Solution**: 
```bash
cd backend
python -m pip install fastapi uvicorn python-multipart pydantic
```

---

## 📝 Testing the API

### Test 1: Check if server is running
Open browser: http://localhost:8000

You should see:
```json
{
  "message": "AI Translation API is running!",
  "status": "online",
  "version": "1.0.0"
}
```

### Test 2: View API documentation
Open browser: http://localhost:8000/docs

You'll see interactive Swagger UI with all endpoints.

### Test 3: Test translation
Go to http://localhost:8000/docs
1. Find **POST /api/translate**
2. Click "Try it out"
3. Enter:
   ```json
   {
     "text": "Hello",
     "source_language": "en",
     "target_language": "hi"
   }
   ```
4. Click "Execute"

You should get:
```json
{
  "success": true,
  "original_text": "Hello",
  "translated_text": "नमस्ते",
  "source_language": "en",
  "target_language": "hi"
}
```

---

## 🎨 Next Steps

### Add Real Translation (Google Translate)
```bash
pip install googletrans==4.0.0rc1
```

Then update the translation logic in `simple_server.py`.

### Add Speech Recognition (Whisper AI)
```bash
pip install openai-whisper torch
```

This is a large download (~1GB). Only install when ready.

### Add Text-to-Speech (Google TTS)
```bash
pip install gtts
```

---

## 📊 Current Status

✅ **Working Now:**
- FastAPI server
- REST API endpoints
- Interactive documentation
- CORS enabled
- Mock translation (5 phrases)
- 16 language support

🔄 **Coming Next:**
- Real Google Translate integration
- Whisper AI speech recognition
- Google TTS audio generation
- WebSocket real-time streaming
- Database integration
- User authentication

---

## 💡 Pro Tips

1. **Keep the server running** while testing
2. **Use /docs** for easy API testing
3. **Check /api/health** to verify server status
4. **Start simple** - add features gradually
5. **Install heavy packages later** (Whisper, Torch)

---

## 🆘 Need Help?

### Check server logs
The terminal shows all requests and errors.

### Test with curl
```bash
curl http://localhost:8000/api/health
```

### Test with Python
```python
import requests
response = requests.get("http://localhost:8000/api/health")
print(response.json())
```

---

## 📁 File Structure

```
backend/
├── simple_server.py          # Main server (lightweight)
├── requirements-minimal.txt  # Minimal dependencies
├── INSTALL.bat              # Install dependencies
├── START_SERVER.bat         # Start server
├── CHECK_STATUS.bat         # Check system status
└── app/                     # Full version (for later)
    ├── main.py
    ├── api/
    └── services/
```

---

## ✨ Success Checklist

- [ ] Python installed
- [ ] Dependencies installed (INSTALL.bat)
- [ ] Server starts without errors
- [ ] http://localhost:8000 opens in browser
- [ ] /docs page loads
- [ ] Translation endpoint works
- [ ] Health check returns "healthy"

---

**You're all set! 🎉**

Run `START_SERVER.bat` and open http://localhost:8000/docs to start testing!
