# 🚀 mpay_task - Complete CI/CD Project

A modern Java Spring Boot web application with full CI/CD pipeline integration using GitLab CI, Docker, and automated deployment.

## 📁 Project Structure

```
Mpay_task/
├── app/                          # Java Spring Boot Application
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/com/example/
│   │   │   │   ├── SimpleWebAppApplication.java
│   │   │   │   └── controller/
│   │   │   │       ├── HomeController.java
│   │   │   │       └── HealthController.java
│   │   │   └── resources/
│   │   │       ├── templates/
│   │   │       │   └── index.html
│   │   │       ├── application.properties
│   │   │       └── application-prod.properties
│   │   └── test/
│   │       ├── java/com/example/controller/
│   │       │   └── HomeControllerTest.java
│   │       └── resources/
│   │           └── application-test.properties
│   ├── pom.xml
│   └── README.md
├── devops/                       # Docker & Container Configuration
│   ├── Dockerfile
│   ├── .dockerignore
│   ├── docker-compose.yml
│   └── README.md
├── gitlab-ci/                    # CI/CD Pipeline Configuration
│   ├── .gitlab-ci.yml
│   ├── docker-compose.prod.yml
│   ├── deploy.sh
│   └── README.md
└── README.md                     # This file
```

## ✨ Features

### 🌐 Web Application
- **Spring Boot 3.2.0** with Java 17
- **Thymeleaf** templating engine
- **Responsive UI** with modern CSS
- **Form handling** with personalized greetings
- **Health check endpoints** for monitoring
- **Environment profiles** (dev, test, prod)

### 🐳 Containerization
- **Multi-stage Dockerfile** for optimized images
- **Docker Compose** for local development
- **Production-ready** configuration
- **Health checks** and monitoring
- **Resource limits** and security

### 🔄 CI/CD Pipeline
- **GitLab CI/CD** integration
- **Automated testing** with coverage reports
- **Docker image building** and registry push
- **SSH-based deployment** to servers
- **Staging/Production** environments
- **Rollback capabilities**

## 🚀 Quick Start

### 1. Local Development

```bash
# Navigate to app directory
cd app

# Build and run with Maven
mvn spring-boot:run

# Or use Docker Compose
cd ../devops
docker-compose up --build
```

### 2. Access the Application
- **Local**: http://localhost:8080
- **Docker**: http://localhost:8080

### 3. Run Tests
```bash
cd app
mvn test
mvn jacoco:report
```

## 🔧 Development Workflow

### 1. Code Changes
```bash
# Make your changes in the app/ directory
# Test locally with Maven or Docker
mvn spring-boot:run
```

### 2. Git Workflow
```bash
# Create feature branch
git checkout -b feature/new-feature

# Make changes and commit
git add .
git commit -m "Add new feature"

# Push to GitLab
git push origin feature/new-feature

# Create merge request
# Pipeline will automatically run tests
```

### 3. Deployment
```bash
# Merge to develop for staging
git checkout develop
git merge feature/new-feature
git push origin develop

# Merge to main for production
git checkout main
git merge develop
git push origin main
```

## 🐳 Docker Commands

### Build Image
```bash
# From project root
docker build -f devops/Dockerfile -t mpay_task .

# From devops directory
cd devops
docker build -t mpay_task ..
```

### Run Container
```bash
# Basic run
docker run -p 8080:8080 mpay_task

# With custom environment
docker run -p 8080:8080 \
  -e SPRING_PROFILES_ACTIVE=prod \
  -e JAVA_OPTS="-Xms1g -Xmx2g" \
  mpay_task
```

### Docker Compose
```bash
# Development
cd devops
docker-compose up --build

# Production
cd gitlab-ci
docker-compose -f docker-compose.prod.yml up -d
```

## 🔄 CI/CD Pipeline

### Pipeline Stages
1. **Test** - Run unit tests and generate coverage
2. **Build** - Build Docker images
3. **Push** - Push to registry
4. **Deploy** - Deploy to staging/production

### Automatic Triggers
- **Test & Build**: Every push to `main`, `develop`, merge requests
- **Push**: Every push to `main` and `develop`
- **Deploy**: Manual triggers only (for safety)

### Required GitLab Variables
Set these in **Settings > CI/CD > Variables**:

| Variable | Description | Required |
|----------|-------------|----------|
| `SSH_PRIVATE_KEY` | Private SSH key for server access | ✅ |
| `SSH_KNOWN_HOSTS` | Server's SSH host key fingerprint | ✅ |
| `DEPLOY_SERVER` | Server IP/hostname | ✅ |
| `DEPLOY_USER` | SSH username | ❌ |
| `DEPLOY_PATH` | Server deployment path | ❌ |

