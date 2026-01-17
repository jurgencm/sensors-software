import Foundation

enum TetrominoType: CaseIterable {
    case I, O, T, S, Z, J, L

    var color: (r: Double, g: Double, b: Double) {
        switch self {
        case .I: return (0.0, 1.0, 1.0)  // Cyan
        case .O: return (1.0, 1.0, 0.0)  // Yellow
        case .T: return (0.5, 0.0, 0.5)  // Purple
        case .S: return (0.0, 1.0, 0.0)  // Green
        case .Z: return (1.0, 0.0, 0.0)  // Red
        case .J: return (0.0, 0.0, 1.0)  // Blue
        case .L: return (1.0, 0.5, 0.0)  // Orange
        }
    }

    var shapes: [[[Int]]] {
        switch self {
        case .I:
            return [
                [[0,0,0,0], [1,1,1,1], [0,0,0,0], [0,0,0,0]],
                [[0,0,1,0], [0,0,1,0], [0,0,1,0], [0,0,1,0]]
            ]
        case .O:
            return [
                [[1,1], [1,1]]
            ]
        case .T:
            return [
                [[0,1,0], [1,1,1], [0,0,0]],
                [[0,1,0], [0,1,1], [0,1,0]],
                [[0,0,0], [1,1,1], [0,1,0]],
                [[0,1,0], [1,1,0], [0,1,0]]
            ]
        case .S:
            return [
                [[0,1,1], [1,1,0], [0,0,0]],
                [[0,1,0], [0,1,1], [0,0,1]]
            ]
        case .Z:
            return [
                [[1,1,0], [0,1,1], [0,0,0]],
                [[0,0,1], [0,1,1], [0,1,0]]
            ]
        case .J:
            return [
                [[1,0,0], [1,1,1], [0,0,0]],
                [[0,1,1], [0,1,0], [0,1,0]],
                [[0,0,0], [1,1,1], [0,0,1]],
                [[0,1,0], [0,1,0], [1,1,0]]
            ]
        case .L:
            return [
                [[0,0,1], [1,1,1], [0,0,0]],
                [[0,1,0], [0,1,0], [0,1,1]],
                [[0,0,0], [1,1,1], [1,0,0]],
                [[1,1,0], [0,1,0], [0,1,0]]
            ]
        }
    }
}

class Tetromino {
    let type: TetrominoType
    var rotation: Int = 0
    var x: Int
    var y: Int

    init(type: TetrominoType, x: Int, y: Int) {
        self.type = type
        self.x = x
        self.y = y
    }

    var shape: [[Int]] {
        return type.shapes[rotation % type.shapes.count]
    }

    func rotate() {
        rotation = (rotation + 1) % type.shapes.count
    }

    func rotateBack() {
        rotation = (rotation - 1 + type.shapes.count) % type.shapes.count
    }
}

class TetrisGame {
    static let boardWidth = 10
    static let boardHeight = 20

    var board: [[Int?]]  // nil = empty, Int = color index
    var currentPiece: Tetromino?
    var nextPiece: Tetromino?
    var score: Int = 0
    var level: Int = 1
    var linesCleared: Int = 0
    var isGameOver: Bool = false

    init() {
        board = Array(repeating: Array(repeating: nil, count: TetrisGame.boardWidth),
                     count: TetrisGame.boardHeight)
        spawnNewPiece()
        generateNextPiece()
    }

    func reset() {
        board = Array(repeating: Array(repeating: nil, count: TetrisGame.boardWidth),
                     count: TetrisGame.boardHeight)
        score = 0
        level = 1
        linesCleared = 0
        isGameOver = false
        spawnNewPiece()
        generateNextPiece()
    }

    private func generateNextPiece() {
        let type = TetrominoType.allCases.randomElement()!
        nextPiece = Tetromino(type: type, x: TetrisGame.boardWidth / 2 - 1, y: 0)
    }

    func spawnNewPiece() {
        if let next = nextPiece {
            currentPiece = next
            currentPiece?.x = TetrisGame.boardWidth / 2 - 1
            currentPiece?.y = 0
            generateNextPiece()

            if !isValidPosition() {
                isGameOver = true
            }
        }
    }

    func moveLeft() -> Bool {
        guard let piece = currentPiece else { return false }
        piece.x -= 1
        if !isValidPosition() {
            piece.x += 1
            return false
        }
        return true
    }

    func moveRight() -> Bool {
        guard let piece = currentPiece else { return false }
        piece.x += 1
        if !isValidPosition() {
            piece.x -= 1
            return false
        }
        return true
    }

    func moveDown() -> Bool {
        guard let piece = currentPiece else { return false }
        piece.y += 1
        if !isValidPosition() {
            piece.y -= 1
            lockPiece()
            return false
        }
        return true
    }

    func drop() {
        while moveDown() {}
    }

    func rotate() -> Bool {
        guard let piece = currentPiece else { return false }
        piece.rotate()
        if !isValidPosition() {
            piece.rotateBack()
            return false
        }
        return true
    }

    private func isValidPosition() -> Bool {
        guard let piece = currentPiece else { return false }
        let shape = piece.shape

        for row in 0..<shape.count {
            for col in 0..<shape[row].count {
                if shape[row][col] != 0 {
                    let boardX = piece.x + col
                    let boardY = piece.y + row

                    if boardX < 0 || boardX >= TetrisGame.boardWidth ||
                       boardY >= TetrisGame.boardHeight {
                        return false
                    }

                    if boardY >= 0 && board[boardY][boardX] != nil {
                        return false
                    }
                }
            }
        }
        return true
    }

    private func lockPiece() {
        guard let piece = currentPiece else { return }
        let shape = piece.shape
        let typeIndex = TetrominoType.allCases.firstIndex(of: piece.type)!

        for row in 0..<shape.count {
            for col in 0..<shape[row].count {
                if shape[row][col] != 0 {
                    let boardX = piece.x + col
                    let boardY = piece.y + row
                    if boardY >= 0 && boardY < TetrisGame.boardHeight &&
                       boardX >= 0 && boardX < TetrisGame.boardWidth {
                        board[boardY][boardX] = typeIndex
                    }
                }
            }
        }

        clearLines()
        spawnNewPiece()
    }

    private func clearLines() {
        var clearedCount = 0
        var row = TetrisGame.boardHeight - 1

        while row >= 0 {
            if board[row].allSatisfy({ $0 != nil }) {
                board.remove(at: row)
                board.insert(Array(repeating: nil, count: TetrisGame.boardWidth), at: 0)
                clearedCount += 1
            } else {
                row -= 1
            }
        }

        if clearedCount > 0 {
            linesCleared += clearedCount
            score += [0, 40, 100, 300, 1200][min(clearedCount, 4)] * level
            level = 1 + linesCleared / 10
        }
    }

    func getColorForType(_ typeIndex: Int) -> (r: Double, g: Double, b: Double) {
        return TetrominoType.allCases[typeIndex].color
    }
}
