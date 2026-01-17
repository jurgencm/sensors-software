#!/bin/bash

# Tetris macOS App Build Script

set -e

APP_NAME="Tetris"
BUILD_DIR="build"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

echo "Building Tetris macOS App..."

# Clean and create directories
rm -rf "$BUILD_DIR"
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

# Compile Swift files
echo "Compiling Swift files..."
swiftc -o "$MACOS_DIR/$APP_NAME" \
    -framework Cocoa \
    -sdk $(xcrun --show-sdk-path --sdk macosx) \
    TetrisMac/TetrisGame.swift \
    TetrisMac/GameView.swift \
    TetrisMac/AppDelegate.swift

# Copy Info.plist
cp TetrisMac/Info.plist "$CONTENTS_DIR/"

# Create PkgInfo
echo "APPL????" > "$CONTENTS_DIR/PkgInfo"

echo "Build complete! App bundle created at: $APP_BUNDLE"
echo "To run the app, execute: open $APP_BUNDLE"
