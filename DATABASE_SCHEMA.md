# Database Schema

## Overview
PostgreSQL database schema for the Translation Earbuds ecosystem.

## Entity Relationship Diagram

```
┌─────────────┐       ┌──────────────┐       ┌─────────────────┐
│    Users    │───────│   Devices    │       │  Subscriptions  │
│             │ 1   * │              │       │                 │
│ - id        │       │ - id         │       │ - id            │
│ - email     │       │ - user_id    │       │ - user_id       │
│ - password  │       │ - serial     │       │ - plan_type     │
│ - name      │       │ - type       │       │ - status        │
│ - tier      │       │ - firmware   │       │ - expires_at    │
└─────────────┘       └──────────────┘       └─────────────────┘
       │                                              │
       │ 1                                            │
       │                                              │
       │ *                                            │
┌─────────────────┐       ┌──────────────────┐      │
│  Translations   │       │  Conversations   │      │
│                 │       │                  │      │
│ - id            │       │ - id             │      │
│ - user_id       │       │ - user_id        │      │
│ - source_lang   │       │ - title          │      │
│ - target_lang   │       │ - participants   │      │
│ - source_text   │       │ - mode           │      │
│ - translated    │       │ - started_at     │      │
│ - audio_url     │       │ - ended_at       │      │
│ - duration      │       └──────────────────┘      │
└─────────────────┘                                  │
       │                                             │
       │ *                                           │
       │                                             │
       │ 1                                           │
┌─────────────────┐       ┌──────────────────┐     │
│ VoiceProfiles   │       │  UsageMetrics    │─────┘
│                 │       │                  │
│ - id            │       │ - id             │
│ - user_id       │       │ - user_id        │
│ - name          │       │ - date           │
│ - model_url     │       │ - translations   │
│ - language      │       │ - audio_minutes  │
└─────────────────┘       └──────────────────┘
```

## Tables

### users
Stores user account information.

```sql
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(255),
    phone_number VARCHAR(20),
    
    -- Subscription
    subscription_tier VARCHAR(20) DEFAULT 'free' CHECK (subscription_tier IN ('free', 'premium', 'enterprise')),
    subscription_expires_at TIMESTAMP,
    
    -- Profile
    profile_picture_url VARCHAR(500),
    preferred_language VARCHAR(10) DEFAULT 'en',
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    is_verified BOOLEAN DEFAULT FALSE,
    email_verified_at TIMESTAMP,
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login_at TIMESTAMP,
    
    -- Indexes
    INDEX idx_users_email (email),
    INDEX idx_users_subscription (subscription_tier),
    INDEX idx_users_created (created_at)
);
```

### devices
Stores information about paired Bluetooth devices.

```sql
CREATE TABLE devices (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    
    -- Device Info
    device_serial VARCHAR(100) UNIQUE NOT NULL,
    device_type VARCHAR(50) NOT NULL, -- 'earbuds', 'phone', 'tablet'
    device_name VARCHAR(255),
    manufacturer VARCHAR(100),
    model VARCHAR(100),
    
    -- Firmware
    firmware_version VARCHAR(50),
    hardware_version VARCHAR(50),
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    battery_level INTEGER CHECK (battery_level BETWEEN 0 AND 100),
    
    -- Connection
    paired_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_connected TIMESTAMP,
    connection_count INTEGER DEFAULT 0,
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Indexes
    INDEX idx_devices_user (user_id),
    INDEX idx_devices_serial (device_serial),
    INDEX idx_devices_active (is_active)
);
```

### translations
Stores individual translation records.

```sql
CREATE TABLE translations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    conversation_id UUID REFERENCES conversations(id) ON DELETE SET NULL,
    
    -- Languages
    source_language VARCHAR(10) NOT NULL,
    target_language VARCHAR(10) NOT NULL,
    detected_language VARCHAR(10),
    
    -- Content
    source_text TEXT NOT NULL,
    translated_text TEXT NOT NULL,
    
    -- Audio
    source_audio_url VARCHAR(500),
    translated_audio_url VARCHAR(500),
    duration_ms INTEGER,
    
    -- Metadata
    translation_engine VARCHAR(50), -- 'google', 'seamless', 'custom'
    confidence_score DECIMAL(3, 2),
    mode VARCHAR(20), -- 'conversation', 'meeting', 'call'
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Indexes
    INDEX idx_translations_user (user_id),
    INDEX idx_translations_conversation (conversation_id),
    INDEX idx_translations_created (created_at),
    INDEX idx_translations_languages (source_language, target_language)
);
```

