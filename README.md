# Advanced Computer Lab - Docker Wrapper

This is a Docker wrapper repository for the Advanced Computer Lab project. It provides a one-command setup to run both the backend and frontend services along with MongoDB.

## Prerequisites

- Docker (version 20.10 or higher)
- Docker Compose (version 1.29 or higher)
- At least 4GB of available RAM

## Quick Start

### 1. Clone/Initialize Repository Structure

If you have not already cloned the backend and frontend repositories, use one of the following options.

Option A: Clone with helper script

Unix/Linux/macOS:
```bash
cd AdvancedComputerLab-Docker
./setup-repos.sh
```
Windows (PowerShell/CMD):
```bat
cd AdvancedComputerLab-Docker
setup-repos.bat
```

Option B: Clone manually

```bash
cd ..
git clone https://github.com/mohamedFabdrabo/AdvancedComputerLab-backend.git
git clone https://github.com/alieldab3/AdvancedComputerLab-Frontend.git
cd AdvancedComputerLab-Docker
```

Ensure you have the following folder structure:
```
Development Directory/
├── AdvancedComputerLab-backend/
├── AdvancedComputerLab-Frontend/
└── AdvancedComputerLab-Docker/  # This repository
```
The backend Repo: https://github.com/mohamedFabdrabo/AdvancedComputerLab-backend
The front end Repo: https://github.com/alieldab3/AdvancedComputerLab-Frontend

### 2. Setup Environment Variables

```bash
cd AdvancedComputerLab-Docker
cp .env.example .env
```

Edit `.env` if you need to customize ports or MongoDB credentials.

### 3. Start All Services (Single Command)

```bash
docker-compose up -d
```

This single command will:
- Start MongoDB database
- Start Node.js backend server
- Start React frontend application
- 
### 4. Access the Application

- **Frontend**: http://localhost:3000
- **Backend API**: http://localhost:5000
- **MongoDB**: localhost:27017

### 5. (Optional) Initiate the database with testing data:

```bash
docker exec acl_backend node seed.js
```

## Common Commands

### View Logs
```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f backend
docker-compose logs -f frontend
docker-compose logs -f mongodb
```

### Stop All Services
```bash
docker-compose down
```

### Stop and Remove All Data (including database)
```bash
docker-compose down -v
```

### Rebuild Containers
```bash
docker-compose build
```

### Restart Services
```bash
docker-compose restart
```

## Configuration

### Environment Variables

Edit `.env` file to customize:

| Variable | Default | Description |
|----------|---------|-------------|
| `MONGO_USER` | root | MongoDB root username |
| `MONGO_PASSWORD` | password | MongoDB root password |
| `MONGO_DB` | advancedcomputerlab | MongoDB database name |
| `MONGO_PORT` | 27017 | MongoDB port |
| `BACKEND_PORT` | 5000 | Backend API port |
| `FRONTEND_PORT` | 3000 | Frontend port |
| `NODE_ENV` | development | Node environment |

### Adding Environment Variables for Backend

If the backend needs additional environment variables (like API keys), add them to the `environment` section in `docker-compose.yml` under the `backend` service.
## Development Workflow

### Hot Reload

The docker-compose setup includes volume mounts for both backend and frontend, enabling hot reload during development:

- Backend changes: Automatically detected (requires npm with watch enabled)
- Frontend changes: Automatically detected (React Scripts watch mode)

### Accessing Database

Connect to MongoDB using MongoDB Compass or any MongoDB client:
- Connection String: `mongodb://root:password@localhost:27017/advancedcomputerlab?authSource=admin`

## Production Deployment

For production deployment:

1. Update `.env` with production values:
   - Set `NODE_ENV=production`
   - Use strong MongoDB credentials
   - Use appropriate API URLs

2. Rebuild with production optimizations:
```bash
docker-compose build --no-cache
```

3. Run with resource limits:
```bash
docker-compose up -d
```

4. Set up reverse proxy (nginx/Apache) in front of the services
5. Enable HTTPS/SSL certificates
6. Set up monitoring and logging

## Repository References

If you want to view or contribute to the source code directly on GitHub, use these repositories:

- Backend: https://github.com/mohamedFabdrabo/AdvancedComputerLab-backend
- Frontend: https://github.com/alieldab3/AdvancedComputerLab-Frontend

For local setup, see `setup-repos.sh` and `setup-repos.bat`.

## Service Descriptions

### MongoDB
- Image: mongo:5.0
- Purpose: Main database
- Health Check: Every 10 seconds

### Backend
- Based on Node.js 12.19.0
- Express.js REST API
- Port: 5000
- Depends on: MongoDB

### Frontend
- Based on React 17
- Built with nginx for production-like environment
- Port: 3000
- Depends on: Backend

## Contributing

When making changes to the Dockerfiles or docker-compose configuration:

1. Test locally with `docker-compose up -d`
2. Verify all services start correctly
3. Test the application flow end-to-end
4. Document any changes to environment variables
5. Update this README if needed

## Additional Resources

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [MongoDB Docker Hub](https://hub.docker.com/_/mongo)
- [Node.js Docker Hub](https://hub.docker.com/_/node)
- [Nginx Docker Hub](https://hub.docker.com/_/nginx)

## License

This wrapper repository follows the same license as the main project.

## Support

For issues related to:
- **Backend logic**: See AdvancedComputerLab-backend repository
- **Frontend logic**: See AdvancedComputerLab-Frontend repository
- **Docker setup**: Create an issue in this repository (AdvancedComputerLab-Docker)
