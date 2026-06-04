# Server Deployment Guide

This guide covers deploying the AI Translation Earbuds backend to a production server.

## Deployment Options

### Option 1: Docker Compose (Recommended for Single Server)
Best for: Small to medium deployments, development, staging

### Option 2: Kubernetes
Best for: Large scale, high availability, multi-region

### Option 3: AWS ECS/Fargate
Best for: Cloud-native, auto-scaling, managed infrastructure

---

## Option 1: Docker Compose Deployment (Quick Start)

### Prerequisites

**Server Requirements:**
- Ubuntu 20.04+ or similar Linux distribution
- 4 CPU cores minimum (8 recommended)
- 8GB RAM minimum (16GB recommended)
- 50GB disk space minimum (100GB recommended)
- Public IP address
- Domain name (optional but recommended)

**Software Requirements:**
- Docker 24.0+
- Docker Compose 2.0+
- Nginx (for reverse proxy)
- Certbot (for SSL certificates)

### Step 1: Server Setup

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Install Nginx
sudo apt install nginx -y

# Install Certbot for SSL
sudo apt install certbot python3-certbot-nginx -y

# Logout and login again for Docker group to take effect
exit
```

### Step 2: Clone Repository

```bash
# Create application directory
sudo mkdir -p /opt/translation-earbuds
sudo chown $USER:$USER /opt/translation-earbuds
cd /opt/translation-earbuds

# Clone repository
git clone https://github.com/yourorg/earbude-ai.git .

# Or upload files via SCP
# scp -r ./backend user@server:/opt/translation-earbuds/
```

### Step 3: Configure Environment

```bash
cd /opt/translation-earbuds/backend

# Create production environment file
cp .env.example .env.production

# Edit environment variables
nano .env.production
```

**Production Environment Variables:**
```env
# Application
ENVIRONMENT=production
DEBUG=False
APP_NAME=Translation Earbuds API

# Database
DATABASE_URL=postgresql://translation_user:STRONG_PASSWORD_HERE@postgres:5432/translation_db
DATABASE_POOL_SIZE=20
DATABASE_MAX_OVERFLOW=80

# Redis
REDIS_URL=redis://redis:6379/0
REDIS_CACHE_TTL=3600

# Security
SECRET_KEY=GENERATE_STRONG_SECRET_KEY_HERE_64_CHARS_MIN
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=15
REFRESH_TOKEN_EXPIRE_DAYS=30

# CORS (Update with your domain)
CORS_ORIGINS=["https://yourdomain.com","https://app.yourdomain.com"]

# AI Services
OPENAI_API_KEY=your_openai_api_key_here
GOOGLE_TRANSLATE_API_KEY=your_google_api_key_here
ELEVENLABS_API_KEY=your_elevenlabs_api_key_here

# Whisper Model
WHISPER_MODEL=medium
WHISPER_DEVICE=cpu

# AWS (for S3 storage)
AWS_ACCESS_KEY_ID=your_aws_access_key
AWS_SECRET_ACCESS_KEY=your_aws_secret_key
AWS_S3_BUCKET=translation-audio-files
AWS_REGION=us-east-1

# Rate Limiting
RATE_LIMIT_PER_MINUTE=100
RATE_LIMIT_PER_HOUR=1000

# WebSocket
WS_MAX_CONNECTIONS=10000
WS_HEARTBEAT_INTERVAL=30

# Monitoring
SENTRY_DSN=your_sentry_dsn_here
ENABLE_METRICS=True
```

**Generate Secret Key:**
```bash
python3 -c "import secrets; print(secrets.token_urlsafe(64))"
```

### Step 4: Create Production Docker Compose

Create `docker-compose.production.yml`:

```yaml
version: '3.8'

