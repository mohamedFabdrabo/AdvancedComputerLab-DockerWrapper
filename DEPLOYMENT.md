# Production Deployment Guide

This guide covers deploying the Advanced Computer Lab project to a production environment using Docker.

## Pre-Deployment Checklist

- [ ] All tests passing locally
- [ ] Code reviewed and merged to main/production branch
- [ ] Database migrations prepared (if any)
- [ ] Environment variables configured
- [ ] SSL/TLS certificates obtained
- [ ] Backend and frontend optimized for production
- [ ] Monitoring and logging configured
- [ ] Backup strategy planned
- [ ] Rollback plan documented
- [ ] Team notified about deployment

## Server Requirements

### Minimum
- 2 CPU cores
- 4GB RAM
- 20GB SSD
- Ubuntu 20.04 LTS or equivalent
- Static IP address

### Recommended
- 4 CPU cores
- 8GB RAM
- 50GB SSD
- Ubuntu 22.04 LTS
- DNS configured
- CDN for static assets

## Initial Server Setup

### 1. Install Docker and Docker Compose

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Add user to docker group
sudo usermod -aG docker $USER
newgrp docker

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Verify installation
docker --version
docker-compose --version
```

### 2. Set Up Domain and DNS

1. Purchase domain name
2. Point DNS records to server IP:
   ```
   A record: your-domain.com -> your-server-ip
   CNAME record: www.your-domain.com -> your-domain.com
   ```

### 3. Set Up SSL/TLS Certificate

Using Let's Encrypt with Certbot:

```bash
# Install Certbot
sudo apt install certbot python3-certbot-nginx -y

# Get certificate (you'll be prompted for email and to accept terms)
sudo certbot certonly --standalone -d your-domain.com -d www.your-domain.com

# Auto-renewal setup (runs daily)
sudo systemctl enable certbot.timer
sudo systemctl start certbot.timer

# Test renewal
sudo certbot renew --dry-run
```

## Deployment Steps

### 1. Clone Repository

```bash
cd /home/ubuntu
git clone <your-docker-repo-url> AdvancedComputerLab-Docker
cd AdvancedComputerLab-Docker
```

### 2. Clone Application Repositories

```bash
cd /home/ubuntu
git clone <backend-repo-url> AdvancedComputerLab-backend
git clone <frontend-repo-url> AdvancedComputerLab-Frontend
```

### 3. Configure Environment

```bash
cd AdvancedComputerLab-Docker

# Copy and edit environment file
cp .env.example .env
nano .env
```

**Production .env example:**
```bash
# MongoDB Configuration
MONGO_USER=produser
MONGO_PASSWORD=$(openssl rand -base64 32)
MONGO_DB=advancedcomputerlab_prod
MONGO_PORT=27017

# Backend Configuration
BACKEND_PORT=5000
NODE_ENV=production

# Frontend Configuration
FRONTEND_PORT=3000
FRONTEND_API_URL=https://your-domain.com/api

# Application Configuration
APP_ENV=production
```

### 4. Update Production Files

```bash
# Update SSL certificate paths in docker-compose.prod.yml
sed -i 's/your-domain.com/YOUR_ACTUAL_DOMAIN/g' docker-compose.prod.yml

# Update nginx configuration
sed -i 's/your-domain.com/YOUR_ACTUAL_DOMAIN/g' nginx.prod.conf
```

### 5. Create Necessary Directories

```bash
# Create backup directory
mkdir -p backups

# Create logs directory
mkdir -p logs

# Create data directory
mkdir -p data
```

### 6. Deploy Services

```bash
# Build images with production optimizations
docker-compose -f docker-compose.prod.yml build --no-cache

# Start services in background
docker-compose -f docker-compose.prod.yml up -d

# Verify services
docker-compose -f docker-compose.prod.yml ps

# Check logs
docker-compose -f docker-compose.prod.yml logs -f
```

### 7. Verify Deployment

```bash
# Check HTTP redirect
curl -I http://your-domain.com

# Check HTTPS connection
curl -I https://your-domain.com

# Check API
curl -I https://your-domain.com/api/health

# Check frontend
curl https://your-domain.com | head -20
```

## Post-Deployment Configuration

### 1. Set Up Monitoring

```bash
# Install monitoring tools
sudo apt install htop iotop -y

# Monitor Docker resources
watch -n 1 docker stats

# Set up alerts (consider using DataDog, New Relic, or similar)
```

### 2. Configure Backups

```bash
# Create backup script
cat > /home/ubuntu/backup.sh << 'EOF'
#!/bin/bash
BACKUP_DIR="/home/ubuntu/backups"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$BACKUP_DIR/mongodb_$DATE.tar.gz"

cd /home/ubuntu/AdvancedComputerLab-Docker

# Backup MongoDB
docker-compose -f docker-compose.prod.yml exec -T mongodb mongodump -u $MONGO_USER -p $MONGO_PASSWORD --authenticationDatabase admin -o /tmp/dump

