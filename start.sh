#!/bin/bash

# Advanced Computer Lab - Quick Start Script
# This script starts all services with a single command

set -e

echo "========================================="
echo "Advanced Computer Lab - Docker Setup"
echo "========================================="
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "Error: Docker is not installed. Please install Docker first."
    exit 1
fi

# Check if Docker Compose is installed
if ! command -v docker-compose &> /dev/null; then
    echo "Error: Docker Compose is not installed. Please install Docker Compose first."
    exit 1
fi

# Check if .env file exists
if [ ! -f .env ]; then
    echo "Creating .env file from .env.example..."
    cp .env.example .env
    echo ".env file created. You can edit it if needed."
    echo ""
fi

echo "Starting Docker containers..."
echo ""

# Start the services
docker-compose up -d

echo ""
echo "========================================="
echo "Services are starting..."
echo "========================================="
echo ""
echo "Waiting for services to be ready..."
sleep 5

# Check service status
echo ""
echo "Service Status:"
docker-compose ps

echo ""
echo "========================================="
echo "Accessing the Application:"
echo "========================================="
echo ""
echo "Frontend:  http://localhost:3000"
echo "Backend:   http://localhost:5000"
echo "MongoDB:   localhost:27017"
echo ""
echo "View logs with: docker-compose logs -f"
echo "Stop services with: docker-compose down"
echo ""
echo "========================================="
