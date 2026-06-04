# Getting Started Guide

This guide will help you set up the development environment and start building the AI Translation Earbuds ecosystem.

## Prerequisites

### Required Software
- **Python 3.11+** - [Download](https://www.python.org/downloads/)
- **Flutter 3.16+** - [Install Guide](https://docs.flutter.dev/get-started/install)
- **PostgreSQL 15+** - [Download](https://www.postgresql.org/download/)
- **Redis 7+** - [Download](https://redis.io/download)
- **Docker Desktop** - [Download](https://www.docker.com/products/docker-desktop)
- **Git** - [Download](https://git-scm.com/downloads)

### Optional Tools
- **VS Code** - [Download](https://code.visualstudio.com/)
- **Postman** - [Download](https://www.postman.com/downloads/)
- **Android Studio** - [Download](https://developer.android.com/studio)
- **Xcode** (Mac only) - [Download](https://developer.apple.com/xcode/)

### API Keys (Required)
- **OpenAI API Key** - For Whisper AI (or self-host)
- **Google Translate API Key** - For translation
- **ElevenLabs API Key** - For premium TTS
- **AWS Account** - For S3 storage (or use local storage)

## Quick Start (Docker - Recommended)

### 1. Clone Repository
```bash
git clone https://github.com/yourorg/earbude-ai.git
cd earbude-ai
```

### 2. Set Up Environment Variables
```bash
cd backend
cp .env.example .env
```

Edit `.env` file:
```env
# Database
DATABASE_URL=postgresql://user:password@localhost:5432/translation_db

# Redis
REDIS_URL=redis://localhost:6379/0

# Security
SECRET_KEY=your-super-secret-key-change-this

# AI Services
OPENAI_API_KEY=your-openai-api-key
GOOGLE_TRANSLATE_API_KEY=your-google-api-key
ELEVENLABS_API_KEY=your-elevenlabs-api-key

# AWS (optional for local dev)
AWS_ACCESS_KEY_ID=your-aws-key
AWS_SECRET_ACCESS_KEY=your-aws-secret
AWS_S3_BUCKET=translation-audio-files
```

### 3. Start Backend with Docker
```bash
cd backend
docker-compose up -d
```

This will start:
- FastAPI backend (http://localhost:8000)
- PostgreSQL database (localhost:5432)
- Redis cache (localhost:6379)

### 4. Verify Backend
```bash
# Check API health
curl http://localhost:8000/health

# View API documentation
# Open browser: http://localhost:8000/docs
```

### 5. Set Up Mobile App
```bash
cd ../mobile-app

# Install dependencies
flutter pub get

# Create .env file
cp .env.example .env
```

Edit `mobile-app/.env`:
```env
API_BASE_URL=http://localhost:8000
WS_URL=ws://localhost:8000/ws
```

### 6. Run Mobile App
```bash
# List available devices
flutter devices

# Run on emulator/device
flutter run

# Or run on specific device
flutter run -d <device-id>
```

## Manual Setup (Without Docker)

### Backend Setup

#### 1. Create Virtual Environment
```bash
cd backend
python -m venv venv

# Activate virtual environment
# Windows:
venv\Scripts\activate
# Mac/Linux:
source venv/bin/activate
```

#### 2. Install Dependencies
```bash
pip install -r requirements.txt
```

#### 3. Set Up Database
```bash
# Create PostgreSQL database
createdb translation_db

# Or using psql:
psql -U postgres
CREATE DATABASE translation_db;
\q
```

#### 4. Run Migrations
```bash
# Initialize Alembic (first time only)
alembic init alembic

# Run migrations
alembic upgrade head
```

#### 5. Start Redis
```bash
# Windows (if installed):
redis-server

# Mac:
brew services start redis

# Linux:
sudo systemctl start redis
```

#### 6. Start Backend Server
```bash
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

### Mobile App Setup

#### 1. Install Flutter Dependencies
```bash
cd mobile-app
flutter pub get
```

#### 2. Configure Android (if needed)
```bash
# Accept Android licenses
flutter doctor --android-licenses

# Check Flutter setup
flutter doctor
```

#### 3. Run App
```bash
# Run on Android emulator
flutter run

# Run on iOS simulator (Mac only)
flutter run -d ios

# Run on physical device
flutter run -d <device-id>
```

## Development Workflow

### Backend Development

#### Running Tests
```bash
cd backend
pytest tests/ -v

# With coverage
pytest --cov=app tests/
```

#### Code Formatting
```bash
# Format code
black app/

# Check linting
flake8 app/

# Type checking
mypy app/
```

#### Database Migrations
```bash
# Create new migration
alembic revision --autogenerate -m "Add new table"

# Apply migrations
alembic upgrade head

# Rollback migration
alembic downgrade -1
```

#### API Testing
```bash
# Using curl
curl -X POST http://localhost:8000/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123","full_name":"Test User"}'

# Using Postman
# Import the API collection from docs/postman_collection.json
```

### Mobile App Development

#### Hot Reload
```bash
# Press 'r' in terminal to hot reload
# Press 'R' to hot restart
# Press 'q' to quit
```

#### Running Tests
```bash
cd mobile-app
flutter test

# With coverage
flutter test --coverage
```

#### Building for Production
```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS (Mac only)
flutter build ios --release
```

#### Code Generation
```bash
# Generate code (for Riverpod, Freezed, etc.)
flutter pub run build_runner build --delete-conflicting-outputs

# Watch mode
flutter pub run build_runner watch
```

## Common Tasks

### Create New API Endpoint

1. **Create Schema** (`backend/app/schemas/`)
```python
# backend/app/schemas/example.py
from pydantic import BaseModel

class ExampleRequest(BaseModel):
    name: str
    value: int

class ExampleResponse(BaseModel):
    id: str
    name: str
    value: int
```

2. **Create Service** (`backend/app/services/`)
```python
# backend/app/services/example_service.py
from sqlalchemy.ext.asyncio import AsyncSession

class ExampleService:
    def __init__(self, db: AsyncSession):
        self.db = db
    
    async def create_example(self, data):
        # Business logic here
        pass
```

3. **Create Route** (`backend/app/api/v1/`)
```python
# backend/app/api/v1/example.py
from fastapi import APIRouter, Depends
from app.schemas.example import ExampleRequest, ExampleResponse

router = APIRouter()

@router.post("/", response_model=ExampleResponse)
async def create_example(data: ExampleRequest):
    # Implementation
    pass
```

4. **Register Route** (`backend/app/main.py`)
```python
from app.api.v1 import example

app.include_router(example.router, prefix="/api/v1/example", tags=["Example"])
```

### Create New Mobile Screen

1. **Create Screen** (`mobile-app/lib/features/`)
```dart
// mobile-app/lib/features/example/screens/example_screen.dart
import 'package:flutter/material.dart';

class ExampleScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Example')),
      body: Center(child: Text('Example Screen')),
    );
  }
}
```

2. **Add Route** (`mobile-app/lib/core/router/`)
```dart
// Add to router configuration
GoRoute(
  path: '/example',
  builder: (context, state) => ExampleScreen(),
)
```

3. **Navigate to Screen**
```dart
context.go('/example');
```

## Troubleshooting

### Backend Issues

**Problem: Database connection error**
```bash
# Check PostgreSQL is running
pg_isready

# Check connection string in .env
DATABASE_URL=postgresql://user:password@localhost:5432/translation_db
```

**Problem: Redis connection error**
```bash
# Check Redis is running
redis-cli ping
# Should return: PONG

# Start Redis if not running
redis-server
```

**Problem: Import errors**
```bash
# Reinstall dependencies
pip install -r requirements.txt --force-reinstall

# Check Python version
python --version  # Should be 3.11+
```

### Mobile App Issues

**Problem: Flutter not found**
```bash
# Add Flutter to PATH
export PATH="$PATH:`pwd`/flutter/bin"

# Verify installation
flutter doctor
```

**Problem: Dependencies not resolving**
```bash
# Clean and reinstall
flutter clean
flutter pub get

# Clear pub cache
flutter pub cache repair
```

**Problem: Build errors**
```bash
# Clean build
flutter clean
flutter pub get
flutter run

# Check for Flutter updates
flutter upgrade
```

### Docker Issues

**Problem: Containers not starting**
```bash
# Check Docker is running
docker ps

# View logs
docker-compose logs -f

# Restart containers
docker-compose restart
```

**Problem: Port already in use**
```bash
# Find process using port
# Windows:
netstat -ano | findstr :8000
# Mac/Linux:
lsof -i :8000

# Kill process or change port in docker-compose.yml
```

## Next Steps

1. **Read Documentation**
   - [System Architecture](ARCHITECTURE.md)
   - [API Documentation](API_STRUCTURE.md)
   - [AI Workflow](AI_WORKFLOW.md)

2. **Explore Codebase**
   - Backend: `backend/app/`
   - Mobile: `mobile-app/lib/`
   - Tests: `backend/tests/`, `mobile-app/test/`

3. **Join Development**
   - Check [MVP Roadmap](MVP_ROADMAP.md) for tasks
   - Pick an issue from GitHub Issues
   - Submit a pull request

4. **Get Help**
   - Read [Project Summary](PROJECT_SUMMARY.md)
   - Check documentation files
   - Ask in team chat

## Useful Commands Cheat Sheet

### Backend
```bash
# Start server
uvicorn app.main:app --reload

# Run tests
pytest tests/ -v

# Format code
black app/

# Create migration
alembic revision --autogenerate -m "message"

# Apply migrations
alembic upgrade head
```

### Mobile
```bash
# Run app
flutter run

# Run tests
flutter test

# Build APK
flutter build apk --release

# Generate code
flutter pub run build_runner build

# Clean
flutter clean
```

### Docker
```bash
# Start all services
docker-compose up -d

# Stop all services
docker-compose down

# View logs
docker-compose logs -f

# Rebuild containers
docker-compose up -d --build
```

### Git
```bash
# Create feature branch
git checkout -b feature/my-feature

# Commit changes
git add .
git commit -m "Add feature"

# Push to remote
git push origin feature/my-feature

# Pull latest changes
git pull origin main
```

## Resources

### Documentation
- [FastAPI Docs](https://fastapi.tiangolo.com/)
- [Flutter Docs](https://docs.flutter.dev/)
- [PostgreSQL Docs](https://www.postgresql.org/docs/)
- [Redis Docs](https://redis.io/documentation)

### Learning
- [FastAPI Tutorial](https://fastapi.tiangolo.com/tutorial/)
- [Flutter Codelabs](https://docs.flutter.dev/codelabs)
- [SQLAlchemy Tutorial](https://docs.sqlalchemy.org/en/20/tutorial/)
- [Riverpod Guide](https://riverpod.dev/docs/introduction/getting_started)

### Tools
- [Postman](https://www.postman.com/) - API testing
- [DBeaver](https://dbeaver.io/) - Database management
- [Redis Commander](http://joeferner.github.io/redis-commander/) - Redis GUI
- [Flutter DevTools](https://docs.flutter.dev/development/tools/devtools/overview) - Flutter debugging

## Support

If you encounter any issues:
1. Check this guide
2. Read relevant documentation
3. Search GitHub Issues
4. Ask in team chat
5. Create a new GitHub Issue

---

**Happy coding! 🚀**
