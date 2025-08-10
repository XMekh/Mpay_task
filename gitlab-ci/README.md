# GitLab CI/CD Pipeline Setup

This directory contains the complete CI/CD pipeline configuration for deploying the mpay_task application to production servers.

## 🚀 Pipeline Overview

The pipeline consists of 4 main stages:
1. **Test** - Run unit tests and generate coverage reports
2. **Build** - Build Docker images with Maven and Docker
3. **Push** - Push images to Docker registry (GitLab Registry or Docker Hub)
4. **Deploy** - Deploy to staging/production servers via SSH

## 📁 Files Structure

```
gitlab-ci/
├── .gitlab-ci.yml          # Main CI/CD pipeline configuration
├── docker-compose.prod.yml # Production docker-compose file
├── deploy.sh               # Server-side deployment script
└── README.md               # This documentation
```

## ⚙️ Prerequisites

### 1. GitLab Project Setup
- GitLab project with CI/CD enabled
- GitLab Runner configured (or GitLab.com shared runners)
- Project access tokens or deploy keys

### 2. Docker Registry
Choose one of the following:

#### Option A: GitLab Registry (Recommended)
- Automatically available with GitLab
- Uses `$CI_REGISTRY` and `$CI_REGISTRY_IMAGE` variables
- No additional configuration needed

#### Option B: Docker Hub
- Docker Hub account
- Personal access token
- Update variables in `.gitlab-ci.yml`:
  ```yaml
  REGISTRY_URL: "docker.io"
  REGISTRY_USER: "your-dockerhub-username"
  REGISTRY_IMAGE: "your-dockerhub-username/mpay_task"
  ```

### 3. Target Server Setup
- Linux server with Docker and Docker Compose installed
- SSH access for deployment user
- Proper firewall configuration (port 8080 open)

## 🔐 Required GitLab Variables

Set these variables in your GitLab project: **Settings > CI/CD > Variables**

| Variable | Description | Required | Protected | Masked |
|----------|-------------|----------|-----------|---------|
| `SSH_PRIVATE_KEY` | Private SSH key for server access | ✅ | ✅ | ✅ |
| `SSH_KNOWN_HOSTS` | Server's SSH host key fingerprint | ✅ | ❌ | ❌ |
| `DEPLOY_SERVER` | Server IP/hostname | ✅ | ❌ | ❌ |
| `DEPLOY_USER` | SSH username (default: deploy) | ❌ | ❌ | ❌ |
| `DEPLOY_PATH` | Server deployment path | ❌ | ❌ | ❌ |

### How to Get SSH Known Hosts
```bash
ssh-keyscan -H your-server-ip >> ~/.ssh/known_hosts
cat ~/.ssh/known_hosts | grep your-server-ip
```

## 🏗️ Server Setup Instructions

### 1. Create Deployment User
```bash
# On your server
sudo adduser deploy
sudo usermod -aG docker deploy
sudo mkdir -p /opt/mpay_task
sudo chown deploy:deploy /opt/mpay_task
```

### 2. Setup SSH Key Authentication
```bash
# On your server as deploy user
mkdir -p ~/.ssh
chmod 700 ~/.ssh

# Add your public key to authorized_keys
echo "your-public-key-here" >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

### 3. Install Docker and Docker Compose
```bash
# Install Docker (Ubuntu/Debian)
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
```

### 4. Deploy Initial Configuration
```bash
# Copy files to server
scp gitlab-ci/docker-compose.prod.yml deploy@your-server:/opt/simple-web-app/
scp gitlab-ci/deploy.sh deploy@your-server:/opt/simple-web-app/