## 🏗️ Server Deployment

### Prerequisites
- Linux server with Docker and Docker Compose
- SSH access for deployment user
- Port 8080 open in firewall

### Server Setup
```bash
# Create deployment user
sudo adduser deploy
sudo usermod -aG docker deploy

# Setup SSH keys
mkdir -p /home/deploy/.ssh
# Add your public key to authorized_keys

# Install Docker and Docker Compose
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
```

### Initial Deployment
```bash
# Copy configuration files
scp gitlab-ci/docker-compose.prod.yml deploy@server:/opt/mpay_task/
scp gitlab-ci/deploy.sh deploy@server:/opt/mpay_task/

# Make deploy script executable
ssh deploy@server "chmod +x /opt/mpay_task/deploy.sh"
```

## 🧪 Testing

### Unit Tests
```bash
cd app
mvn test
```

### Integration Tests
```bash
cd app
mvn verify
```

### Coverage Report
```bash
cd app
mvn jacoco:report
# View report at: target/site/jacoco/index.html
```

### Test Configuration
- **Test Profile**: `application-test.properties`
- **Coverage**: JaCoCo plugin configured
- **Test Framework**: JUnit 5 with Spring Boot Test

## 🔍 Monitoring & Health Checks

### Health Endpoints
- **`/health`** - Spring Boot Actuator health check
- **`/ping`** - Simple ping endpoint
- **`/`** - Main application page

### Docker Health Checks
- Built-in health checks in Dockerfile
- Health check endpoint monitoring
- Automatic container restart on failure

### Logging
- **Development**: DEBUG level logging
- **Production**: WARN level logging
- **Docker**: JSON format with rotation

## 🔒 Security Features

### Application Security
- Non-root Docker user
- Environment-specific configurations
- Input validation and sanitization

### Infrastructure Security
- SSH key-based authentication
- Docker network isolation
- Resource limits and constraints

### CI/CD Security
- Protected GitLab variables
- SSH key management
- Manual deployment approval

## 📊 Performance & Scaling

### JVM Optimization
- G1 Garbage Collector
- Container-aware memory settings
- Optimized for Docker environments

### Resource Management
- Memory limits: 512MB - 1GB
- CPU limits: 0.5 - 1.0 cores
- Automatic cleanup of old images

### Scaling Considerations
- Horizontal scaling with Docker Swarm
- Load balancer configuration
- Database connection pooling

## 🚨 Troubleshooting

### Common Issues

#### Application Won't Start
```bash
# Check logs
docker logs container-name

# Check health endpoint
curl http://localhost:8080/health

# Verify environment variables
docker exec container-name env
```

#### Pipeline Failures
```bash
# Check GitLab CI logs
# Verify SSH key configuration
# Check server connectivity
```

#### Deployment Issues
```bash
# SSH into server
ssh deploy@server

# Check container status
cd /opt/mpay_task
./deploy.sh status

# View logs
./deploy.sh logs
```

### Debug Commands
```bash
# Container inspection
docker inspect container-name

# Resource usage
docker stats

# Network connectivity
docker network ls
docker network inspect network-name
```

## 🔄 Updates & Maintenance

### Application Updates
1. Make code changes
2. Update version in `pom.xml`
3. Push to GitLab
4. Pipeline builds and tests
5. Manual deployment trigger

### Infrastructure Updates
1. Update Docker images
2. Update server packages
3. Test in staging environment
4. Deploy to production

### Backup & Recovery
- Automatic deployment backups
- Docker image versioning
- Configuration file backups
- Rollback capabilities

## 📚 Additional Resources

### Documentation
- [Spring Boot Documentation](https://spring.io/projects/spring-boot)
- [Docker Documentation](https://docs.docker.com/)
- [GitLab CI/CD Documentation](https://docs.gitlab.com/ee/ci/)

### Best Practices
- [12-Factor App Methodology](https://12factor.net/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [GitLab CI/CD Best Practices](https://docs.gitlab.com/ee/ci/best_practices/)

## 🤝 Contributing

### Development Process
1. Create feature branch
2. Make changes and test locally
3. Run tests and verify coverage
4. Create merge request
5. Code review and approval
6. Merge and deploy

### Code Standards
- Follow Java coding conventions
- Maintain test coverage above 80%
- Use meaningful commit messages
- Document new features

## 📄 License

This project is open source and available under the [MIT License](LICENSE).

## 🆘 Support

For issues and questions:
1. Check the troubleshooting section
2. Review GitLab CI/CD logs
3. Check server logs and status
4. Create an issue in the project repository

---

**Happy Coding! 🎉** 