docker-compose -f docker-compose.prod.yml exec -T mongodb tar czf /tmp/dump.tar.gz -C /tmp dump

docker cp acl_mongodb_prod:/tmp/dump.tar.gz $BACKUP_FILE

# Keep only last 7 days of backups
find $BACKUP_DIR -name "mongodb_*.tar.gz" -mtime +7 -delete

echo "Backup completed: $BACKUP_FILE"
EOF

chmod +x /home/ubuntu/backup.sh

# Schedule daily backups
crontab -e
# Add: 0 2 * * * /home/ubuntu/backup.sh
```

### 3. Set Up Log Rotation

```bash
# Create logrotate config
sudo tee /etc/logrotate.d/acl << 'EOF'
/home/ubuntu/AdvancedComputerLab-Docker/logs/*.log {
    daily
    rotate 7
    compress
    delaycompress
    notifempty
    create 0640 ubuntu ubuntu
    sharedscripts
}
EOF
```

### 4. System Updates

```bash
# Enable automatic security updates
sudo apt install unattended-upgrades -y
sudo dpkg-reconfigure unattended-upgrades

# Set up firewall
sudo ufw enable
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
```

## Running Maintenance

### Updating Services

```bash
cd /home/ubuntu/AdvancedComputerLab-Docker

# Pull latest code
git pull origin main

# Rebuild and restart
docker-compose -f docker-compose.prod.yml build --no-cache
docker-compose -f docker-compose.prod.yml up -d
```

### Database Maintenance

```bash
# Connect to MongoDB
docker-compose -f docker-compose.prod.yml exec mongodb mongosh -u admin -p

# Inside MongoDB
> use advancedcomputerlab_prod
> db.collection.createIndex()  # Create indexes as needed
> db.collection.find().count()  # Check document counts
```

### View Logs

```bash
# All logs
docker-compose -f docker-compose.prod.yml logs -f

# Specific service
docker-compose -f docker-compose.prod.yml logs -f backend

# Last N lines
docker-compose -f docker-compose.prod.yml logs --tail 100
```

### Restart Services

```bash
# Entire stack
docker-compose -f docker-compose.prod.yml restart

# Specific service
docker-compose -f docker-compose.prod.yml restart backend
```

## Scaling and Performance

### Horizontal Scaling

To run multiple backend instances:

```yaml
# In docker-compose.prod.yml, modify backend service:
backend:
  deploy:
    replicas: 3  # Run 3 instances
```

Then update nginx upstream:

```nginx
upstream backend {
    server backend:5000;  # Load balances across replicas
}
```

### Performance Tuning

```bash
# Increase file descriptors
echo "fs.file-max = 2097152" | sudo tee -a /etc/sysctl.conf
sudo sysctl -p

# Network tuning
echo "net.ipv4.tcp_tw_reuse = 1" | sudo tee -a /etc/sysctl.conf
echo "net.ipv4.ip_local_port_range = 1024 65535" | sudo tee -a /etc/sysctl.conf
sudo sysctl -p

# Docker daemon tuning
sudo tee /etc/docker/daemon.json > /dev/null << 'EOF'
{
  "max-concurrent-downloads": 10,
  "max-concurrent-uploads": 10,
  "insecure-registries": []
}
EOF
sudo systemctl restart docker
```

## Troubleshooting Production Issues

### High CPU Usage

```bash
# Identify process
docker stats

# Check application logs
docker-compose -f docker-compose.prod.yml logs backend

# Check for infinite loops or heavy operations
docker-compose -f docker-compose.prod.yml exec backend top
```

### Memory Leaks

```bash
# Monitor memory over time
watch -n 5 docker stats

# Restart service if needed
docker-compose -f docker-compose.prod.yml restart backend

# Check logs for memory warnings
docker-compose -f docker-compose.prod.yml logs | grep -i memory
```

### Database Performance

```bash
# Connect and check indexes
docker-compose -f docker-compose.prod.yml exec mongodb mongosh

# Inside MongoDB
> db.collection.getIndexes()
> db.collection.explain().find({query})
```

## Rollback Procedure

```bash
# Stop current deployment
docker-compose -f docker-compose.prod.yml down

# Revert to previous version
git checkout previous-commit-hash

# Restart
docker-compose -f docker-compose.prod.yml up -d
```

## Security Checklist

- [ ] SSH key-based authentication configured
- [ ] Root login disabled
- [ ] Firewall rules applied
- [ ] SSL/TLS certificates installed and valid
- [ ] MongoDB credentials changed from defaults
- [ ] Environment variables not exposed in logs
- [ ] Rate limiting configured
- [ ] DDoS protection considered
- [ ] Regular security updates applied
- [ ] Monitoring and alerting active

## Emergency Contacts

- DevOps Lead: [contact]
- Database Admin: [contact]
- Security Team: [contact]

## Documentation Links

- [Docker Production Best Practices](https://docs.docker.com/develop/dev-best-practices/)
- [12 Factor App](https://12factor.net/)
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework)
