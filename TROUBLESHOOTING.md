# Troubleshooting Guide

This document helps resolve common issues when running the Advanced Computer Lab with Docker.

## Common Issues and Solutions

### Docker/Docker Compose Issues

#### Docker Daemon Not Running

**Error**: `Cannot connect to the Docker daemon`

**Solution**:
- **Windows**: Open Docker Desktop application
- **macOS**: Click Docker icon in menu bar and start Docker
- **Linux**: Run `sudo systemctl start docker`

#### Docker Compose Command Not Found

**Error**: `docker-compose: command not found`

**Solution**:
- Install Docker Desktop (includes Docker Compose)
- Or install Docker Compose separately: https://docs.docker.com/compose/install/

#### Out of Disk Space

**Error**: `no space left on device` or similar

**Solution**:
```bash
# Clean up unused Docker resources
docker system prune -a

# Remove volumes if needed (WARNING: deletes data)
docker volume prune
```

### Port Issues

#### Port Already in Use

**Error**: `Bind for 0.0.0.0:3000 failed: port is already allocated`

**Solution 1**: Use different ports
```bash
# Edit .env file
BACKEND_PORT=5001
FRONTEND_PORT=3001
MONGO_PORT=27018
```

Then restart: `docker-compose restart`

**Solution 2**: Find and stop conflicting service
```bash
# Windows
netstat -ano | findstr :3000
taskkill /PID <PID> /F

# macOS/Linux
lsof -i :3000
kill -9 <PID>
```

#### Port Forwarding Issues on Windows

**Issue**: Port forwarding not working on Windows WSL2

**Solution**:
1. Open PowerShell as Administrator
2. Run:
   ```powershell
   netsh interface portproxy add v4tov4 listenport=3000 listenaddress=0.0.0.0 connectport=3000 connectaddress=127.0.0.1
   ```

### Service Startup Issues

#### Services Stuck in "restarting" State

**Error**: Docker Compose logs show `Restarting...`

**Solution**:
```bash
# Check logs for the error
docker-compose logs backend
docker-compose logs frontend

# Restart all services
docker-compose restart

# Or rebuild and restart
docker-compose build --no-cache
docker-compose up -d
```

#### Container Exits Immediately

**Error**: Service container stops immediately after starting

**Solution**:
1. Check logs:
   ```bash
   docker-compose logs <service-name>
   ```

2. Common causes:
   - Missing dependencies (check npm install output)
   - Incorrect environment variables
   - Port conflicts
   - Database connection issues

### MongoDB Issues

#### MongoDB Connection Refused

**Error**: `MongoError: connect ECONNREFUSED 127.0.0.1:27017`

**Solution**:
1. Verify MongoDB container is running:
   ```bash
   docker-compose ps mongodb
   ```

2. Check MongoDB logs:
   ```bash
   docker-compose logs mongodb
   ```

3. Restart MongoDB:
   ```bash
   docker-compose restart mongodb
   ```

#### MongoDB Authentication Failed

**Error**: `Authentication failed` or `Invalid username/password`

**Solution**:
1. Verify credentials in `.env` match `docker-compose.yml`
2. If you changed credentials mid-way, remove old volume:
   ```bash
   docker-compose down -v
   docker-compose up -d
   ```

#### Database Not Persisting

**Error**: Data disappears after restart

**Solution**:
1. Don't use `docker-compose down -v` (the `-v` flag removes volumes)
2. Use just: `docker-compose down`
3. Check volume exists: `docker volume ls`
4. Verify volume mount in `docker-compose.yml`

### Backend Issues

#### Backend Can't Connect to MongoDB

**Error**: Backend logs show connection errors to MongoDB

**Solution**:
1. Verify MongoDB is healthy:
   ```bash
   docker-compose exec mongodb mongosh --eval "db.adminCommand('ping')"
   ```

2. Check network connectivity:
   ```bash
   docker-compose exec backend ping mongodb
   ```

3. Verify connection string in `docker-compose.yml`

#### Backend Port Conflicts

**Error**: `Error: listen EADDRINUSE :::5000`

**Solution**:
1. Change port in `.env`: `BACKEND_PORT=5001`
2. Update frontend to call new URL if needed
3. Restart: `docker-compose up -d`

#### Dependencies Not Installing

**Error**: `npm ERR!` or missing modules

**Solution**:
```bash
# Rebuild with no cache
docker-compose build --no-cache backend
docker-compose up -d backend

# Or manually:
docker-compose exec backend npm install
```

#### Backend Crashes with Stack Overflow

**Error**: `RangeError: Maximum call stack size exceeded`

**Solution**:
1. Check for circular dependencies in code
2. Increase Node memory limit in `Dockerfile.backend`:
   ```dockerfile
   CMD ["node", "--max-old-space-size=2048", "index.js"]
   ```

