#!/bin/bash

# Quick Deploy Script - One Command Deployment
# Usage: curl -sSL https://raw.githubusercontent.com/yourorg/earbude-ai/main/backend/quick-deploy.sh | bash

set -e

echo "========================================="
echo "AI Translation Earbuds - Quick Deploy"
echo "========================================="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Please run as root (use sudo)"
    exit 1
fi

# Install Docker if not present
if ! command -v docker &> /dev/null; then
    echo "Installing Docker..."
    curl -fsSL https://get.docker.com -o get-docker.sh
    sh get-docker.sh
    rm get-docker.sh
    echo "✓ Docker installed"
fi

# Install Docker Compose if not present
if ! command -v docker-compose &> /dev/null; then
    echo "Installing Docker Compose..."
    curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose
    echo "✓ Docker Compose installed"
fi

# Create application directory
APP_DIR="/opt/translation-earbuds"
mkdir -p $APP_DIR
cd $APP_DIR

# Clone or update repository
if [ -d ".git" ]; then
    echo "Updating repository..."
    git pull origin main
else
    echo "Cloning repository..."
    git clone https://github.com/yourorg/earbude-ai.git .
fi

cd backend

# Create environment file if not exists
if [ ! -f ".env.production" ]; then
    echo "Creating environment file..."
    cp .env.example .env.production
    
    # Generate passwords
    POSTGRES_PASSWORD=$(openssl rand -base64 32)
    REDIS_PASSWORD=$(openssl rand -base64 32)
    SECRET_KEY=$(python3 -c "import secrets; print(secrets.token_urlsafe(64))")
    
    # Update environment file
    sed -i "s/POSTGRES_PASSWORD=.*/POSTGRES_PASSWORD=$POSTGRES_PASSWORD/" .env.production
    sed -i "s/REDIS_PASSWORD=.*/REDIS_PASSWORD=$REDIS_PASSWORD/" .env.production
    sed -i "s/SECRET_KEY=.*/SECRET_KEY=$SECRET_KEY/" .env.production
    sed -i "s/DEBUG=True/DEBUG=False/" .env.production
    sed -i "s/ENVIRONMENT=development/ENVIRONMENT=production/" .env.production
    
    echo "✓ Environment configured"
fi

# Make deploy script executable
chmod +x deploy.sh

# Run deployment
./deploy.sh deploy

echo ""
echo "========================================="
echo "✓ Deployment Complete!"
echo "========================================="
echo ""
echo "Your API is running at: http://$(hostname -I | awk '{print $1}'):8000"
echo "API Documentation: http://$(hostname -I | awk '{print $1}'):8000/docs"
echo ""
echo "Next steps:"
echo "1. Configure your domain name"
echo "2. Set up SSL certificate"
echo "3. Update API keys in .env.production"
echo "4. Configure firewall rules"
echo ""
echo "For more information, see: SERVER_DEPLOYMENT.md"
