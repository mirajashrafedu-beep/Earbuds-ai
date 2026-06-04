# System Architecture

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         Mobile App (Flutter)                     │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────────┐  │
│  │ Bluetooth UI │  │ Translation  │  │ Voice Customization  │  │
│  │   Manager    │  │  Interface   │  │      Settings        │  │
│  └──────────────┘  └──────────────┘  └──────────────────────┘  │
└─────────────────────────────────────────────────────────────────┘
                              │
                    ┌─────────┴─────────┐
                    │                   │
            Bluetooth 5.3          WebSocket/REST
                    │                   │
                    ▼                   ▼
        ┌───────────────────┐  ┌──────────────────────┐
        │  Smart Earbuds    │  │   API Gateway        │
        │  ┌─────────────┐  │  │   (Load Balancer)    │
        │  │ Audio DSP   │  │  └──────────────────────┘
        │  │ Bluetooth   │  │              │
        │  │ Firmware    │  │              ▼
        │  └─────────────┘  │  ┌──────────────────────┐
        └───────────────────┘  │  FastAPI Backend     │
                               │  ┌────────────────┐  │
                               │  │ Auth Service   │  │
                               │  │ User Service   │  │
                               │  │ WebSocket Hub  │  │
                               │  └────────────────┘  │
                               └──────────────────────┘
                                          │
                    ┌─────────────────────┼─────────────────────┐
                    │                     │                     │
                    ▼                     ▼                     ▼
        ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐
        │  AI Processing   │  │    Database      │  │  Cloud Storage   │
        │  Microservices   │  │                  │  │                  │
        │  ┌────────────┐  │  │  ┌────────────┐ │  │  ┌────────────┐  │
        │  │ Whisper AI │  │  │  │ PostgreSQL │ │  │  │    AWS S3  │  │
        │  │ Translator │  │  │  │   Redis    │ │  │  │ Audio Files│  │
        │  │ TTS Engine │  │  │  └────────────┘ │  │  └────────────┘  │
        │  │ Voice Clone│  │  └──────────────────┘  └──────────────────┘
        │  └────────────┘  │
        └──────────────────┘
```

## Component Architecture

### 1. Mobile Application Layer

#### Core Modules
- **Bluetooth Manager**: Handles earbud pairing, connection, and data streaming
- **Audio Pipeline**: Captures, processes, and streams audio
- **Translation Engine**: Coordinates STT → Translation → TTS pipeline
- **UI Layer**: Flutter widgets for all user interactions
- **Offline Manager**: Handles offline language packs and local processing
- **Sync Service**: Background synchronization with cloud

#### Data Flow
```
Microphone → Audio Buffer → Bluetooth → Earbuds
                ↓
         WebSocket Upload
                ↓
         Cloud AI Processing
                ↓
         Translated Audio
                ↓
         Bluetooth → Earbuds Speaker
