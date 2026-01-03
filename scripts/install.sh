#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
BUILD_DIR="$PROJECT_DIR/build"
APP_NAME="ClipboardManager"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"

# Check if app bundle exists
if [ ! -d "$APP_BUNDLE" ]; then
    echo -e "${YELLOW}App not built yet. Building now...${NC}"
    "$SCRIPT_DIR/build.sh"
fi

# Kill existing instance if running
echo -e "${YELLOW}Stopping any running instances...${NC}"
pkill -f "ClipboardManager" 2>/dev/null || true
sleep 1

# Copy to Applications
echo -e "${YELLOW}Installing to /Applications...${NC}"
rm -rf "/Applications/$APP_NAME.app"
cp -r "$APP_BUNDLE" "/Applications/"

echo -e "${GREEN}Installation complete!${NC}"
echo ""
echo -e "${YELLOW}Starting $APP_NAME...${NC}"
open "/Applications/$APP_NAME.app"

echo ""
echo -e "${GREEN}$APP_NAME is now running!${NC}"
echo -e "Look for the clipboard icon in your menu bar."
echo ""
echo -e "${YELLOW}Important:${NC} For the global hotkey (Cmd+Option+C) to work,"
echo -e "you need to grant Accessibility permissions:"
echo -e "  System Settings > Privacy & Security > Accessibility"
echo -e "  Add and enable '$APP_NAME'"
