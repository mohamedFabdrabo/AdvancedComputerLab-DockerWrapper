# Setup Instructions

This document provides detailed setup instructions for running the Advanced Computer Lab project with Docker.

## System Requirements

- **Docker**: 20.10+
- **Docker Compose**: 1.29+
- **RAM**: At least 4GB available
- **Disk Space**: At least 2GB free
- **OS**: Windows 10+, macOS 10.14+, or Linux (any modern distribution)

## Installation

### macOS and Linux Users

```bash
# 1. Navigate to the docker directory
cd AdvancedComputerLab-Docker

# 2. Make the start script executable
chmod +x start.sh

# 3. Run the startup script
./start.sh
```

### Windows Users

```bash
# 1. Navigate to the docker directory
cd AdvancedComputerLab-Docker

# 2. Run the startup script
start.bat
```

## Verifying Installation

After running the startup script, verify all services are running:

```bash
docker-compose ps
```

You should see output similar to:

```
NAME                COMMAND                  SERVICE     STATUS      PORTS
acl_backend         npm start                backend     Up          0.0.0.0:5000->5000/tcp
acl_frontend        nginx -g daemon off;     frontend    Up          0.0.0.0:3000->3000/tcp
acl_mongodb         mongod                   mongodb     Up          0.0.0.0:27017->27017/tcp
```

## First Time Setup

1. **Verify Services Start**
   - Frontend should be accessible at http://localhost:3000
   - Backend API should be accessible at http://localhost:5000
   - Check logs for any errors: `docker-compose logs`

2. **Test Database Connection**
   - Try creating a new user or accessing an existing resource
   - The backend should successfully connect to MongoDB

3. **Check Network Communication**
   - Open browser console (F12 on frontend)
   - Make sure API calls are going to `http://localhost:5000`

## Customizing Configuration

### Custom Ports

Edit `.env` file and modify:

```bash
# For non-standard ports (if the defaults are in use)
BACKEND_PORT=5001
FRONTEND_PORT=3001
MONGO_PORT=27018
```

Then restart: `docker-compose restart`

### Custom MongoDB Credentials

Edit `.env` file:

```bash
MONGO_USER=myuser
MONGO_PASSWORD=mypassword
MONGO_DB=mydb
```

**Important**: Only change this BEFORE first startup. Changing after will not update existing data.

### Adding Environment Variables to Backend

Edit `docker-compose.yml` in the backend service environment section:

```yaml
backend:
  environment:
    PORT: 5000
    BB_URL_TEST: mongodb://...
    NODE_ENV: ${NODE_ENV:-development}
    # Add your custom variables here
    CUSTOM_VAR: value
```

## Daily Workflow

### Starting Development

```bash
# Using the startup script
./start.sh              # macOS/Linux
start.bat              # Windows

# Or using docker-compose directly
docker-compose up -d

# Or using make (if available)
make start
```

### Viewing Logs

```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f backend
docker-compose logs -f frontend
docker-compose logs -f mongodb
```

### Stopping Development

```bash
# Using docker-compose
docker-compose down

# Or using make
make stop
```

### Restarting Services

```bash
docker-compose restart
# or specific service
docker-compose restart backend
```

## Database Access

### Using MongoDB Compass

1. Download [MongoDB Compass](https://www.mongodb.com/products/compass)
2. Create new connection with URI:
   ```
   mongodb://root:password@localhost:27017/advancedcomputerlab?authSource=admin
   ```
3. Browse collections and data

### Using Command Line

```bash
# Connect to MongoDB container
docker-compose exec mongodb mongosh -u root -p password --authenticationDatabase admin

# Inside mongosh:
> use advancedcomputerlab
> db.yourCollection.find()
```

## Development Tips

### Hot Reload

The development setup includes volume mounts that enable hot reload:

- **Backend**: Changes to JavaScript files trigger automatic reload (with appropriate npm setup)
- **Frontend**: React Scripts automatically detects changes and reloads

### Debugging

#### Backend Debugging

1. View real-time logs:
   ```bash
   docker-compose logs -f backend
   ```

2. Check for connection errors:
   ```bash
   docker-compose logs backend | grep -i error
   ```

#### Frontend Debugging

1. Open DevTools in browser (F12)
2. Check Console tab for errors
3. View network tab to see API calls

### Rebuilding Images

If dependencies change in package.json:

```bash
docker-compose build --no-cache
docker-compose up -d
```

## Performance Optimization

### For Production

1. Update `.env` with production settings:
   ```
   NODE_ENV=production
   ```

2. Rebuild without development dependencies:
   ```bash
   docker-compose build
   ```

3. Consider using a reverse proxy (nginx) in front of the services

### Reduce Memory Usage

Add resource limits in `docker-compose.yml`:

```yaml
services:
  backend:
    deploy:
      resources:
        limits:
          cpus: '1'
          memory: 512M
```

## Upgrading Services

### Update MongoDB Version

Edit `docker-compose.yml`:
```yaml
mongodb:
  image: mongo:6.0  # Change version
```

Then rebuild: `docker-compose up -d --force-recreate`

### Update Node Version

Edit `Dockerfile.backend`:
```dockerfile
FROM node:16-alpine  # Change version
```

Then rebuild: `docker-compose build --no-cache`

## Backing Up Data

### Backup MongoDB

```bash
# Create backup
docker-compose exec mongodb mongodump -u root -p password --authenticationDatabase admin -o /backup

# To restore (copy data back to container first)
docker-compose exec mongodb mongorestore /backup
```

### Backup Volumes

```bash
# Stop services
docker-compose down

# Backup mongodb_data volume
docker run --rm -v mongodb_data:/data -v $(pwd)/backup:/backup alpine tar czf /backup/mongodb_data.tar.gz -C /data .

# Restart services
docker-compose up -d
```

## Next Steps

- Read the main [README.md](README.md) for more information
- Check [TROUBLESHOOTING.md](TROUBLESHOOTING.md) if you encounter issues
- Review Docker Compose configuration in `docker-compose.yml`
- Check Dockerfile configurations for backend and frontend