# Make deploy script executable
ssh deploy@your-server "chmod +x /opt/simple-web-app/deploy.sh"
```

## 🔄 Pipeline Workflow

### Automatic Triggers
- **Test & Build**: Every push to `main`, `develop`, and merge requests
- **Push**: Every push to `main` and `develop` branches
- **Deploy**: Manual triggers only (for safety)

### Deployment Process
1. **Staging** (`develop` branch):
   - Automatic build and push
   - Manual deployment trigger
   - Deploys to staging environment

2. **Production** (`main` branch):
   - Automatic build and push
   - Manual deployment trigger
   - Deploys to production environment

3. **Rollback**:
   - Manual trigger available
   - Restores previous deployment from backup

## 🚀 Running the Pipeline

### 1. First Time Setup
```bash
# Push your code to GitLab
git add .
git commit -m "Initial commit with CI/CD pipeline"
git push origin main
```

### 2. Monitor Pipeline
- Go to **CI/CD > Pipelines** in GitLab
- Watch the pipeline progress through stages
- Check logs for any errors

### 3. Deploy to Staging
- After successful build and push
- Go to **CI/CD > Pipelines**
- Click on the latest pipeline
- Click **deploy:staging** job
- Click **Play** button

### 4. Deploy to Production
- After staging deployment verification
- Merge `develop` to `main`
- Trigger **deploy:production** job

## 🛠️ Server Management

### Using the Deploy Script
```bash
# SSH into your server
ssh deploy@your-server

# Navigate to app directory
cd /opt/simple-web-app

# Check status
./deploy.sh status

# View logs
./deploy.sh logs

# Restart services
./deploy.sh restart

# Manual deployment
./deploy.sh deploy v1.2.0

# Rollback if needed
./deploy.sh rollback
```

### Monitoring and Logs
```bash
# View container status
docker-compose -f docker-compose.prod.yml ps

# View logs
docker-compose -f docker-compose.prod.yml logs -f

# Check resource usage
docker stats
```

## 🔧 Customization

### Environment-Specific Configurations
Create environment-specific compose files:
- `docker-compose.staging.yml`
- `docker-compose.production.yml`

### Adding More Services
Extend the pipeline to include:
- Database migrations
- Cache warming
- Load balancer configuration
- Monitoring setup

### Security Enhancements
- Use GitLab's built-in secrets management
- Implement approval gates for production
- Add vulnerability scanning
- Set up automated backups

## 🚨 Troubleshooting

### Common Issues

#### 1. SSH Connection Failed
```bash
# Check SSH key format
# Ensure key is added to GitLab variables
# Verify server SSH configuration
```

#### 2. Docker Build Failed
```bash
# Check Docker daemon is running
# Verify Dockerfile syntax
# Check available disk space
```

#### 3. Deployment Failed
```bash
# Check server logs
# Verify Docker Compose file
# Check port availability
```

#### 4. Health Check Failed
```bash
# Check application logs
# Verify health check endpoint
# Check resource constraints
```

### Debug Commands
```bash
# Test SSH connection
ssh -i /path/to/key deploy@your-server

# Check Docker status
docker info
docker-compose version

# View pipeline logs
# Go to GitLab > CI/CD > Pipelines > Job > View Logs
```

## 📊 Monitoring and Alerts

### Health Checks
- Built-in Docker health checks
- GitLab pipeline status monitoring
- Server resource monitoring

### Logs
- Application logs via Docker
- Deployment logs in `/var/log/deploy.log`
- GitLab pipeline logs

### Metrics
- Container resource usage
- Application response times
- Deployment frequency

## 🔒 Security Best Practices

1. **Use protected variables** for sensitive data
2. **Limit SSH key permissions** on server
3. **Regular security updates** for server and containers
4. **Network isolation** with Docker networks
5. **Resource limits** to prevent DoS attacks
6. **Regular backups** of deployment configurations

## 📈 Scaling Considerations

### Horizontal Scaling
- Use Docker Swarm or Kubernetes
- Load balancer configuration
- Database connection pooling

### Vertical Scaling
- Adjust JVM memory settings
- Container resource limits
- Server specifications

### Monitoring
- Prometheus + Grafana
- ELK stack for logs
- Custom health check endpoints

## 🎯 Next Steps

1. **Set up GitLab variables**
2. **Configure target server**
3. **Test pipeline with staging deployment**
4. **Deploy to production**
5. **Set up monitoring and alerts**
6. **Implement backup strategies**

## 📞 Support

For issues with:
- **GitLab CI/CD**: Check GitLab documentation
- **Docker**: Review Docker logs and documentation
- **Server**: Check system logs and SSH configuration
- **Application**: Review Spring Boot logs and health checks 