services:
  # PostgreSQL Database
  postgres:
    image: postgres:15-alpine
    container_name: translation-postgres
    restart: always
    environment:
      POSTGRES_DB: translation_db
      POSTGRES_USER: translation_user
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
      POSTGRES_INITDB_ARGS: "-E UTF8"
    volumes:
      - postgres_data:/var/lib/postgresql/data
      - ./init-db.sql:/docker-entrypoint-initdb.d/init-db.sql
    ports:
      - "127.0.0.1:5432:5432"
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U translation_user -d translation_db"]
      interval: 10s
      timeout: 5s
      retries: 5
    networks:
      - translation-network

  # Redis Cache
  redis:
    image: redis:7-alpine
    container_name: translation-redis
    restart: always
    command: redis-server --appendonly yes --requirepass ${REDIS_PASSWORD}
    volumes:
      - redis_data:/data
    ports:
      - "127.0.0.1:6379:6379"
    healthcheck:
      test: ["CMD", "redis-cli", "--raw", "incr", "ping"]
      interval: 10s
      timeout: 5s
      retries: 5
    networks:
      - translation-network

  # FastAPI Backend
  api:
    build:
      context: .
      dockerfile: Dockerfile.production
    container_name: translation-api
    restart: always
    env_file:
      - .env.production
    environment:
      - DATABASE_URL=postgresql://translation_user:${POSTGRES_PASSWORD}@postgres:5432/translation_db
      - REDIS_URL=redis://:${REDIS_PASSWORD}@redis:6379/0
    ports:
      - "127.0.0.1:8000:8000"
    depends_on:
      postgres:
        condition: service_healthy
      redis:
        condition: service_healthy
    volumes:
      - ./logs:/app/logs
      - ./uploads:/app/uploads
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8000/health"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 40s
    networks:
      - translation-network
    deploy:
      resources:
        limits:
          cpus: '2'
          memory: 4G
        reservations:
          cpus: '1'
          memory: 2G

  # Nginx Reverse Proxy
  nginx:
    image: nginx:alpine
    container_name: translation-nginx
    restart: always
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx/nginx.conf:/etc/nginx/nginx.conf:ro
      - ./nginx/conf.d:/etc/nginx/conf.d:ro
      - ./certbot/conf:/etc/letsencrypt:ro
      - ./certbot/www:/var/www/certbot:ro
      - nginx_logs:/var/log/nginx
    depends_on:
      - api
    networks:
      - translation-network

  # Certbot for SSL
  certbot:
    image: certbot/certbot
    container_name: translation-certbot
    volumes:
      - ./certbot/conf:/etc/letsencrypt
      - ./certbot/www:/var/www/certbot
    entrypoint: "/bin/sh -c 'trap exit TERM; while :; do certbot renew; sleep 12h & wait $${!}; done;'"

volumes:
  postgres_data:
    driver: local
  redis_data:
    driver: local
  nginx_logs:
    driver: local

networks:
  translation-network:
    driver: bridge
```

### Step 5: Create Production Dockerfile

Create `Dockerfile.production`:

```dockerfile
FROM python:3.11-slim

# Set working directory
WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    ffmpeg \
    libsndfile1 \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY app/ ./app/
COPY alembic/ ./alembic/
COPY alembic.ini .

# Create necessary directories
RUN mkdir -p /app/logs /app/uploads

# Create non-root user
RUN useradd -m -u 1000 appuser && \
    chown -R appuser:appuser /app
USER appuser

# Expose port
EXPOSE 8000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=40s --retries=3 \
    CMD curl -f http://localhost:8000/health || exit 1

# Run application
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000", "--workers", "4"]
```

### Step 6: Configure Nginx

Create `nginx/conf.d/translation-api.conf`:

```nginx
# Rate limiting
limit_req_zone $binary_remote_addr zone=api_limit:10m rate=10r/s;
limit_req_zone $binary_remote_addr zone=auth_limit:10m rate=5r/m;

# Upstream backend
upstream api_backend {
    least_conn;
    server api:8000 max_fails=3 fail_timeout=30s;
}

# HTTP to HTTPS redirect
server {
    listen 80;
    server_name api.yourdomain.com;

    location /.well-known/acme-challenge/ {
        root /var/www/certbot;
    }

    location / {
        return 301 https://$server_name$request_uri;
    }
}

