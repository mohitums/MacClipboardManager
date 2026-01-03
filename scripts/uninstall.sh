#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

APP_NAME="ClipboardManager"

echo -e "${YELLOW}Uninstalling $APP_NAME...${NC}"

# Kill running instance
echo -e "${YELLOW}Stopping $APP_NAME...${NC}"
pkill -f "$APP_NAME" 2>/dev/null || true

# Remove from Applications
if [ -d "/Applications/$APP_NAME.app" ]; then
    echo -e "${YELLOW}Removing from /Applications...${NC}"
    rm -rf "/Applications/$APP_NAME.app"
fi

# Remove app data
APP_SUPPORT_DIR="$HOME/Library/Application Support/ClipboardManager"
if [ -d "$APP_SUPPORT_DIR" ]; then
    echo -e "${YELLOW}Remove clipboard history data? (y/n)${NC}"
    read -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        rm -rf "$APP_SUPPORT_DIR"
        echo -e "${GREEN}Clipboard history removed.${NC}"
    else
        echo -e "${YELLOW}Clipboard history kept at: $APP_SUPPORT_DIR${NC}"
    fi
fi

echo -e "${GREEN}$APP_NAME has been uninstalled.${NC}"
