# Quick Start Guide - Start Server in 5 Minutes

## Prerequisites

Before starting, make sure you have:
- ✅ Docker Desktop installed and running
- ✅ Git installed (optional)
- ✅ API keys ready (can add later)

## Step 1: Start Docker Desktop

1. Open Docker Desktop
2. Wait for it to fully start (whale icon in system tray)
3. Verify it's running

## Step 2: Navigate to Backend Folder

Open Command Prompt or PowerShell:
```cmd
cd "c:\Earbude ai\backend"
```

## Step 3: Start the Server

**Option A: Double-click the batch file**
- Double-click `start-server.bat` in File Explorer

**Option B: Run from command line**
```cmd
start-server.bat
```

That's it! The server will:
1. Check if Docker is running
2. Create `.env` file if needed
3. Start all services (API, PostgreSQL, Redis)
4. Show you the server URLs

## Step 4: Verify Server is Running

Open your browser and visit:
- **API Documentation**: http://localhost:8000/docs
- **Health Check**: http://localhost:8000/health

You should see the Swagger UI with all API endpoints!

## Step 5: Test the API

### Using the Browser (Swagger UI)

1. Go to http://localhost:8000/docs
2. Click on any endpoint (e.g., `GET /health`)
3. Click "Try it out"
4. Click "Execute"
5. See the response!

### Using curl (Command Line)

```cmd
curl http://localhost:8000/health
```

Expected response:
```json
{
  "status": "healthy",
  "environment": "development"
}
```

## Common Commands

### View Logs
```cmd
docker-compose logs -f
```

### Stop Server
```cmd
docker-compose down
```

### Restart Server
```cmd
docker-compose restart
```

### Check Service Status
```cmd
docker-compose ps
```

## Adding API Keys (Optional)

To enable AI features, edit the `.env` file:

1. Open `c:\Earbude ai\backend\.env` in a text editor
2. Add your API keys:
   ```env
   OPENAI_API_KEY=sk-your-key-here
   GOOGLE_TRANSLATE_API_KEY=your-key-here
   ELEVENLABS_API_KEY=your-key-here
   ```
3. Save the file
4. Restart the server:
   ```cmd
   docker-compose restart
   ```

## Getting API Keys

### OpenAI (Whisper AI)
1. Go to https://platform.openai.com/api-keys
2. Sign up or log in
3. Create a new API key
4. Copy and paste into `.env`

### Google Translate
1. Go to https://console.cloud.google.com
2. Enable Cloud Translation API
3. Create credentials (API key)
4. Copy and paste into `.env`

### ElevenLabs (Voice Cloning)
1. Go to https://elevenlabs.io
2. Sign up for an account
3. Go to Profile → API Keys
4. Copy and paste into `.env`

## Troubleshooting

### Docker is not running
**Error**: "Docker is not running!"
**Solution**: Start Docker Desktop and wait for it to fully load

### Port already in use
**Error**: "Port 8000 is already in use"
**Solution**: 
```cmd
# Stop any existing containers
docker-compose down

# Or change the port in docker-compose.yml
```

### Services won't start
**Solution**:
```cmd
# View detailed logs
docker-compose logs

# Rebuild containers
docker-compose up -d --build
```

### Can't access http://localhost:8000
**Solution**:
1. Check if services are running: `docker-compose ps`
2. Check logs: `docker-compose logs api`
3. Wait 30 seconds for services to fully start
4. Try http://127.0.0.1:8000 instead

## Next Steps

### 1. Explore the API
- Visit http://localhost:8000/docs
- Try different endpoints
- Read the API documentation

### 2. Test Translation
```bash
# Register a user
curl -X POST http://localhost:8000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123","full_name":"Test User"}'

# Login
curl -X POST http://localhost:8000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"test@example.com","password":"password123"}'
```

### 3. Set Up Mobile App
See `mobile-app/README.md` for Flutter app setup

### 4. Read Documentation
- [ARCHITECTURE.md](ARCHITECTURE.md) - System design
- [API_STRUCTURE.md](API_STRUCTURE.md) - API details
- [AI_WORKFLOW.md](AI_WORKFLOW.md) - AI pipeline
- [SERVER_DEPLOYMENT.md](SERVER_DEPLOYMENT.md) - Production deployment

## Server URLs Reference

| Service | URL | Description |
|---------|-----|-------------|
| API | http://localhost:8000 | Main API endpoint |
| API Docs | http://localhost:8000/docs | Swagger UI |
| ReDoc | http://localhost:8000/redoc | Alternative docs |
| Health | http://localhost:8000/health | Health check |
| PostgreSQL | localhost:5432 | Database |
| Redis | localhost:6379 | Cache |

## Default Credentials

**Database:**
- Host: localhost
- Port: 5432
- Database: translation_db
- Username: translation_user
- Password: translation_pass

**Redis:**
- Host: localhost
- Port: 6379
- Password: (none)

## Support

Need help?
- Check [FAQ.md](FAQ.md)
- Read [GETTING_STARTED.md](GETTING_STARTED.md)
- View [DOCUMENTATION_INDEX.md](DOCUMENTATION_INDEX.md)
- Create an issue on GitHub

---

**🎉 Congratulations! Your server is running!**

Now you can:
- Build the mobile app
- Test the API
- Integrate AI services
- Deploy to production

Happy coding! 🚀
