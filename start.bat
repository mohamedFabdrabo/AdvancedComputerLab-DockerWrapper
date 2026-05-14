@echo off
REM Advanced Computer Lab - Quick Start Script for Windows
REM This script starts all services with a single command

setlocal enabledelayedexpansion

echo.
echo =========================================
echo Advanced Computer Lab - Docker Setup
echo =========================================
echo.

REM Check if Docker is installed
docker --version >nul 2>&1
if errorlevel 1 (
    echo Error: Docker is not installed. Please install Docker Desktop first.
    pause
    exit /b 1
)

REM Check if Docker Compose is installed
docker-compose --version >nul 2>&1
if errorlevel 1 (
    echo Error: Docker Compose is not installed. Please install Docker Desktop first.
    pause
    exit /b 1
)

REM Check if .env file exists
if not exist .env (
    echo Creating .env file from .env.example...
    copy .env.example .env
    echo .env file created. You can edit it if needed.
    echo.
)

echo Starting Docker containers...
echo.

REM Start the services
docker-compose up -d

echo.
echo =========================================
echo Services are starting...
echo =========================================
echo.
echo Waiting for services to be ready...
timeout /t 5 /nobreak

REM Check service status
echo.
echo Service Status:
docker-compose ps

echo.
echo =========================================
echo Accessing the Application:
echo =========================================
echo.
echo Frontend:  http://localhost:3000
echo Backend:   http://localhost:5000
echo MongoDB:   localhost:27017
echo.
echo View logs with: docker-compose logs -f
echo Stop services with: docker-compose down
echo.
echo =========================================
pause
