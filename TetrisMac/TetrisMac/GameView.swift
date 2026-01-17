import Cocoa

class GameView: NSView {
    var game: TetrisGame
    var timer: Timer?
    var blockSize: CGFloat = 30.0

    override init(frame frameRect: NSRect) {
        game = TetrisGame()
        super.init(frame: frameRect)
        startGame()
    }

    required init?(coder: NSCoder) {
        game = TetrisGame()
        super.init(coder: coder)
        startGame()
    }

    func startGame() {
        timer?.invalidate()
        let interval = max(0.1, 1.0 - Double(game.level - 1) * 0.05)
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            self?.gameLoop()
        }
    }

    func gameLoop() {
        if !game.isGameOver {
            _ = game.moveDown()
            needsDisplay = true
        } else {
            timer?.invalidate()
        }
    }

    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)

        guard let context = NSGraphicsContext.current?.cgContext else { return }

        // Background
        context.setFillColor(NSColor.black.cgColor)
        context.fill(bounds)

        // Draw board
        for row in 0..<TetrisGame.boardHeight {
            for col in 0..<TetrisGame.boardWidth {
                let x = CGFloat(col) * blockSize
                let y = bounds.height - CGFloat(row + 1) * blockSize

                if let colorIndex = game.board[row][col] {
                    let color = game.getColorForType(colorIndex)
                    context.setFillColor(red: color.r, green: color.g, blue: color.b, alpha: 1.0)
                    context.fill(CGRect(x: x, y: y, width: blockSize, height: blockSize))
                    context.setStrokeColor(NSColor.black.cgColor)
                    context.setLineWidth(2)
                    context.stroke(CGRect(x: x, y: y, width: blockSize, height: blockSize))
                }

                // Grid
                context.setStrokeColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 1.0)
                context.setLineWidth(1)
                context.stroke(CGRect(x: x, y: y, width: blockSize, height: blockSize))
            }
        }

        // Draw current piece
        if let piece = game.currentPiece {
            let shape = piece.shape
            let color = piece.type.color

            for row in 0..<shape.count {
                for col in 0..<shape[row].count {
                    if shape[row][col] != 0 {
                        let boardX = piece.x + col
                        let boardY = piece.y + row

                        if boardY >= 0 && boardY < TetrisGame.boardHeight &&
                           boardX >= 0 && boardX < TetrisGame.boardWidth {
                            let x = CGFloat(boardX) * blockSize
                            let y = bounds.height - CGFloat(boardY + 1) * blockSize

                            context.setFillColor(red: color.r, green: color.g, blue: color.b, alpha: 1.0)
                            context.fill(CGRect(x: x, y: y, width: blockSize, height: blockSize))
                            context.setStrokeColor(NSColor.black.cgColor)
                            context.setLineWidth(2)
                            context.stroke(CGRect(x: x, y: y, width: blockSize, height: blockSize))
                        }
                    }
                }
            }
        }

        // Draw stats
        let statsX = CGFloat(TetrisGame.boardWidth) * blockSize + 20
        drawText("Score: \(game.score)", at: CGPoint(x: statsX, y: bounds.height - 40))
        drawText("Level: \(game.level)", at: CGPoint(x: statsX, y: bounds.height - 70))
        drawText("Lines: \(game.linesCleared)", at: CGPoint(x: statsX, y: bounds.height - 100))

        // Draw next piece
        drawText("Next:", at: CGPoint(x: statsX, y: bounds.height - 140))
        if let nextPiece = game.nextPiece {
            let shape = nextPiece.shape
            let color = nextPiece.type.color

            for row in 0..<shape.count {
                for col in 0..<shape[row].count {
                    if shape[row][col] != 0 {
                        let x = statsX + CGFloat(col) * 20
                        let y = bounds.height - 180 - CGFloat(row) * 20

                        context.setFillColor(red: color.r, green: color.g, blue: color.b, alpha: 1.0)
                        context.fill(CGRect(x: x, y: y, width: 20, height: 20))
                        context.setStrokeColor(NSColor.black.cgColor)
                        context.setLineWidth(1)
                        context.stroke(CGRect(x: x, y: y, width: 20, height: 20))
                    }
                }
            }
        }

        // Game over message
        if game.isGameOver {
            drawText("GAME OVER", at: CGPoint(x: 60, y: bounds.height / 2), fontSize: 24, color: .red)
            drawText("Press R to restart", at: CGPoint(x: 50, y: bounds.height / 2 - 40), fontSize: 14, color: .white)
        }

        // Controls help
        drawText("Controls:", at: CGPoint(x: statsX, y: 180), fontSize: 12)
        drawText("← → : Move", at: CGPoint(x: statsX, y: 160), fontSize: 10)
        drawText("↑ : Rotate", at: CGPoint(x: statsX, y: 140), fontSize: 10)
        drawText("↓ : Soft drop", at: CGPoint(x: statsX, y: 120), fontSize: 10)
        drawText("Space: Hard drop", at: CGPoint(x: statsX, y: 100), fontSize: 10)
        drawText("R: Restart", at: CGPoint(x: statsX, y: 80), fontSize: 10)
    }

    func drawText(_ text: String, at point: CGPoint, fontSize: CGFloat = 16, color: NSColor = .white) {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: fontSize, weight: .bold),
            .foregroundColor: color
        ]
        text.draw(at: point, withAttributes: attributes)
    }

    override var acceptsFirstResponder: Bool {
        return true
    }

    override func keyDown(with event: NSEvent) {
        guard !game.isGameOver else {
            if event.charactersIgnoringModifiers == "r" {
                game.reset()
                startGame()
                needsDisplay = true
            }
            return
        }

        switch event.keyCode {
        case 123: // Left arrow
            _ = game.moveLeft()
            needsDisplay = true
        case 124: // Right arrow
            _ = game.moveRight()
            needsDisplay = true
        case 125: // Down arrow
            _ = game.moveDown()
            needsDisplay = true
        case 126: // Up arrow
            _ = game.rotate()
            needsDisplay = true
        case 49: // Space
            game.drop()
            needsDisplay = true
        default:
            if event.charactersIgnoringModifiers == "r" {
                game.reset()
                startGame()
                needsDisplay = true
            }
        }
    }

    deinit {
        timer?.invalidate()
    }
}