### conversations
Groups related translations into conversations.

```sql
CREATE TABLE conversations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    
    -- Conversation Info
    title VARCHAR(255),
    description TEXT,
    mode VARCHAR(20) NOT NULL, -- 'one-on-one', 'group', 'meeting'
    
    -- Participants (JSONB for flexibility)
    participants JSONB, -- [{"name": "John", "language": "en"}, ...]
    
    -- Settings
    source_language VARCHAR(10),
    target_language VARCHAR(10),
    auto_save BOOLEAN DEFAULT TRUE,
    
    -- Status
    status VARCHAR(20) DEFAULT 'active', -- 'active', 'ended', 'archived'
    
    -- Timestamps
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ended_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Indexes
    INDEX idx_conversations_user (user_id),
    INDEX idx_conversations_status (status),
    INDEX idx_conversations_started (started_at)
);
```

### voice_profiles
Stores custom voice profiles for voice cloning.

```sql
CREATE TABLE voice_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    
    -- Profile Info
    profile_name VARCHAR(255) NOT NULL,
    description TEXT,
    language VARCHAR(10) NOT NULL,
    
    -- Voice Model
    voice_model_url VARCHAR(500) NOT NULL,
    voice_sample_url VARCHAR(500),
    model_provider VARCHAR(50), -- 'elevenlabs', 'coqui', 'custom'
    
    -- Settings
    pitch DECIMAL(3, 2) DEFAULT 1.0,
    speed DECIMAL(3, 2) DEFAULT 1.0,
    stability DECIMAL(3, 2) DEFAULT 0.5,
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    is_default BOOLEAN DEFAULT FALSE,
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Indexes
    INDEX idx_voice_profiles_user (user_id),
    INDEX idx_voice_profiles_language (language),
    INDEX idx_voice_profiles_active (is_active)
);
```

### subscriptions
Tracks user subscription details.

```sql
CREATE TABLE subscriptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    
    -- Plan Info
    plan_type VARCHAR(20) NOT NULL CHECK (plan_type IN ('free', 'premium', 'enterprise')),
    plan_name VARCHAR(100),
    
    -- Billing
    price_amount DECIMAL(10, 2),
    currency VARCHAR(3) DEFAULT 'USD',
    billing_cycle VARCHAR(20), -- 'monthly', 'yearly'
    
    -- Payment
    payment_method VARCHAR(50),
    payment_provider VARCHAR(50), -- 'stripe', 'razorpay', 'paypal'
    payment_id VARCHAR(255),
    
    -- Status
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'cancelled', 'expired', 'suspended')),
    
    -- Dates
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP,
    cancelled_at TIMESTAMP,
    
    -- Auto-renewal
    auto_renew BOOLEAN DEFAULT TRUE,
    next_billing_date TIMESTAMP,
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Indexes
    INDEX idx_subscriptions_user (user_id),
    INDEX idx_subscriptions_status (status),
    INDEX idx_subscriptions_expires (expires_at)
);
```

### usage_metrics
Tracks user usage for billing and analytics.

```sql
CREATE TABLE usage_metrics (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    
    -- Date
    date DATE NOT NULL,
    
    -- Usage Counts
    translation_count INTEGER DEFAULT 0,
    audio_minutes INTEGER DEFAULT 0,
    api_calls INTEGER DEFAULT 0,
    
    -- Features Used
    voice_cloning_count INTEGER DEFAULT 0,
    meeting_transcription_count INTEGER DEFAULT 0,
    group_conversation_count INTEGER DEFAULT 0,
    
    -- Data Transfer
    data_uploaded_mb DECIMAL(10, 2) DEFAULT 0,
    data_downloaded_mb DECIMAL(10, 2) DEFAULT 0,
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Constraints
    UNIQUE (user_id, date),
    
    -- Indexes
    INDEX idx_usage_metrics_user (user_id),
    INDEX idx_usage_metrics_date (date)
);
```

