# API Structure Documentation

## Base URL
```
Production: https://api.translationearbuds.com
Development: http://localhost:8000
```

## Authentication
All authenticated endpoints require a Bearer token in the Authorization header:
```
Authorization: Bearer <access_token>
```

## API Endpoints

### Authentication (`/api/v1/auth`)

#### POST `/api/v1/auth/register`
Register a new user account.

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "SecurePassword123!",
  "full_name": "John Doe",
  "phone_number": "+1234567890"
}
```

**Response:** `201 Created`
```json
{
  "id": "uuid",
  "email": "user@example.com",
  "full_name": "John Doe",
  "subscription_tier": "free",
  "created_at": "2024-01-01T00:00:00Z"
}
```

#### POST `/api/v1/auth/login`
Login and receive access tokens.

**Request Body:**
```json
{
  "username": "user@example.com",
  "password": "SecurePassword123!"
}
```

**Response:** `200 OK`
```json
{
  "access_token": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "refresh_token": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "token_type": "bearer",
  "expires_in": 900
}
```

#### POST `/api/v1/auth/refresh`
Refresh access token using refresh token.

**Request Body:**
```json
{
  "refresh_token": "eyJ0eXAiOiJKV1QiLCJhbGc..."
}
```

**Response:** `200 OK`
```json
{
  "access_token": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "refresh_token": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "token_type": "bearer",
  "expires_in": 900
}
```

#### GET `/api/v1/auth/me`
Get current user information.

**Response:** `200 OK`
```json
{
  "id": "uuid",
  "email": "user@example.com",
  "full_name": "John Doe",
  "subscription_tier": "premium",
  "is_active": true,
  "created_at": "2024-01-01T00:00:00Z"
}
```

### Users (`/api/v1/users`)

#### GET `/api/v1/users/me`
Get current user profile.

**Response:** `200 OK`
```json
{
  "id": "uuid",
  "email": "user@example.com",
  "full_name": "John Doe",
  "phone_number": "+1234567890",
  "subscription_tier": "premium",
  "preferred_language": "en",
  "profile_picture_url": "https://...",
  "created_at": "2024-01-01T00:00:00Z"
}
```

#### PUT `/api/v1/users/me`
Update current user profile.

**Request Body:**
```json
{
  "full_name": "John Smith",
  "phone_number": "+1234567890",
  "preferred_language": "es"
}
```

**Response:** `200 OK`
```json
{
  "id": "uuid",
  "email": "user@example.com",
  "full_name": "John Smith",
  "updated_at": "2024-01-02T00:00:00Z"
}
```

#### GET `/api/v1/users/me/subscription`
Get subscription details.

**Response:** `200 OK`
```json
{
  "plan_type": "premium",
  "status": "active",
  "started_at": "2024-01-01T00:00:00Z",
  "expires_at": "2025-01-01T00:00:00Z",
  "auto_renew": true,
  "daily_limit": 10000
}
```

#### GET `/api/v1/users/me/usage`
Get usage statistics.

**Response:** `200 OK`
```json
{
  "today": {
    "translation_count": 45,
    "audio_minutes": 12,
    "api_calls": 150
  },
  "this_month": {
    "translation_count": 1250,
    "audio_minutes": 340,
    "api_calls": 4500
  },
  "daily_limit": 10000,
  "remaining_today": 9955
}
```

### Translation (`/api/v1/translate`)

#### GET `/api/v1/translate/languages`
Get list of supported languages.

**Response:** `200 OK`
```json
{
  "languages": [
    {"code": "en", "name": "English"},
    {"code": "hi", "name": "Hindi"},
    {"code": "es", "name": "Spanish"},
    {"code": "fr", "name": "French"}
  ],
  "count": 50
}
```

#### POST `/api/v1/translate/detect-language`
Detect language from text.

**Request Body:**
```json
{
  "text": "Bonjour, comment allez-vous?"
}
```

**Response:** `200 OK`
```json
{
  "detected_language": "fr",
  "confidence": 0.98
}
```

#### POST `/api/v1/translate/text`
Translate text.

**Request Body:**
```json
{
  "text": "Hello, how are you?",
  "source_language": "en",
  "target_language": "es"
}
```

**Response:** `200 OK`
```json
{
  "id": "uuid",
  "source_text": "Hello, how are you?",
  "translated_text": "Hola, ¿cómo estás?",
  "source_language": "en",
  "target_language": "es",
  "detected_language": "en",
  "confidence_score": 0.95,
  "created_at": "2024-01-01T12:00:00Z"
}
```

#### POST `/api/v1/translate/audio`
Translate audio file (STT → Translate → TTS).

**Request:**
- Content-Type: `multipart/form-data`
- Fields:
  - `audio_file`: Audio file (WAV, MP3, M4A, OGG, FLAC)
  - `source_language`: Source language code (optional, auto-detect if not provided)
  - `target_language`: Target language code (required)

**Response:** `200 OK`
```json
{
  "id": "uuid",
  "source_text": "Hello, how are you?",
  "translated_text": "Hola, ¿cómo estás?",
  "source_language": "en",
  "target_language": "es",
  "source_audio_url": "https://s3.../original.wav",
  "translated_audio_url": "https://s3.../translated.mp3",
  "duration_ms": 2500,
  "created_at": "2024-01-01T12:00:00Z"
}
```

#### POST `/api/v1/translate/batch`
Translate multiple texts in batch.

**Request Body:**
```json
{
  "translations": [
    {
      "text": "Hello",
      "source_language": "en",
      "target_language": "es"
    },
    {
      "text": "Goodbye",
      "source_language": "en",
      "target_language": "fr"
    }
  ]
}
```

**Response:** `200 OK`
```json
{
  "results": [
    {
      "source_text": "Hello",
      "translated_text": "Hola",
      "source_language": "en",
      "target_language": "es"
    },
    {
      "source_text": "Goodbye",
      "translated_text": "Au revoir",
      "source_language": "en",
      "target_language": "fr"
    }
  ],
  "count": 2
}
```

### Devices (`/api/v1/devices`)

#### GET `/api/v1/devices`
Get all devices for current user.

**Response:** `200 OK`
```json
{
  "devices": [
    {
      "id": "uuid",
      "device_serial": "TE-12345-ABCDE",
      "device_type": "earbuds",
      "device_name": "My Earbuds",
      "firmware_version": "1.2.3",
      "battery_level": 85,
      "is_active": true,
      "last_connected": "2024-01-01T12:00:00Z"
    }
  ],
  "count": 1
}
```

#### POST `/api/v1/devices`
Register a new device.

**Request Body:**
```json
{
  "device_serial": "TE-12345-ABCDE",
  "device_type": "earbuds",
  "device_name": "My Earbuds",
  "manufacturer": "Translation Earbuds Inc.",
  "model": "TE-Pro-V1"
}
```

**Response:** `201 Created`
```json
{
  "id": "uuid",
  "device_serial": "TE-12345-ABCDE",
  "device_type": "earbuds",
  "device_name": "My Earbuds",
  "paired_at": "2024-01-01T12:00:00Z"
}
```

#### POST `/api/v1/devices/{device_id}/connect`
Mark device as connected.

**Response:** `200 OK`
```json
{
  "message": "Device connected",
  "device_id": "uuid",
  "connected_at": "2024-01-01T12:00:00Z"
}
```

#### POST `/api/v1/devices/{device_id}/battery`
Update device battery level.

**Request Body:**
```json
{
  "battery_level": 75
}
```

**Response:** `200 OK`
```json
{
  "message": "Battery level updated",
  "battery_level": 75
}
```

### History (`/api/v1/history`)

#### GET `/api/v1/history/translations`
Get translation history.

**Query Parameters:**
- `skip`: Number of records to skip (default: 0)
- `limit`: Number of records to return (default: 50, max: 100)
- `source_language`: Filter by source language
- `target_language`: Filter by target language

**Response:** `200 OK`
```json
{
  "translations": [
    {
      "id": "uuid",
      "source_text": "Hello",
      "translated_text": "Hola",
      "source_language": "en",
      "target_language": "es",
      "created_at": "2024-01-01T12:00:00Z"
    }
  ],
  "count": 1,
  "skip": 0,
  "limit": 50
}
```

#### GET `/api/v1/history/conversations`
Get conversation history.

**Response:** `200 OK`
```json
{
  "conversations": [
    {
      "id": "uuid",
      "title": "Meeting with Client",
      "mode": "meeting",
      "participants": [
        {"name": "John", "language": "en"},
        {"name": "Maria", "language": "es"}
      ],
      "started_at": "2024-01-01T10:00:00Z",
      "ended_at": "2024-01-01T11:00:00Z",
      "translation_count": 45
    }
  ],
  "count": 1
}
```

#### POST `/api/v1/history/conversations`
Create a new conversation.

**Request Body:**
```json
{
  "title": "Business Meeting",
  "mode": "meeting",
  "source_language": "en",
  "target_language": "es",
  "participants": [
    {"name": "John", "language": "en"},
    {"name": "Maria", "language": "es"}
  ]
}
```

**Response:** `201 Created`
```json
{
  "id": "uuid",
  "title": "Business Meeting",
  "mode": "meeting",
  "started_at": "2024-01-01T12:00:00Z",
  "status": "active"
}
```

#### POST `/api/v1/history/search`
Search translation history.

**Request Body:**
```json
{
  "query": "hello",
  "skip": 0,
  "limit": 50
}
```

**Response:** `200 OK`
```json
{
  "results": [
    {
      "id": "uuid",
      "source_text": "Hello, how are you?",
      "translated_text": "Hola, ¿cómo estás?",
      "relevance_score": 0.95,
      "created_at": "2024-01-01T12:00:00Z"
    }
  ],
  "count": 1
}
```

## WebSocket API

### Connection
```
ws://localhost:8000/ws/translate
wss://api.translationearbuds.com/ws/translate
```

### Message Types

#### Start Session
```json
{
  "type": "start_session",
  "source_language": "en",
  "target_language": "es",
  "mode": "conversation"
}
```

#### Audio Chunk
```json
{
  "type": "audio_chunk",
  "audio_data": "base64_encoded_audio",
  "chunk_index": 0
}
```

#### Translation Result
```json
{
  "type": "translation_result",
  "source_text": "Hello",
  "translated_text": "Hola",
  "audio_url": "https://s3.../audio.mp3"
}
```

#### End Session
```json
{
  "type": "end_session"
}
```

#### Error
```json
{
  "type": "error",
  "message": "Error description",
  "code": "ERROR_CODE"
}
```

## Error Responses

### 400 Bad Request
```json
{
  "detail": "Invalid request parameters",
  "errors": [
    {
      "field": "email",
      "message": "Invalid email format"
    }
  ]
}
```

### 401 Unauthorized
```json
{
  "detail": "Could not validate credentials"
}
```

### 403 Forbidden
```json
{
  "detail": "Insufficient permissions"
}
```

### 404 Not Found
```json
{
  "detail": "Resource not found"
}
```

### 429 Too Many Requests
```json
{
  "detail": "Daily translation limit exceeded",
  "retry_after": 3600,
  "limit": 100,
  "remaining": 0
}
```

### 500 Internal Server Error
```json
{
  "detail": "Internal server error",
  "request_id": "uuid"
}
```

## Rate Limiting

### Free Tier
- 100 requests/minute
- 1,000 requests/hour
- 100 translations/day

### Premium Tier
- 1,000 requests/minute
- 10,000 requests/hour
- 10,000 translations/day

### Enterprise Tier
- Unlimited requests
- Custom rate limits
- Dedicated infrastructure

## Pagination

All list endpoints support pagination:
- `skip`: Number of records to skip (default: 0)
- `limit`: Number of records to return (default: 20, max: 100)

Response includes:
```json
{
  "data": [...],
  "count": 50,
  "skip": 0,
  "limit": 20,
  "total": 150
}
```

## Filtering & Sorting

### Filtering
Use query parameters:
```
GET /api/v1/history/translations?source_language=en&target_language=es
```

### Sorting
Use `sort_by` and `order` parameters:
```
GET /api/v1/history/translations?sort_by=created_at&order=desc
```

## Webhooks (Enterprise)

Enterprise users can configure webhooks for events:

### Events
- `translation.completed`
- `conversation.started`
- `conversation.ended`
- `device.connected`
- `device.disconnected`
- `subscription.updated`

### Webhook Payload
```json
{
  "event": "translation.completed",
  "timestamp": "2024-01-01T12:00:00Z",
  "data": {
    "translation_id": "uuid",
    "user_id": "uuid",
    "source_language": "en",
    "target_language": "es"
  }
}
```

## SDK Examples

### Python
```python
import requests