```

### 2. Backend Services Layer

#### API Gateway
- **Technology**: Nginx + FastAPI
- **Features**: Rate limiting, authentication, load balancing
- **Endpoints**:
  - `/api/v1/auth/*` - Authentication
  - `/api/v1/translate/*` - Translation services
  - `/api/v1/users/*` - User management
  - `/api/v1/history/*` - Translation history
  - `/ws/translate` - WebSocket for real-time

#### Core Services

**Authentication Service**
- JWT token management
- OAuth2 (Google, Apple, Facebook)
- API key management for enterprise
- Role-based access control (RBAC)

**Translation Service**
- Real-time audio streaming
- Language detection
- Translation queue management
- Caching layer for common phrases

**User Service**
- Profile management
- Preferences and settings
- Subscription management
- Usage analytics

**History Service**
- Conversation logging
- Search and retrieval
- Export functionality
- Privacy controls

### 3. AI Processing Layer

#### Speech-to-Text Pipeline
```python
Audio Stream → Noise Suppression → VAD → Whisper AI → Text
                                    ↓
                            Language Detection
```

**Components**:
- **Noise Suppression**: RNNoise for background noise removal
- **VAD (Voice Activity Detection)**: Silero VAD
- **Whisper AI**: OpenAI Whisper (medium/large model)
- **Language Detection**: fastText + Whisper built-in

#### Translation Pipeline
```python
Source Text → Language Pair Detection → Translation Engine → Target Text
                                              ↓
                                    Quality Check & Caching
```

**Engines**:
- **Primary**: Google Translate API (100+ languages)
- **Fallback**: SeamlessM4T (multilingual)
- **Specialized**: Custom models for Indian languages

#### Text-to-Speech Pipeline
```python
Translated Text → Voice Selection → TTS Engine → Audio Stream
                        ↓
                  Voice Cloning (Optional)
```

**Engines**:
- **Premium**: ElevenLabs (voice cloning)
- **Standard**: Google Cloud TTS
- **Offline**: Coqui TTS (embedded models)

### 4. Hardware Architecture

#### Earbuds Components
```
┌─────────────────────────────────────┐
│         Smart Earbud (Each)         │
│                                     │
│  ┌──────────────────────────────┐  │
│  │  Qualcomm QCC5181 SoC        │  │
│  │  - Bluetooth 5.3 + LE Audio  │  │
│  │  - DSP for audio processing  │  │
│  │  - ARM Cortex-M4 MCU         │  │
│  └──────────────────────────────┘  │
│                                     │
│  ┌──────────────────────────────┐  │
│  │  Audio Components            │  │
│  │  - Dual MEMS Microphones     │  │
│  │  - 10mm Dynamic Driver       │  │
│  │  - ANC/ENC Chipset           │  │
│  └──────────────────────────────┘  │
│                                     │
│  ┌──────────────────────────────┐  │
│  │  Power & Sensors             │  │
│  │  - 50mAh Li-ion Battery      │  │
│  │  - Touch Sensors             │  │
│  │  - Proximity Sensor          │  │
│  │  - LED Indicators            │  │
│  └──────────────────────────────┘  │
└─────────────────────────────────────┘
```

#### Charging Case
- 500mAh battery (4-5 full charges)
- USB-C charging port
- Wireless charging (Qi compatible)
- LED battery indicators
- Bluetooth pairing button

### 5. Database Schema

#### PostgreSQL Tables

**users**
```sql
- id (UUID, PK)
- email (VARCHAR, UNIQUE)
- password_hash (VARCHAR)
- full_name (VARCHAR)
- subscription_tier (ENUM)
- created_at (TIMESTAMP)
- updated_at (TIMESTAMP)
```

**devices**
```sql
- id (UUID, PK)
- user_id (UUID, FK)
- device_serial (VARCHAR, UNIQUE)
- device_type (VARCHAR)
- firmware_version (VARCHAR)
- paired_at (TIMESTAMP)
- last_connected (TIMESTAMP)
```

**translations**
```sql
- id (UUID, PK)
- user_id (UUID, FK)
- source_language (VARCHAR)
- target_language (VARCHAR)
- source_text (TEXT)
- translated_text (TEXT)
- audio_url (VARCHAR)
- duration_ms (INTEGER)
- created_at (TIMESTAMP)
```

**conversations**
```sql
- id (UUID, PK)
- user_id (UUID, FK)
- title (VARCHAR)
- participants (JSONB)
- mode (ENUM: one-on-one, group, meeting)
- started_at (TIMESTAMP)
- ended_at (TIMESTAMP)
```

**voice_profiles**
```sql
- id (UUID, PK)
- user_id (UUID, FK)
- profile_name (VARCHAR)
- voice_model_url (VARCHAR)
- language (VARCHAR)
- created_at (TIMESTAMP)
```

**subscriptions**
```sql
- id (UUID, PK)
- user_id (UUID, FK)
- plan_type (ENUM: free, premium, enterprise)
- status (ENUM: active, cancelled, expired)
- started_at (TIMESTAMP)
- expires_at (TIMESTAMP)
```

#### Redis Cache Structure
```
user:{user_id}:session → Session data
translation:cache:{hash} → Cached translations
device:{device_id}:status → Device connection status
ws:room:{room_id} → WebSocket room participants
rate_limit:{user_id}:{endpoint} → Rate limiting counters
```

### 6. Security Architecture

#### Encryption Layers
1. **Transport**: TLS 1.3 for all API communication
2. **Data at Rest**: AES-256 encryption for stored audio
3. **End-to-End**: Optional E2E for sensitive conversations
4. **Bluetooth**: Secure pairing with encryption

#### Authentication Flow
```
User Login → JWT Access Token (15min) + Refresh Token (30 days)
              ↓
         API Requests with Bearer Token
              ↓
         Token Validation & User Context
              ↓
         Authorized Resource Access
```

#### Privacy Controls
- User data anonymization options
- Automatic conversation deletion
- GDPR compliance features
- Data export functionality
- Right to be forgotten

### 7. Deployment Architecture

#### Cloud Infrastructure (AWS)

**Production Environment**
```
Route 53 (DNS)
    ↓
CloudFront (CDN)
    ↓
Application Load Balancer
    ↓
ECS Fargate (FastAPI containers)
    ↓
┌─────────────────┬─────────────────┬─────────────────┐
│   RDS PostgreSQL │   ElastiCache   │      S3         │
│   (Multi-AZ)     │   (Redis)       │  (Audio Files)  │
└─────────────────┴─────────────────┴─────────────────┘
```

**AI Processing**
```
SQS Queue → Lambda Functions → SageMaker Endpoints
                                    ↓
                            Whisper / Translation / TTS
```

**Monitoring & Logging**
- CloudWatch for logs and metrics
- X-Ray for distributed tracing
- Prometheus + Grafana for custom metrics
- Sentry for error tracking

### 8. Scalability Strategy

#### Horizontal Scaling
- Auto-scaling groups for API servers (2-20 instances)
- Read replicas for PostgreSQL (3 replicas)
- Redis cluster mode (6 nodes)
- CDN for static assets and audio files

#### Performance Optimization
- **Latency Target**: <500ms end-to-end translation
- **Audio Streaming**: 16kHz, 16-bit PCM
- **Compression**: Opus codec for audio
- **Caching**: 80% cache hit rate for common phrases
- **Connection Pooling**: 100 connections per API instance

#### Load Distribution
- Geographic load balancing (US, EU, Asia regions)
- WebSocket sticky sessions
- AI processing queue with priority levels
- Rate limiting: 100 req/min (free), 1000 req/min (premium)

## Technology Decisions

### Why Flutter?
- Single codebase for iOS and Android
- Excellent Bluetooth support
- Native performance
- Rich UI components
- Strong community

### Why FastAPI?
- High performance (async/await)
- Automatic API documentation
- Type safety with Pydantic
- WebSocket support
- Easy integration with AI libraries

### Why PostgreSQL?
- ACID compliance
- JSONB for flexible data
- Full-text search
- Proven scalability
- Strong ecosystem

### Why Whisper AI?
- State-of-the-art accuracy
- 99 language support
- Open source
- Can run locally for offline mode
- Active development

## Next Steps
See MVP_ROADMAP.md for implementation phases.
