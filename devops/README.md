# DevOps Setup for mpay_task

This directory contains Docker configuration files for containerizing and deploying the Spring Boot application.

## Files Overview

- **`Dockerfile`** - Multi-stage Docker build for the Spring Boot app
- **`.dockerignore`** - Excludes unnecessary files from Docker build context
- **`docker-compose.yml`** - Container orchestration for easy deployment
- **`README.md`** - This documentation file

## Docker Features

### Multi-Stage Build
- **Builder stage**: Uses Maven to compile and package the application
- **Runtime stage**: Lightweight JRE-only image for production

### Security Features
- Non-root user execution
- Minimal attack surface with Alpine Linux
- Proper file permissions

### Performance Optimizations
- Layer caching for faster builds
- JVM tuning for containerized environments
- Health checks for monitoring

## Building and Running

### Option 1: Using Docker Compose (Recommended)

1. **Navigate to the devops directory:**
   ```bash
   cd devops
   ```

2. **Build and run:**
   ```bash
   docker-compose up --build
   ```

3. **Access the application:**
   ```
   http://localhost:8080
   ```

4. **Stop the application:**
   ```bash
   docker-compose down
   ```

### Option 2: Using Docker Commands

1. **Build the image:**
   ```bash
   docker build -f devops/Dockerfile -t mpay_task .
   ```

2. **Run the container:**
   ```bash
   docker run -p 8080:8080 --name mpay_task mpay_task
   ```

3. **Stop and remove:**
   ```bash
   docker stop mpay_task
   docker rm mpay_task
   ```

## Docker Commands Reference

### Build Commands
```bash
# Build with specific tag
docker build -f devops/Dockerfile -t mpay_task:latest .

# Build with no cache
docker build --no-cache -f devops/Dockerfile -t mpay_task .
```

### Run Commands
```bash
# Run in detached mode
docker run -d -p 8080:8080 --name mpay_task mpay_task

# Run with custom environment variables
docker run -d -p 8080:8080 \
  -e JAVA_OPTS="-Xms1g -Xmx2g" \
  --name mpay_task mpay_task

# Run with volume mounting (for development)
docker run -d -p 8080:8080 \
  -v $(pwd)/app:/app \
  --name mpay_task mpay_task
```

### Management Commands
```bash
# View logs
docker logs mpay_task

# Follow logs
docker logs -f simple-web-app

# Execute commands in container
docker exec -it simple-web-app sh

# View container stats
docker stats simple-web-app

# Stop and remove
docker stop simple-web-app && docker rm simple-web-app
```

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `JAVA_OPTS` | `-Xms512m -Xmx1024m -XX:+UseG1GC -XX:+UseContainerSupport` | JVM options |
| `SPRING_PROFILES_ACTIVE` | `docker` | Spring profile |

## Health Checks

The container includes a health check that:
- Runs every 30 seconds
- Tests the application endpoint
- Has a 10-second timeout
- Retries up to 3 times
- Waits 40 seconds before first check

## Production Considerations

### Resource Limits
```bash
docker run -d -p 8080:8080 \
  --memory=1g \
  --cpus=1.0 \
  --name simple-web-app simple-web-app
```

### Network Security
```bash
# Run with custom network
docker network create app-network
docker run -d -p 8080:8080 \
  --network app-network \
  --name simple-web-app simple-web-app
```

### Volume Persistence
```bash
# For logs or data persistence
docker run -d -p 8080:8080 \
  -v app-logs:/app/logs \
  --name simple-web-app simple-web-app
```

## Troubleshooting

### Common Issues

1. **Port already in use:**
   ```bash
   # Check what's using port 8080
   lsof -i :8080
   
   # Use different port
   docker run -p 8081:8080 simple-web-app
   ```

2. **Permission denied:**
   ```bash
   # Check Docker daemon permissions
   sudo usermod -aG docker $USER
   ```

3. **Build failures:**
   ```bash
   # Clean Docker cache
   docker system prune -a
   
   # Rebuild without cache
   docker build --no-cache -f devops/Dockerfile .
   ```

### Debugging

```bash
# Run with interactive shell
docker run -it --rm simple-web-app sh

# Check container logs
docker logs simple-web-app

# Inspect container
docker inspect simple-web-app
```

## Performance Tuning

### JVM Options
```bash
# For high-performance servers
JAVA_OPTS="-Xms2g -Xmx4g -XX:+UseG1GC -XX:+UseContainerSupport -XX:MaxGCPauseMillis=200"

# For memory-constrained environments
JAVA_OPTS="-Xms256m -Xmx512m -XX:+UseG1GC -XX:+UseContainerSupport"
```

### Container Resources
```bash
# Limit memory usage
docker run -d -p 8080:8080 \
  --memory=2g \
  --memory-swap=4g \
  simple-web-app
``` 