### Frontend Issues

#### Page Shows "Cannot GET /"

**Error**: Accessing http://localhost:3000 shows error message

**Solution**:
1. Check frontend container is running:
   ```bash
   docker-compose ps frontend
   ```

2. Check logs:
   ```bash
   docker-compose logs frontend
   ```

3. Verify React build succeeded:
   ```bash
   docker-compose build --no-cache frontend
   docker-compose up -d frontend
   ```

#### API Calls Failing (Frontend)

**Error**: Network requests to backend returning 404/5xx

**Solutions**:

1. **Check backend is running**:
   ```bash
   docker-compose ps backend
   docker-compose logs backend
   ```

2. **Verify API URL in frontend**:
   - Check React code uses correct backend URL
   - Should match value in `.env`: `REACT_APP_API_URL`

3. **Check CORS configuration**:
   - Backend must have frontend URL in CORS allowed origins
   - Verify in backend code: `http://localhost:3000` is allowed

4. **Test API directly**:
   ```bash
   curl http://localhost:5000/your-endpoint
   ```

#### Blank White Page on Frontend

**Error**: Page loads but shows nothing

**Solution**:
1. Check browser console for JavaScript errors (F12)
2. Check frontend logs: `docker-compose logs frontend`
3. Clear browser cache and do hard refresh (Ctrl+Shift+R)
4. Rebuild frontend: `docker-compose build --no-cache frontend`

#### Static Files Not Loading

**Error**: CSS/JS files returning 404

**Solution**:
1. Verify nginx.conf is correct
2. Check that React build completed successfully
3. Rebuild frontend: `docker-compose build --no-cache frontend`

### Container Permission Issues

#### Permission Denied Error

**Error**: `Permission denied` when writing to volumes

**Solution**:
1. Change volume permissions (Linux):
   ```bash
   sudo chown -R 1000:1000 ../AdvancedComputerLab-backend
   sudo chown -R 1000:1000 ../AdvancedComputerLab-Frontend
   ```

2. Or run Docker with user permissions
3. Or use named volumes instead

### Memory Issues

#### Out of Memory When Running Containers

**Error**: `Cannot allocate memory` or OOM killer messages

**Solution**:
1. Increase Docker memory allocation:
   - **Windows/Mac**: Docker Desktop → Preferences → Resources → Increase Memory
   - **Linux**: Increase swap space

2. Add memory limits to services:
   ```yaml
   services:
     backend:
       deploy:
         resources:
           limits:
             memory: 512M
   ```

### Network Issues

#### Containers Can't Reach Each Other

**Error**: `Cannot resolve service hostname` or connection refused

**Solution**:
1. Verify services are on same network:
   ```bash
   docker network ls
   docker network inspect acl_network
   ```

2. Check service names match in docker-compose.yml
3. Restart entire stack: `docker-compose restart`

#### Can't Access from Other Machines

**Error**: Services not accessible from other computers

**Solution**:
1. Instead of `localhost`, use machine IP address:
   ```
   http://192.168.x.x:3000
   ```

2. Open firewall ports:
   - **Windows**: Windows Defender Firewall → Allow app through firewall
   - **macOS**: System Preferences → Security & Privacy
   - **Linux**: `sudo ufw allow 3000 3000/tcp` etc.

3. Check port binding in `docker-compose.yml` - should be `0.0.0.0:port`

## General Debugging Steps

### 1. Check Overall Status
```bash
docker-compose ps
```

### 2. View All Logs
```bash
docker-compose logs
```

### 3. Rebuild Everything
```bash
docker-compose build --no-cache
docker-compose up -d
```

### 4. Full Reset (WARNING: Deletes Data)
```bash
docker-compose down -v
docker-compose up -d
```

### 5. Access Container Shell
```bash
# Backend
docker-compose exec backend sh

# Frontend
docker-compose exec frontend sh

# MongoDB
docker-compose exec mongodb mongosh
```

### 6. Test Service Connectivity
```bash
# From backend, ping MongoDB
docker-compose exec backend ping mongodb

# From frontend, test backend
docker-compose exec frontend wget -O- http://backend:5000
```

## Getting More Help

1. **Check Docker logs**: `docker-compose logs -f`
2. **Run diagnostics**:
   ```bash
   docker system info
   docker ps -a
   docker volume ls
   docker network ls
   ```

3. **Search error online**: Copy exact error message into search engine
4. **Check repository issues**: Look for similar reported issues in the GitHub repositories

## Still Need Help?

1. Provide error logs and error messages
2. Include output of: `docker-compose ps` and `docker system info`
3. Mention your OS and Docker version
4. Describe what you're trying to do

Contact the repository maintainers with this information for faster resolution.
