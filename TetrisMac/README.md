# Tetris for macOS

A classic Tetris game built with Swift and Cocoa for macOS.

## Features

- Classic Tetris gameplay
- All 7 tetromino pieces (I, O, T, S, Z, J, L)
- Score tracking and level progression
- Next piece preview
- Hard drop and soft drop
- Game over detection
- Restart functionality

## Requirements

- macOS 10.13 or later
- Xcode Command Line Tools (for Swift compiler)

## Building the App

### Option 1: Using the Build Script (Recommended)

1. Open Terminal and navigate to the TetrisMac directory:
   ```bash
   cd TetrisMac
   ```

2. Make the build script executable:
   ```bash
   chmod +x build.sh
   ```

3. Run the build script:
   ```bash
   ./build.sh
   ```

4. Launch the app:
   ```bash
   open build/Tetris.app
   ```

### Option 2: Manual Compilation

```bash
mkdir -p build/Tetris.app/Contents/MacOS
mkdir -p build/Tetris.app/Contents/Resources

swiftc -o build/Tetris.app/Contents/MacOS/Tetris \
    -framework Cocoa \
    TetrisMac/TetrisGame.swift \
    TetrisMac/GameView.swift \
    TetrisMac/AppDelegate.swift

cp TetrisMac/Info.plist build/Tetris.app/Contents/
echo "APPL????" > build/Tetris.app/Contents/PkgInfo

open build/Tetris.app
```

## How to Play

### Controls

- **Left Arrow (←)**: Move piece left
- **Right Arrow (→)**: Move piece right
- **Up Arrow (↑)**: Rotate piece clockwise
- **Down Arrow (↓)**: Soft drop (move piece down faster)
- **Space**: Hard drop (instantly drop piece to bottom)
- **R**: Restart game

### Objective

- Complete horizontal lines to clear them and score points
- Game speeds up as you progress through levels
- Game ends when pieces stack to the top of the board

### Scoring

- 1 line: 40 × level
- 2 lines: 100 × level
- 3 lines: 300 × level
- 4 lines (Tetris): 1200 × level

Level increases every 10 lines cleared.

## Project Structure

```
TetrisMac/
├── TetrisMac/
│   ├── TetrisGame.swift    # Game logic (board, pieces, collision detection)
│   ├── GameView.swift      # Rendering and input handling
│   ├── AppDelegate.swift   # Application entry point
│   └── Info.plist          # App metadata
├── build.sh                # Build script
└── README.md              # This file
```

## Technical Details

- **Language**: Swift 5
- **Framework**: Cocoa (AppKit)
- **Architecture**: MVC pattern
- **Graphics**: Core Graphics for rendering

## License

This is a educational project and learning resource.

## Acknowledgments

Tetris is a trademark of The Tetris Company.
