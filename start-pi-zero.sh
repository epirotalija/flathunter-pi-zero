#!/bin/bash
# Flathunter Pi Zero Startup Script

echo "🍓 Starting Flathunter on Raspberry Pi Zero..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Starting Docker..."
    sudo systemctl start docker
    sleep 5
fi

# Check if user is in docker group
if ! groups $USER | grep -q docker; then
    echo "⚠️  Adding user to docker group..."
    sudo usermod -aG docker $USER
    echo "🔄 Please log out and log back in, then run this script again."
    exit 1
fi

# Create data directory for persistence
mkdir -p ./data

# Build and start the container
echo "🔨 Building Flathunter Docker image for Pi Zero..."
docker compose build

echo "🚀 Starting Flathunter..."
docker compose up -d

echo "✅ Flathunter is running in the background!"
echo "📊 Check logs with: docker compose logs -f"
echo "🛑 Stop with: docker compose down"

# Show status
docker compose ps
