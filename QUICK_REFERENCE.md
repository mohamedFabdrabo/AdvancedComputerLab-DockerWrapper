# Quick Reference Guide

## Essential Commands

### Starting and Stopping

| Command | Description |
|---------|-------------|
| `docker-compose up -d` | Start all services |
| `docker-compose down` | Stop all services |
| `docker-compose restart` | Restart all services |
| `docker-compose logs -f` | View real-time logs |
| `docker-compose ps` | Show running containers |

### Build and Development

| Command | Description |
|---------|-------------|
| `docker-compose build` | Build images |
| `docker-compose build --no-cache` | Rebuild without cache |
| `docker-compose up -d --build` | Build and start |

### Accessing Services

| URL | Service |
|-----|---------|
| http://localhost:3000 | Frontend application |
| http://localhost:5000 | Backend API |
| mongodb://root:password@localhost:27017 | MongoDB connection string |

### Database Access

```bash
# Connect to MongoDB container
docker-compose exec mongodb mongosh -u root -p password

# Or use MongoDB Compass
# URL: mongodb://root:password@localhost:27017/advancedcomputerlab?authSource=admin
```

### Service Shells

```bash
# Backend shell
docker-compose exec backend sh

# Frontend shell
docker-compose exec frontend sh

# MongoDB shell
docker-compose exec mongodb mongosh -u root -p password
```

### Logs

```bash
# All services
docker-compose logs -f

# Specific service (last 100 lines)
docker-compose logs --tail 100 backend

# Backend only
docker-compose logs -f backend

# Save logs to file
docker-compose logs backend > logs.txt
```

### Debugging

```bash
# Check container health
docker-compose ps

# Get container IP
docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' acl_backend

# Test connectivity between services
docker-compose exec backend ping mongodb

# Check resource usage
docker stats

# View real-time events
docker events
```

## Environment Configuration

### .env File Variables

```bash
# Database
MONGO_USER=root                 # MongoDB username
MONGO_PASSWORD=password         # MongoDB password
MONGO_DB=advancedcomputerlab   # Database name
MONGO_PORT=27017               # MongoDB port

# Backend
BACKEND_PORT=5000              # Backend port
NODE_ENV=development           # Environment (development/production)

# Frontend
FRONTEND_PORT=3000             # Frontend port
REACT_APP_API_URL=http://localhost:5000  # API URL for frontend
```

## Common Scenarios

### Scenario: Ports Already in Use

```bash
# Option 1: Change ports in .env
BACKEND_PORT=5001
FRONTEND_PORT=3001
MONGO_PORT=27018

# Option 2: Stop conflicting service
# Windows:
netstat -ano | findstr :3000
taskkill /PID <PID> /F

# macOS/Linux:
lsof -i :3000
kill -9 <PID>
```

### Scenario: Database Connection Error

```bash
# Check MongoDB status
docker-compose logs mongodb

# Restart MongoDB
docker-compose restart mongodb

# Test connection
docker-compose exec backend ping mongodb
```

### Scenario: Frontend Can't Connect to Backend

```bash
# Check backend is running
docker-compose ps backend

# Check CORS configuration
docker-compose logs backend | grep -i cors

# Test API directly
curl http://localhost:5000/api/endpoint
```

### Scenario: Clean Fresh Start

```bash
# Stop everything and remove volumes
docker-compose down -v

# Rebuild everything
docker-compose build --no-cache

# Start fresh
docker-compose up -d
```

## Performance Optimization

### Increase Resources

Edit `docker-compose.yml`:

```yaml
backend:
  deploy:
    resources:
      limits:
        cpus: '2'
        memory: 1024M
```

### Enable Caching

MongoDB persistence already enabled via volumes.

### Monitor Performance

```bash
# Real-time stats
docker stats

# Memory usage
docker stats --no-stream

# Network stats
docker exec acl_backend netstat -i
```

## Security Quick Tips

1. Never commit `.env` file to git
2. Use strong MongoDB passwords in production
3. Keep Docker and images updated
4. Run security checks: `docker scan image-name`
5. Use secrets for sensitive data in production

## Getting Help

### View Complete Documentation

- [README.md](README.md) - Project overview
- [SETUP.md](SETUP.md) - Detailed setup instructions
- [TROUBLESHOOTING.md](TROUBLESHOOTING.md) - Common issues and solutions
- [DEPLOYMENT.md](DEPLOYMENT.md) - Production deployment guide

### Check Service Logs

```bash
# Most common issues are found in logs
docker-compose logs backend
docker-compose logs frontend
docker-compose logs mongodb
```

### Known Issues

**Port 3000 in use**: Change FRONTEND_PORT in .env

**MongoDB connection fails**: Ensure MongoDB container is running and healthy

**Frontend shows blank page**: Check browser console (F12) and frontend logs

**API calls fail**: Verify backend is running and check CORS configuration

## Useful Links

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Reference](https://docs.docker.com/compose/compose-file/)
- [MongoDB Documentation](https://docs.mongodb.com/)
- [Express.js Guide](https://expressjs.com/)
- [React Documentation](https://react.dev/)

## Example Workflows

### Daily Development Start

```bash
cd AdvancedComputerLab-Docker
docker-compose up -d
# Frontend available at http://localhost:3000
# Backend available at http://localhost:5000
```

### After Code Changes

```bash
# For automatic hot-reload:
# (already enabled via volume mounts)

# Or manual restart
docker-compose restart backend
# or
docker-compose restart frontend
```

### Before Committing Code

```bash
# Check services are healthy
docker-compose ps

# Review logs for errors
docker-compose logs

# Test functionality manually through the UI or API
```

### Clean Up

```bash
# Stop services but keep data
docker-compose down

# Stop everything and remove ALL data
docker-compose down -v

# Clean up unused Docker resources
docker system prune -a
```

## Cheat Sheet Terminal Commands

```bash
# General
docker --version                    # Check Docker version
docker system info                 # System information
docker system prune -a              # Clean up everything

# Containers
docker ps                           # List running containers
docker ps -a                        # List all containers
docker container inspect <id>      # Detailed container info
docker container logs <id>         # Container logs

# Compose (from project directory)
docker-compose config              # Validate docker-compose.yml
docker-compose pull                # Pull latest images
docker-compose build               # Build images
docker-compose up                  # Start services (foreground)
docker-compose up -d               # Start services (background)
docker-compose down                # Stop services
docker-compose down -v             # Stop and remove volumes

# Volumes
docker volume ls                    # List all volumes
docker volume inspect <vol-name>   # Volume details
docker volume prune                # Remove unused volumes

# Network
docker network ls                   # List networks
docker network inspect <name>      # Network details
```

## Tips & Tricks

1. **Use `--no-deps` flag** to avoid restarting dependent services:
   ```bash
   docker-compose up -d --no-deps backend
   ```

2. **Create aliases** for common commands in .bashrc/.zshrc:
   ```bash
   alias dc="docker-compose"
   alias dcup="docker-compose up -d"
   alias dcdown="docker-compose down"
   alias dclogs="docker-compose logs -f"
   ```

3. **Use `--build` flag** to rebuild on start:
   ```bash
   docker-compose up -d --build
   ```

4. **Scale services** (development only):
   ```bash
   docker-compose up -d --scale backend=3
   ```

5. **Use `-f` flag** for different compose files:
   ```bash
   docker-compose -f docker-compose.prod.yml up -d
   ```

This guide covers most day-to-day operations. For more detailed information, refer to the full documentation files.
