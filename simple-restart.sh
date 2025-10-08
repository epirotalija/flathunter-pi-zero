#!/bin/bash
# Simple auto-restart Flathunter script for Pi Zero W

echo "🔄 Starting simple Flathunter auto-restart..."

while true; do
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting Flathunter..."
    
    # Start Flathunter
    sudo ./start-flathunter-selenium.sh
    
    # If it exits, wait 30 seconds and restart
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Flathunter stopped. Restarting in 30 seconds..."
    sleep 30
done
