#!/bin/bash
# ============================================================================
# reMarkable Chinese Font Uninstaller
# Remove manually installed Chinese fonts from your reMarkable
# ============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$SCRIPT_DIR/config/config.sh"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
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

echo "=============================================="
echo "   reMarkable Chinese Font Uninstaller"
echo "=============================================="
echo "Device: $REMARKABLE_IP"
echo ""

echo -e "${YELLOW}Warning: This will remove all manually installed Chinese fonts.${NC}"
read -p "Are you sure? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
    echo "Cancelled."
    exit 0
fi

echo ""
echo "Removing Chinese fonts..."

run_ssh root@"$REMARKABLE_IP" << 'EOF'
# Remove common Chinese font files
rm -f /usr/share/fonts/ttf/NotoSansCJKsc-*.{otf,ttf} 2>/dev/null
rm -f /usr/share/fonts/ttf/NotoSansSC-*.{otf,ttf} 2>/dev/null
rm -f /usr/share/fonts/ttf/SourceHanSans*.{otf,ttf} 2>/dev/null
rm -f /usr/share/fonts/ttf/wqy-*.{ttf,ttc} 2>/dev/null

echo "Refreshing font cache..."
fc-cache -fv >/dev/null 2>&1

echo ""
echo "Verifying removal..."
REMAINING=$(fc-list :lang=zh 2>/dev/null | wc -l)
if [ "$REMAINING" -eq 0 ]; then
    echo "✓ All Chinese fonts removed"
else
    echo "⚠ $REMAINING Chinese font(s) still present"
fi
EOF

echo ""
echo -e "${GREEN}Done.${NC}"
echo ""
echo "Restart the reading app to apply changes:"
echo "  ./restart.sh"
