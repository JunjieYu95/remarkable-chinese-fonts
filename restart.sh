#!/bin/bash
# ============================================================================
# reMarkable App Restart
# Restart the reading app to apply font changes
# ============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/config/config.sh"

# Colors
GREEN='\033[0;32m'
NC='\033[0m'

# Load configuration
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
fi

REMARKABLE_IP="${1:-${REMARKABLE_IP:-10.11.99.1}}"

# Check if sshpass is available
run_ssh() {
    if [ -n "$REMARKABLE_PASSWORD" ] && command -v sshpass >/dev/null 2>&1; then
        sshpass -p "$REMARKABLE_PASSWORD" ssh -o StrictHostKeyChecking=accept-new "$@"
    else
        ssh -o StrictHostKeyChecking=accept-new "$@"
    fi
}

echo "Restarting reMarkable reading app..."
echo "Device: $REMARKABLE_IP"
echo ""

run_ssh root@"$REMARKABLE_IP" "systemctl restart xochitl"

echo -e "${GREEN}✓ Reading app restarted${NC}"
echo ""
echo "The screen will refresh in a few seconds."
echo "Your Chinese fonts should now be available."
