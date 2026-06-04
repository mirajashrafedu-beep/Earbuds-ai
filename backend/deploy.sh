#!/bin/bash

# AI Translation Earbuds - Deployment Script
# This script automates the deployment process

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
APP_DIR="/opt/translation-earbuds"
COMPOSE_FILE="docker-compose.production.yml"
ENV_FILE=".env.production"

# Functions
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ $1${NC}"
}

check_requirements() {
    print_info "Checking requirements..."
    
    # Check Docker
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed"
        exit 1
    fi
    print_success "Docker is installed"
    
    # Check Docker Compose
    if ! command -v docker-compose &> /dev/null; then
        print_error "Docker Compose is not installed"
        exit 1
    fi
    print_success "Docker Compose is installed"
    
    # Check environment file
    if [ ! -f "$ENV_FILE" ]; then
        print_error "Environment file $ENV_FILE not found"
        print_info "Please create $ENV_FILE from .env.example"
        exit 1
    fi
    print_success "Environment file found"
}

generate_passwords() {
    print_info "Generating secure passwords..."
    
    if ! grep -q "POSTGRES_PASSWORD=" "$ENV_FILE"; then
        POSTGRES_PASSWORD=$(openssl rand -base64 32)
        echo "POSTGRES_PASSWORD=$POSTGRES_PASSWORD" >> "$ENV_FILE"
        print_success "PostgreSQL password generated"
    fi
    
    if ! grep -q "REDIS_PASSWORD=" "$ENV_FILE"; then
        REDIS_PASSWORD=$(openssl rand -base64 32)
        echo "REDIS_PASSWORD=$REDIS_PASSWORD" >> "$ENV_FILE"
        print_success "Redis password generated"
    fi
    
    if ! grep -q "SECRET_KEY=" "$ENV_FILE" || grep -q "CHANGE_THIS" "$ENV_FILE"; then
        SECRET_KEY=$(python3 -c "import secrets; print(secrets.token_urlsafe(64))")
        sed -i "s/SECRET_KEY=.*/SECRET_KEY=$SECRET_KEY/" "$ENV_FILE"
        print_success "Secret key generated"
    fi
}

build_images() {
    print_info "Building Docker images..."
    docker-compose -f "$COMPOSE_FILE" build
    print_success "Docker images built"
}

start_services() {
    print_info "Starting services..."
    docker-compose -f "$COMPOSE_FILE" up -d
    print_success "Services started"
}

wait_for_services() {
    print_info "Waiting for services to be healthy..."
    
    # Wait for PostgreSQL
    for i in {1..30}; do
        if docker-compose -f "$COMPOSE_FILE" exec -T postgres pg_isready -U translation_user &> /dev/null; then
            print_success "PostgreSQL is ready"
            break
        fi
        if [ $i -eq 30 ]; then
            print_error "PostgreSQL failed to start"
            exit 1
        fi
        sleep 2
    done
    
    # Wait for Redis
    for i in {1..30}; do
        if docker-compose -f "$COMPOSE_FILE" exec -T redis redis-cli ping &> /dev/null; then
            print_success "Redis is ready"
            break
        fi
        if [ $i -eq 30 ]; then
            print_error "Redis failed to start"
            exit 1
        fi
        sleep 2
    done
    
    # Wait for API
    for i in {1..30}; do
        if curl -f http://localhost:8000/api/health &> /dev/null; then
            print_success "API is ready"
            break
        fi
        if [ $i -eq 30 ]; then
            print_error "API failed to start"
            exit 1
        fi
        sleep 2
    done
}

run_migrations() {
    print_info "Running database migrations..."
    docker-compose -f "$COMPOSE_FILE" exec -T api alembic upgrade head
    print_success "Migrations completed"
}

show_status() {
    print_info "Service Status:"
    docker-compose -f "$COMPOSE_FILE" ps
}

show_logs() {
    print_info "Recent logs:"
    docker-compose -f "$COMPOSE_FILE" logs --tail=50
}

# Main deployment flow
main() {
    echo "========================================="
    echo "AI Translation Earbuds - Deployment"
    echo "========================================="
    echo ""
    
    check_requirements
    generate_passwords
    build_images
    start_services
    wait_for_services
    run_migrations
    
    echo ""
    echo "========================================="
    print_success "Deployment completed successfully!"
    echo "========================================="
    echo ""
    
    show_status
    
    echo ""
    print_info "API is running at: http://localhost:8000"
    print_info "API Documentation: http://localhost:8000/docs"
    print_info "Health Check: http://localhost:8000/api/health"
    echo ""
    print_info "To view logs: docker-compose -f $COMPOSE_FILE logs -f"
    print_info "To stop services: docker-compose -f $COMPOSE_FILE down"
    echo ""
}

# Handle script arguments
case "${1:-deploy}" in
    deploy)
        main
        ;;
    start)
        start_services
        ;;
    stop)
        print_info "Stopping services..."
        docker-compose -f "$COMPOSE_FILE" down
        print_success "Services stopped"
        ;;
    restart)
        print_info "Restarting services..."
        docker-compose -f "$COMPOSE_FILE" restart
        print_success "Services restarted"
        ;;
    logs)
        docker-compose -f "$COMPOSE_FILE" logs -f
        ;;
    status)
        show_status
        ;;
    update)
        print_info "Updating application..."
        git pull origin main
        build_images
        docker-compose -f "$COMPOSE_FILE" up -d
        run_migrations
        print_success "Application updated"
        ;;
    backup)
        print_info "Creating backup..."
        ./scripts/backup.sh
        print_success "Backup completed"
        ;;
    *)
        echo "Usage: $0 {deploy|start|stop|restart|logs|status|update|backup}"
        exit 1
        ;;
esac
