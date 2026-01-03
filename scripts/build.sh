#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Get the directory where the script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
BUILD_DIR="$PROJECT_DIR/build"
APP_NAME="ClipboardManager"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"

echo -e "${YELLOW}Building $APP_NAME...${NC}"

# Navigate to project directory
cd "$PROJECT_DIR"

# Clean previous build
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Build release version
echo -e "${YELLOW}Compiling Swift package (Release)...${NC}"
swift build -c release

# Create app bundle structure
echo -e "${YELLOW}Creating app bundle...${NC}"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

# Copy executable
cp ".build/release/$APP_NAME" "$APP_BUNDLE/Contents/MacOS/"

# Copy Info.plist
cp "$PROJECT_DIR/Resources/Info.plist" "$APP_BUNDLE/Contents/"

# Create PkgInfo
echo -n "APPL????" > "$APP_BUNDLE/Contents/PkgInfo"

# Sign the app (ad-hoc signing for local use)
echo -e "${YELLOW}Signing app bundle...${NC}"
codesign --force --deep --sign - "$APP_BUNDLE" 2>/dev/null || true

echo -e "${GREEN}Build complete!${NC}"
echo -e "${GREEN}App bundle created at: $APP_BUNDLE${NC}"
echo ""
echo -e "${YELLOW}To install:${NC}"
echo "  cp -r \"$APP_BUNDLE\" /Applications/"
echo ""
echo -e "${YELLOW}To run:${NC}"
echo "  open \"$APP_BUNDLE\""
