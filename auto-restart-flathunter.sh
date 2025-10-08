#!/bin/bash
# Auto-restart Flathunter script for Pi Zero W
# Automatically restarts Flathunter when it crashes

echo "🔄 Starting Flathunter auto-restart service..."

# Configuration
RESTART_DELAY=30  # Wait 30 seconds before restart
LOG_FILE="flathunter-auto-restart.log"
MAX_RESTARTS=10   # Maximum restarts per hour
RESTART_COUNT=0
HOUR_START=$(date +%H)

# Function to log with timestamp
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

# Function to check if we've exceeded restart limit
check_restart_limit() {
    local current_hour=$(date +%H)
    if [ "$current_hour" != "$HOUR_START" ]; then
        # New hour, reset counter
        RESTART_COUNT=0
        HOUR_START=$current_hour
    fi
    
    if [ $RESTART_COUNT -ge $MAX_RESTARTS ]; then
        log "❌ Maximum restarts ($MAX_RESTARTS) reached this hour. Waiting for next hour..."
        sleep 3600  # Wait 1 hour
        RESTART_COUNT=0
        HOUR_START=$(date +%H)
    fi
}

# Function to check system memory
check_memory() {
    local mem_usage=$(free | grep Mem | awk '{printf "%.0f", $3/$2 * 100.0}')
    if [ $mem_usage -gt 90 ]; then
        log "⚠️  High memory usage: ${mem_usage}%. Waiting 60 seconds..."
        sleep 60
    fi
}

# Function to clean up any stuck processes
cleanup() {
    log "🧹 Cleaning up any stuck Flathunter processes..."
    sudo pkill -f flathunt 2>/dev/null || true
    sleep 5
}

# Main restart loop
while true; do
    # Check restart limit
    check_restart_limit
    
    # Check system memory
    check_memory
    
    # Clean up any stuck processes
    cleanup
    
    # Log restart attempt
    RESTART_COUNT=$((RESTART_COUNT + 1))
    log "🚀 Starting Flathunter (attempt #$RESTART_COUNT this hour)..."
    
    # Start Flathunter
    if sudo ./start-flathunter-selenium.sh >> "$LOG_FILE" 2>&1; then
        log "✅ Flathunter completed successfully!"
        log "⏰ Waiting 30 minutes before next cycle..."
        sleep 1800  # Wait 30 minutes (normal cycle time)
    else
        log "❌ Flathunter crashed or failed. Restarting in $RESTART_DELAY seconds..."
        sleep $RESTART_DELAY
    fi
done
