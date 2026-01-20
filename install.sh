#!/bin/bash
# ============================================================================
# reMarkable Chinese Font Installer
# https://github.com/JunjieYu95/remarkable-chinese-fonts
# ============================================================================
# One-click script to install Chinese fonts on reMarkable tablet
# Supports both USB (10.11.99.1) and Wi-Fi connections
# ============================================================================

set -e  # Exit on error

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FONT_DIR="/usr/share/fonts/ttf"
CONFIG_FILE="$SCRIPT_DIR/config/config.sh"
FONTS_DIR="$SCRIPT_DIR/fonts"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Load configuration
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
fi

# Configuration (can be overridden by command line args)
REMARKABLE_IP="${1:-${REMARKABLE_IP:-10.11.99.1}}"
REMARKABLE_PASSWORD="${REMARKABLE_PASSWORD:-}"

echo "=============================================="
echo "   reMarkable Chinese Font Installer"
echo "=============================================="
echo ""

# Check for config file
if [ ! -f "$CONFIG_FILE" ]; then
    echo -e "${YELLOW}Note: No config file found.${NC}"
    echo "  You will be prompted for password during installation."
    echo "  To save your settings, copy config/config.example to config/config.sh"
    echo ""
fi

# Find font file in fonts/ directory
FONT_FILE=$(find "$FONTS_DIR" -maxdepth 1 -name "*.ttf" -o -name "*.otf" 2>/dev/null | head -1)

if [ -z "$FONT_FILE" ]; then
    echo -e "${RED}Error: No font file found in: $FONTS_DIR${NC}"
    echo ""
    echo "Please download a Chinese font and place it in the fonts/ folder."
    echo ""
    echo "Recommended: Noto Sans SC (Google Fonts)"
    echo "  1. Download from: https://fonts.google.com/noto/specimen/Noto+Sans+SC"
    echo "  2. Extract and copy NotoSansSC-Regular.ttf to fonts/"
    echo ""
    exit 1
fi

FONT_NAME=$(basename "$FONT_FILE")
FILE_SIZE=$(ls -lh "$FONT_FILE" | awk '{print $5}')

echo -e "${GREEN}Found font: $FONT_NAME ($FILE_SIZE)${NC}"
echo "Target device: $REMARKABLE_IP"
echo ""

# Check if sshpass is available for password automation
SSHPASS_AVAILABLE=false
if command -v sshpass >/dev/null 2>&1; then
    SSHPASS_AVAILABLE=true
fi

# Helper functions
run_ssh() {
    if [ -n "$REMARKABLE_PASSWORD" ] && [ "$SSHPASS_AVAILABLE" = true ]; then
        sshpass -p "$REMARKABLE_PASSWORD" ssh -o StrictHostKeyChecking=accept-new "$@"
    else
        ssh -o StrictHostKeyChecking=accept-new "$@"
    fi
}

run_scp() {
    if [ -n "$REMARKABLE_PASSWORD" ] && [ "$SSHPASS_AVAILABLE" = true ]; then
        sshpass -p "$REMARKABLE_PASSWORD" scp -o StrictHostKeyChecking=accept-new "$@"
    else
        scp -o StrictHostKeyChecking=accept-new "$@"
    fi
}

# Step 1: Test connection
echo "Step 1: Testing connection..."
if ! ping -c 1 -W 2 "$REMARKABLE_IP" >/dev/null 2>&1; then
    echo -e "${RED}Error: Cannot reach device at $REMARKABLE_IP${NC}"
    echo ""
    echo "Please ensure:"
    echo "  - reMarkable is powered on"
    echo "  - Connected via USB or same Wi-Fi network"
    echo "  - Correct IP address (USB: 10.11.99.1, Wi-Fi: check device settings)"
    echo ""
    exit 1
fi

if [ "$SSHPASS_AVAILABLE" = true ] && [ -n "$REMARKABLE_PASSWORD" ]; then
    if ! run_ssh root@"$REMARKABLE_IP" "echo 'ok'" >/dev/null 2>&1; then
        echo -e "${RED}Error: SSH connection failed${NC}"
        echo "Please check:"
        echo "  - SSH is enabled on device (Settings > About > SSH)"
        echo "  - Password is correct in config/config.sh"
        exit 1
    fi
    echo -e "${GREEN}   ✓ Connection successful${NC}"
else
    echo -e "${YELLOW}   ⚠ sshpass not installed - you will be prompted for password${NC}"
    echo "   (Install sshpass for automatic authentication)"
fi
echo ""

# Step 2: Upload font
echo "Step 2: Uploading font file..."
run_scp "$FONT_FILE" root@"$REMARKABLE_IP":/tmp/"$FONT_NAME"
echo -e "${GREEN}   ✓ Upload complete${NC}"
echo ""

# Step 3: Install font on device
echo "Step 3: Installing font on device..."
run_ssh root@"$REMARKABLE_IP" << EOF
# Create font directory
mkdir -p $FONT_DIR

# Remove old Chinese fonts (if any)
rm -f $FONT_DIR/NotoSansCJKsc-*.{otf,ttf} 2>/dev/null || true
rm -f $FONT_DIR/NotoSansSC-*.{otf,ttf} 2>/dev/null || true

# Install new font
cp /tmp/$FONT_NAME $FONT_DIR/
chmod 644 $FONT_DIR/$FONT_NAME
chown root:root $FONT_DIR/$FONT_NAME

# Refresh font cache
fc-cache -fv >/dev/null 2>&1

# Verify installation
echo ""
echo "Step 4: Verifying installation..."
ls -lh $FONT_DIR/$FONT_NAME

echo ""
echo "Step 5: Checking Chinese font support..."
CHINESE_FONTS=\$(fc-list :lang=zh 2>/dev/null | wc -l)
if [ "\$CHINESE_FONTS" -gt 0 ]; then
    echo -e "\033[0;32m   ✓ Found \$CHINESE_FONTS Chinese font(s)\033[0m"
    fc-list :lang=zh | head -n 3
else
    echo -e "\033[1;33m   ⚠ Font installed but not detected yet\033[0m"
    echo "   A device restart may be required"
fi

# Clean up
rm -f /tmp/$FONT_NAME
EOF

echo ""
echo "=============================================="
echo -e "${GREEN}   Installation Complete!${NC}"
echo "=============================================="
echo ""
echo "Next steps:"
echo "  1. Restart the reading app:"
echo "     ./restart.sh"
echo ""
echo "  2. Or restart manually:"
echo "     ssh root@$REMARKABLE_IP 'systemctl restart xochitl'"
echo ""
echo "  3. Test your Chinese EPUB/PDF files on the device"
echo ""
