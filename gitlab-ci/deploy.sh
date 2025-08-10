#!/bin/bash

# Deployment script for Simple Web App
# This script handles container updates, rollbacks, and health checks

set -e

# Configuration
APP_NAME="mpay_task"
COMPOSE_FILE="docker-compose.prod.yml"
BACKUP_DIR="/opt/backups"
LOG_FILE="/var/log/deploy.log"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Logging function
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

# Error handling
error_exit() {
    log "ERROR: $1"
    exit 1
}

# Check if running as root
if [[ $EUID -eq 0 ]]; then
   error_exit "This script should not be run as root"
fi

# Function to check if container is healthy
check_health() {
    local container_name="$1"
    local max_attempts=30
    local attempt=1
    
    log "Checking health of $container_name..."
    
    while [ $attempt -le $max_attempts ]; do
        # Check Docker health status
        if docker inspect --format='{{.State.Health.Status}}' "$container_name" 2>/dev/null | grep -q "healthy"; then
            log "Container $container_name is healthy"
            return 0
        fi
        
        # Also check if we can reach the health endpoint
        if docker exec "$container_name" wget --no-verbose --tries=1 --spider http://localhost:8080/health 2>/dev/null; then
            log "Container $container_name health endpoint is responding"
            return 0
        fi
        
        log "Attempt $attempt/$max_attempts: Container not healthy yet, waiting..."
        sleep 10
        ((attempt++))
    done
    
    error_exit "Container $container_name failed health check after $max_attempts attempts"
}

# Function to backup current deployment
backup_deployment() {
    log "Creating backup of current deployment..."
    
    if [ -f "$COMPOSE_FILE" ]; then
        local backup_file="$BACKUP_DIR/backup-$(date +%Y%m%d-%H%M%S).yml"
        mkdir -p "$BACKUP_DIR"
        cp "$COMPOSE_FILE" "$backup_file"
        log "Backup created: $backup_file"
    fi
}

# Function to rollback deployment
rollback() {
    local backup_file="$1"
    
    if [ -z "$backup_file" ]; then
        # Find the most recent backup
        backup_file=$(ls -t "$BACKUP_DIR"/backup-*.yml 2>/dev/null | head -1)
    fi
    
    if [ -z "$backup_file" ] || [ ! -f "$backup_file" ]; then
        error_exit "No backup file found for rollback"
    fi
    
    log "Rolling back to: $backup_file"
    
    # Stop current containers
    docker-compose -f "$COMPOSE_FILE" down || true
    
    # Restore backup
    cp "$backup_file" "$COMPOSE_FILE"
    
    # Start containers
    docker-compose -f "$COMPOSE_FILE" up -d
    
    # Wait for health check
    sleep 30
    check_health "${APP_NAME}-prod"
    
    log "Rollback completed successfully"
}

# Function to deploy new version
deploy() {
    local image_tag="${1:-latest}"
    
    log "Starting deployment of $APP_NAME with tag: $image_tag"
    
    # Backup current deployment
    backup_deployment
    
    # Update environment variables
    export IMAGE_TAG="$image_tag"
    
    # Pull new images
    log "Pulling new Docker images..."
    docker-compose -f "$COMPOSE_FILE" pull
    
    # Stop current containers
    log "Stopping current containers..."
    docker-compose -f "$COMPOSE_FILE" down
    
    # Start new containers
    log "Starting new containers..."
    docker-compose -f "$COMPOSE_FILE" up -d
    
    # Wait for containers to start
    log "Waiting for containers to start..."
    sleep 30
    
    # Check health
    check_health "${APP_NAME}-prod"
    
    # Clean up old images
    log "Cleaning up old Docker images..."
    docker image prune -f
    
    log "Deployment completed successfully!"
}

# Function to show deployment status
status() {
    log "Checking deployment status..."
    
    echo "=== Docker Containers ==="
    docker-compose -f "$COMPOSE_FILE" ps
    
    echo -e "\n=== Container Health ==="
    docker-compose -f "$COMPOSE_FILE" ps --format "table {{.Name}}\t{{.Status}}\t{{.Ports}}"
    
    echo -e "\n=== Resource Usage ==="
    docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.NetIO}}"
}

# Function to show logs
logs() {
    local service="${1:-simple-web-app}"
    log "Showing logs for service: $service"
    docker-compose -f "$COMPOSE_FILE" logs -f "$service"
}

# Function to restart services
restart() {
    log "Restarting services..."
    docker-compose -f "$COMPOSE_FILE" restart
    log "Services restarted successfully"
}

# Function to show help
show_help() {
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "Commands:"
    echo "  deploy [TAG]     Deploy new version (default: latest)"
    echo "  rollback [FILE]  Rollback to backup file"
    echo "  status           Show deployment status"
    echo "  logs [SERVICE]   Show service logs"
    echo "  restart          Restart all services"
    echo "  backup           Create backup of current deployment"
    echo "  help             Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 deploy v1.2.0"
    echo "  $0 rollback"
    echo "  $0 status"
}

# Main script logic
case "${1:-help}" in
    deploy)
        deploy "$2"
        ;;
    rollback)
        rollback "$2"
        ;;
    status)
        status
        ;;
    logs)
        logs "$2"
        ;;
    restart)
        restart
        ;;
    backup)
        backup_deployment
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        echo -e "${RED}Unknown command: $1${NC}"
        show_help
        exit 1
        ;;
esac 