# Login
response = requests.post(
    "https://api.translationearbuds.com/api/v1/auth/login",
    json={"username": "user@example.com", "password": "password"}
)
token = response.json()["access_token"]

# Translate text
response = requests.post(
    "https://api.translationearbuds.com/api/v1/translate/text",
    headers={"Authorization": f"Bearer {token}"},
    json={
        "text": "Hello",
        "source_language": "en",
        "target_language": "es"
    }
)
print(response.json()["translated_text"])
```

### JavaScript
```javascript
// Login
const loginResponse = await fetch(
  'https://api.translationearbuds.com/api/v1/auth/login',
  {
    method: 'POST',
    headers: {'Content-Type': 'application/json'},
    body: JSON.stringify({
      username: 'user@example.com',
      password: 'password'
    })
  }
);
const {access_token} = await loginResponse.json();

// Translate text
const translateResponse = await fetch(
  'https://api.translationearbuds.com/api/v1/translate/text',
  {
    method: 'POST',
    headers: {
      'Authorization': `Bearer ${access_token}`,
      'Content-Type': 'application/json'
    },
    body: JSON.stringify({
      text: 'Hello',
      source_language: 'en',
      target_language: 'es'
    })
  }
);
const translation = await translateResponse.json();
console.log(translation.translated_text);
```

## API Versioning

The API uses URL versioning:
- Current version: `v1`
- Base path: `/api/v1/`

When breaking changes are introduced, a new version will be released (e.g., `/api/v2/`).

## Support

- Documentation: https://docs.translationearbuds.com
- API Status: https://status.translationearbuds.com
- Support Email: api-support@translationearbuds.com
- Developer Forum: https://forum.translationearbuds.com