# HTTPS server
server {
    listen 443 ssl http2;
    server_name api.yourdomain.com;

    # SSL certificates
    ssl_certificate /etc/letsencrypt/live/api.yourdomain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/api.yourdomain.com/privkey.pem;

    # SSL configuration
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;
    ssl_session_cache shared:SSL:10m;
    ssl_session_timeout 10m;

    # Security headers
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;

    # Logging
    access_log /var/log/nginx/api_access.log;
    error_log /var/log/nginx/api_error.log;

    # Max body size
    client_max_body_size 10M;

    # API endpoints
    location /api/ {
        limit_req zone=api_limit burst=20 nodelay;

        proxy_pass http://api_backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;

        # Timeouts
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
        proxy_read_timeout 60s;
    }

    # Auth endpoints (stricter rate limit)
    location /api/v1/auth/ {
        limit_req zone=auth_limit burst=5 nodelay;

        proxy_pass http://api_backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # WebSocket endpoint
    location /ws/ {
        proxy_pass http://api_backend;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;

        # WebSocket timeouts
        proxy_connect_timeout 7d;
        proxy_send_timeout 7d;
        proxy_read_timeout 7d;
    }

    # API documentation
    location /docs {
        proxy_pass http://api_backend;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # Health check
    location /health {
        proxy_pass http://api_backend;
        access_log off;
    }
}
```

### Step 7: Obtain SSL Certificate

```bash
# Create nginx directory
mkdir -p nginx/conf.d certbot/conf certbot/www

# Copy nginx configuration
# (Use the configuration from Step 6)

# Start nginx temporarily for certificate
sudo docker-compose -f docker-compose.production.yml up -d nginx

# Obtain certificate
sudo docker-compose -f docker-compose.production.yml run --rm certbot certonly \
    --webroot \
    --webroot-path=/var/www/certbot \
    --email your-email@example.com \
    --agree-tos \
    --no-eff-email \
    -d api.yourdomain.com

# Restart nginx with SSL
sudo docker-compose -f docker-compose.production.yml restart nginx
```

### Step 8: Deploy Application

```bash
# Set passwords
export POSTGRES_PASSWORD=$(openssl rand -base64 32)
export REDIS_PASSWORD=$(openssl rand -base64 32)

# Save passwords securely
echo "POSTGRES_PASSWORD=$POSTGRES_PASSWORD" >> .env.production
echo "REDIS_PASSWORD=$REDIS_PASSWORD" >> .env.production

# Build and start services
docker-compose -f docker-compose.production.yml build
docker-compose -f docker-compose.production.yml up -d

# Check logs
docker-compose -f docker-compose.production.yml logs -f

# Run database migrations
docker-compose -f docker-compose.production.yml exec api alembic upgrade head

# Create initial admin user (optional)
docker-compose -f docker-compose.production.yml exec api python scripts/create_admin.py
```

### Step 9: Verify Deployment

```bash
# Check service status
docker-compose -f docker-compose.production.yml ps

# Test health endpoint
curl https://api.yourdomain.com/health

# Test API documentation
# Open browser: https://api.yourdomain.com/docs

# Check logs
docker-compose -f docker-compose.production.yml logs api
docker-compose -f docker-compose.production.yml logs postgres
docker-compose -f docker-compose.production.yml logs redis
```

### Step 10: Set Up Monitoring

Create `docker-compose.monitoring.yml`:

```yaml
version: '3.8'

services:
  # Prometheus
  prometheus:
    image: prom/prometheus:latest
    container_name: translation-prometheus
    restart: always
    volumes:
      - ./monitoring/prometheus.yml:/etc/prometheus/prometheus.yml
      - prometheus_data:/prometheus
    command:
      - '--config.file=/etc/prometheus/prometheus.yml'
      - '--storage.tsdb.path=/prometheus'
    ports:
      - "127.0.0.1:9090:9090"
    networks:
      - translation-network

  # Grafana
  grafana:
    image: grafana/grafana:latest
    container_name: translation-grafana
    restart: always
    environment:
      - GF_SECURITY_ADMIN_PASSWORD=${GRAFANA_PASSWORD}
      - GF_SERVER_ROOT_URL=https://monitoring.yourdomain.com
    volumes:
      - grafana_data:/var/lib/grafana
      - ./monitoring/grafana/dashboards:/etc/grafana/provisioning/dashboards
      - ./monitoring/grafana/datasources:/etc/grafana/provisioning/datasources
    ports:
      - "127.0.0.1:3000:3000"
    depends_on:
      - prometheus
    networks:
      - translation-network

volumes:
  prometheus_data:
  grafana_data:

networks:
  translation-network:
    external: true
```

### Step 11: Set Up Backups

Create backup script `scripts/backup.sh`:

```bash
#!/bin/bash

# Configuration
BACKUP_DIR="/opt/backups/translation-earbuds"
DATE=$(date +%Y%m%d_%H%M%S)
RETENTION_DAYS=30

# Create backup directory
mkdir -p $BACKUP_DIR

# Backup PostgreSQL
docker-compose -f docker-compose.production.yml exec -T postgres \
    pg_dump -U translation_user translation_db | \
    gzip > $BACKUP_DIR/postgres_$DATE.sql.gz

# Backup Redis
docker-compose -f docker-compose.production.yml exec -T redis \
    redis-cli --rdb /data/dump.rdb
docker cp translation-redis:/data/dump.rdb $BACKUP_DIR/redis_$DATE.rdb

# Backup environment files
cp .env.production $BACKUP_DIR/env_$DATE.backup

# Remove old backups
find $BACKUP_DIR -name "*.gz" -mtime +$RETENTION_DAYS -delete
find $BACKUP_DIR -name "*.rdb" -mtime +$RETENTION_DAYS -delete
find $BACKUP_DIR -name "*.backup" -mtime +$RETENTION_DAYS -delete

echo "Backup completed: $DATE"
```

Make executable and add to cron:

```bash
chmod +x scripts/backup.sh

# Add to crontab (daily at 2 AM)
crontab -e
# Add line:
0 2 * * * /opt/translation-earbuds/backend/scripts/backup.sh >> /var/log/translation-backup.log 2>&1
```

### Step 12: Set Up Log Rotation

Create `/etc/logrotate.d/translation-earbuds`:

```
/opt/translation-earbuds/backend/logs/*.log {
    daily
    rotate 14
    compress
    delaycompress
    notifempty
    create 0640 appuser appuser
    sharedscripts
    postrotate
        docker-compose -f /opt/translation-earbuds/backend/docker-compose.production.yml restart api
    endscript
}
```

---

## Maintenance Commands

### View Logs
```bash
# All services
docker-compose -f docker-compose.production.yml logs -f

# Specific service
docker-compose -f docker-compose.production.yml logs -f api

# Last 100 lines
docker-compose -f docker-compose.production.yml logs --tail=100 api
```

### Restart Services
```bash
# All services
docker-compose -f docker-compose.production.yml restart

# Specific service
docker-compose -f docker-compose.production.yml restart api
```

### Update Application
```bash
# Pull latest code
git pull origin main

# Rebuild and restart
docker-compose -f docker-compose.production.yml build api
docker-compose -f docker-compose.production.yml up -d api

# Run migrations
docker-compose -f docker-compose.production.yml exec api alembic upgrade head
```

### Database Operations
```bash
# Access PostgreSQL
docker-compose -f docker-compose.production.yml exec postgres psql -U translation_user -d translation_db

# Run migrations
docker-compose -f docker-compose.production.yml exec api alembic upgrade head

# Rollback migration
docker-compose -f docker-compose.production.yml exec api alembic downgrade -1

# Create backup
docker-compose -f docker-compose.production.yml exec postgres pg_dump -U translation_user translation_db > backup.sql
```

### Redis Operations
```bash
# Access Redis CLI
docker-compose -f docker-compose.production.yml exec redis redis-cli

# Clear cache
docker-compose -f docker-compose.production.yml exec redis redis-cli FLUSHALL

# Monitor Redis
docker-compose -f docker-compose.production.yml exec redis redis-cli MONITOR
```

---

## Security Checklist

- [ ] Change all default passwords
- [ ] Generate strong SECRET_KEY
- [ ] Configure firewall (UFW)
- [ ] Set up fail2ban
- [ ] Enable SSL/TLS
- [ ] Configure rate limiting
- [ ] Set up monitoring and alerts
- [ ] Regular security updates
- [ ] Backup encryption
- [ ] Access logging
- [ ] API key rotation
- [ ] Database encryption at rest

---

## Troubleshooting

### Service Won't Start
```bash
# Check logs
docker-compose -f docker-compose.production.yml logs api

# Check container status
docker-compose -f docker-compose.production.yml ps

# Restart service
docker-compose -f docker-compose.production.yml restart api
```

### Database Connection Error
```bash
# Check PostgreSQL is running
docker-compose -f docker-compose.production.yml ps postgres

# Check connection
docker-compose -f docker-compose.production.yml exec postgres pg_isready

# Check logs
docker-compose -f docker-compose.production.yml logs postgres
```

### High Memory Usage
```bash
# Check resource usage
docker stats

# Restart services
docker-compose -f docker-compose.production.yml restart

# Clear Redis cache
docker-compose -f docker-compose.production.yml exec redis redis-cli FLUSHALL
```

### SSL Certificate Issues
```bash
# Renew certificate
docker-compose -f docker-compose.production.yml run --rm certbot renew

# Check certificate
openssl s_client -connect api.yourdomain.com:443 -servername api.yourdomain.com
```

---

## Performance Optimization

### Enable Caching
- Redis for API responses
- CDN for static assets
- Browser caching headers

### Database Optimization
- Connection pooling
- Query optimization
- Indexes on frequently queried columns
- Read replicas for scaling

### Application Optimization
- Async/await for I/O operations
- Worker processes (4-8 recommended)
- Request compression (gzip)
- Rate limiting

---

## Monitoring & Alerts

### Key Metrics to Monitor
- API response time
- Error rate
- Request count
- Database connections
- Memory usage
- CPU usage
- Disk space
- SSL certificate expiry

### Set Up Alerts
- Email alerts for errors
- Slack/Discord webhooks
- PagerDuty for critical issues
- SMS for downtime

---

## Next Steps

1. Set up monitoring dashboards
2. Configure automated backups
3. Set up CI/CD pipeline
4. Load testing
5. Security audit
6. Documentation updates
7. Team training

---

**Deployment Complete! 🚀**

Your API is now running at: https://api.yourdomain.com
API Documentation: https://api.yourdomain.com/docs