### api_keys
For enterprise users to access API programmatically.

```sql
CREATE TABLE api_keys (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    
    -- Key Info
    key_name VARCHAR(255) NOT NULL,
    key_hash VARCHAR(255) UNIQUE NOT NULL,
    key_prefix VARCHAR(20) NOT NULL, -- First few chars for identification
    
    -- Permissions
    scopes JSONB, -- ["translate", "history", "devices"]
    rate_limit INTEGER DEFAULT 1000, -- requests per hour
    
    -- Status
    is_active BOOLEAN DEFAULT TRUE,
    
    -- Usage
    last_used_at TIMESTAMP,
    usage_count INTEGER DEFAULT 0,
    
    -- Expiration
    expires_at TIMESTAMP,
    
    -- Timestamps
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    -- Indexes
    INDEX idx_api_keys_user (user_id),
    INDEX idx_api_keys_hash (key_hash),
    INDEX idx_api_keys_active (is_active)
);
```

## Indexes

### Performance Indexes
```sql
-- User lookups
CREATE INDEX idx_users_email_active ON users(email) WHERE is_active = TRUE;

-- Translation history queries
CREATE INDEX idx_translations_user_created ON translations(user_id, created_at DESC);

-- Conversation queries
CREATE INDEX idx_conversations_user_status ON conversations(user_id, status);

-- Device queries
CREATE INDEX idx_devices_user_active ON devices(user_id) WHERE is_active = TRUE;

-- Full-text search on translations
CREATE INDEX idx_translations_source_text ON translations USING gin(to_tsvector('english', source_text));
CREATE INDEX idx_translations_translated_text ON translations USING gin(to_tsvector('english', translated_text));
```

## Triggers

### Update Timestamps
```sql
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply to all tables
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_devices_updated_at BEFORE UPDATE ON devices
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_conversations_updated_at BEFORE UPDATE ON conversations
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_voice_profiles_updated_at BEFORE UPDATE ON voice_profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_subscriptions_updated_at BEFORE UPDATE ON subscriptions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
```

## Views

### Active Users View
```sql
CREATE VIEW active_users AS
SELECT 
    u.id,
    u.email,
    u.full_name,
    u.subscription_tier,
    COUNT(DISTINCT d.id) as device_count,
    COUNT(DISTINCT t.id) as translation_count,
    MAX(t.created_at) as last_translation_at
FROM users u
LEFT JOIN devices d ON u.id = d.user_id AND d.is_active = TRUE
LEFT JOIN translations t ON u.id = t.user_id
WHERE u.is_active = TRUE
GROUP BY u.id, u.email, u.full_name, u.subscription_tier;
```

### Daily Usage Stats
```sql
CREATE VIEW daily_usage_stats AS
SELECT 
    date,
    COUNT(DISTINCT user_id) as active_users,
    SUM(translation_count) as total_translations,
    SUM(audio_minutes) as total_audio_minutes,
    AVG(translation_count) as avg_translations_per_user
FROM usage_metrics
GROUP BY date
ORDER BY date DESC;
```

## Data Retention Policy

### Translation History
- Free tier: 30 days
- Premium tier: 1 year
- Enterprise tier: Unlimited

### Audio Files
- Automatically delete after retention period
- User can manually delete anytime

### Usage Metrics
- Keep aggregated data indefinitely
- Detailed data: 2 years

## Backup Strategy

### Daily Backups
- Full database backup at 2 AM UTC
- Retention: 30 days

### Weekly Backups
- Full backup every Sunday
- Retention: 3 months

### Monthly Backups
- Full backup on 1st of month
- Retention: 1 year

## Security

### Encryption
- Passwords: bcrypt with salt
- API keys: SHA-256 hash
- Sensitive data: AES-256 encryption

### Access Control
- Row-level security (RLS) enabled
- Users can only access their own data
- Admin role for support access

### Audit Logging
- Track all data modifications
- Log authentication attempts
- Monitor API key usage
