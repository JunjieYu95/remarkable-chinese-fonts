#!/bin/bash
# ============================================================================
# reMarkable Font Checker
# Check installed fonts on your reMarkable device
# ============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/config/config.sh"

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

echo "=============================================="
echo "   reMarkable Font Checker"
echo "=============================================="
echo "Device: $REMARKABLE_IP"
echo ""

run_ssh root@"$REMARKABLE_IP" << 'EOF'
echo "1. Installed Chinese fonts:"
echo "   -------------------------"
CHINESE_COUNT=$(fc-list :lang=zh 2>/dev/null | wc -l)
if [ "$CHINESE_COUNT" -gt 0 ]; then
    echo "   Found: $CHINESE_COUNT font(s)"
    fc-list :lang=zh | while read -r line; do
        echo "   - $line"
    done
else
    echo "   (none installed)"
fi

echo ""
echo "2. Font files in /usr/share/fonts/ttf/:"
echo "   -------------------------------------"
if ls /usr/share/fonts/ttf/*.{ttf,otf} 2>/dev/null | head -n 10; then
    :
else
    echo "   (no custom fonts)"
fi

echo ""
echo "3. Font cache status:"
echo "   -------------------"
fc-cache -V 2>&1 | head -n 1
EOF

echo ""
echo "=============================================="
