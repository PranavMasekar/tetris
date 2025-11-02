# Tetris Game Implementation Explanation

This document provides a comprehensive explanation of the Tetris game implementation, with code references to help you understand how each component works.

## Table of Contents

1. [Project Overview](#project-overview)
2. [Architecture](#architecture)
3. [Core Constants](#core-constants)
4. [Models](#models)
5. [Services](#services)
6. [State Management (Riverpod Providers)](#state-management-riverpod-providers)
7. [Game Logic](#game-logic)
8. [UI Components](#ui-components)
9. [Game Flow](#game-flow)

---

## Project Overview

This is a Tetris-style falling blocks game built with Flutter, using:
- **Riverpod** for state management
- **SharedPreferences** for persistent high score storage
- **CustomPainter** for efficient game board rendering
- **Timer** for automatic block falling

The game features:
- 5 different tetromino shapes (I, O, S, Z, L)
- No rotation (shapes fall in fixed orientation)
- Automatic falling with timer-based game loop
- Left/right movement
- Line clearing when rows are full
- Score tracking (100 points per cleared line)
- Persistent high score storage

---

## Architecture

The project follows a clean architecture pattern with separation of concerns:

```
lib/
├── main.dart                 # App entry point
├── core/
│   └── constants.dart       # Game constants
├── models/                  # Data models
│   ├── block.dart
│   ├── tetromino.dart
│   └── game_state.dart
├── services/                # External service wrappers
│   └── storage_service.dart
├── providers/               # Riverpod state management
│   ├── game_provider.dart
│   └── highscore_provider.dart
└── ui/                      # UI components
    ├── game_screen.dart
    ├── game_board.dart
    └── scoreboard_widget.dart
```

---

## Core Constants

The `Constants` class centralizes all game configuration values:

```4:20:lib/core/constants.dart
class Constants {
  static const int boardRows = 20;
  static const int boardCols = 10;
  static const double blockSize = 30.0;
  static const int fallIntervalMs = 500;
  static const int fastDropIntervalMs = 50;
  
  static const Color backgroundColor = Color(0xFF1A1A1A);
  static const Color gridLineColor = Color(0xFF333333);
  static const Color emptyCellColor = Colors.transparent;
  
  static const Map<String, Color> tetrominoColors = {
    'I': Color(0xFF00F0F0),
    'O': Color(0xFFF0F000),
    'S': Color(0xFF00F000),
    'Z': Color(0xFFF00000),
    'L': Color(0xFFF0A000),
  };
}
```

**Key Constants:**
- `boardRows` (20) and `boardCols` (10): Define the game board dimensions
- `blockSize` (30.0): Pixel size for each block in the UI
- `fallIntervalMs` (500): Time between automatic downward movements (milliseconds)
- `fastDropIntervalMs` (50): Faster interval when fast drop is active
- `tetrominoColors`: Maps shape names to their display colors

---

## Models

### Block

The `Block` class represents a single block with position and color:

```3:9:lib/models/block.dart
class Block {
  final int row;
  final int col;
  final Color color;

  const Block({required this.row, required this.col, required this.color});
}
```

**Purpose:** Represents one cell in a tetromino piece. Each tetromino consists of 4 blocks.

### Tetromino

The `Tetromino` class defines the 5 different piece shapes:

```6:72:lib/models/tetromino.dart
enum TetrominoType { i, o, s, z, l }

class Tetromino {
  final TetrominoType type;

  const Tetromino(this.type);

  Color get color {
    switch (type) {
      case TetrominoType.i:
        return Constants.tetrominoColors['I']!;
      case TetrominoType.o:
        return Constants.tetrominoColors['O']!;
      case TetrominoType.s:
        return Constants.tetrominoColors['S']!;
      case TetrominoType.z:
        return Constants.tetrominoColors['Z']!;
      case TetrominoType.l:
        return Constants.tetrominoColors['L']!;
    }
  }

  List<Block> getBlocks(int startRow, int startCol) {
    switch (type) {
      case TetrominoType.i:
        return [
          Block(row: startRow, col: startCol, color: color),
          Block(row: startRow + 1, col: startCol, color: color),
          Block(row: startRow + 2, col: startCol, color: color),
          Block(row: startRow + 3, col: startCol, color: color),
        ];
      case TetrominoType.o:
        return [
          Block(row: startRow, col: startCol, color: color),
          Block(row: startRow, col: startCol + 1, color: color),
          Block(row: startRow + 1, col: startCol, color: color),
          Block(row: startRow + 1, col: startCol + 1, color: color),
        ];
      case TetrominoType.s:
        return [
          Block(row: startRow, col: startCol + 1, color: color),
          Block(row: startRow, col: startCol, color: color),
          Block(row: startRow + 1, col: startCol, color: color),
          Block(row: startRow + 1, col: startCol - 1, color: color),
        ];
      case TetrominoType.z:
        return [
          Block(row: startRow, col: startCol, color: color),
          Block(row: startRow, col: startCol + 1, color: color),
          Block(row: startRow + 1, col: startCol + 1, color: color),
          Block(row: startRow + 1, col: startCol + 2, color: color),
        ];
      case TetrominoType.l:
        return [
          Block(row: startRow, col: startCol, color: color),
          Block(row: startRow + 1, col: startCol, color: color),
          Block(row: startRow + 2, col: startCol, color: color),
          Block(row: startRow + 2, col: startCol + 1, color: color),
        ];
    }
  }

  static TetrominoType random() {
    final types = TetrominoType.values;
    return types[(DateTime.now().millisecondsSinceEpoch % types.length)];
  }
}
```

**Key Methods:**
- `color`: Returns the color for the tetromino type
- `getBlocks(int startRow, int startCol)`: Generates a list of 4 blocks representing the shape at a given position
- `random()`: Static method that returns a random tetromino type

**Shape Definitions:**
- **I**: Vertical 4-block bar
- **O**: 2×2 square
- **S**: Staircase shape (S-shaped)
- **Z**: Mirrored S shape
- **L**: Vertical 3-block with one block extending right

### GameState

The `GameState` class represents the entire game state immutably:

```4:42:lib/models/game_state.dart
class GameState {
  final List<List<Color?>> board;
  final Tetromino? currentPiece;
  final int currentPieceRow;
  final int currentPieceCol;
  final int score;
  final bool gameOver;
  final bool isPaused;

  const GameState({
    required this.board,
    this.currentPiece,
    this.currentPieceRow = 0,
    this.currentPieceCol = 0,
    this.score = 0,
    this.gameOver = false,
    this.isPaused = false,
  });

  GameState copyWith({
    List<List<Color?>>? board,
    Tetromino? currentPiece,
    int? currentPieceRow,
    int? currentPieceCol,
    int? score,
    bool? gameOver,
    bool? isPaused,
  }) {
    return GameState(
      board: board ?? this.board,
      currentPiece: currentPiece ?? this.currentPiece,
      currentPieceRow: currentPieceRow ?? this.currentPieceRow,
      currentPieceCol: currentPieceCol ?? this.currentPieceCol,
      score: score ?? this.score,
      gameOver: gameOver ?? this.gameOver,
      isPaused: isPaused ?? this.isPaused,
    );
  }
}
```

**Key Properties:**
- `board`: 2D array (20×10) where each cell is either `null` (empty) or a `Color` (occupied)
- `currentPiece`: The falling tetromino, or `null` if no piece is active
- `currentPieceRow/Col`: Position of the current piece's top-left block
- `score`: Current game score
- `gameOver`: Whether the game has ended
- `isPaused`: Whether the game is paused (currently unused)

**copyWith Method:** Allows creating a new immutable GameState with updated values, following Flutter's immutable state pattern.

---

## Services

### StorageService

The `StorageService` wraps SharedPreferences for persistent storage:

```3:15:lib/services/storage_service.dart
class StorageService {
  static const String _highScoreKey = 'high_score';

  Future<int> getHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_highScoreKey) ?? 0;
  }

  Future<void> setHighScore(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_highScoreKey, value);
  }
}
```

**Purpose:** Provides a clean interface for saving/loading high scores. The service:
- Uses the key `'high_score'` to store the value
- Returns `0` if no high score exists yet
- Handles all async SharedPreferences operations

---

## State Management (Riverpod Providers)

The app uses Riverpod for reactive state management. Two providers handle different aspects of state.

### HighScoreProvider

Manages the high score state and persistence:

```4:26:lib/providers/highscore_provider.dart
class HighScoreNotifier extends StateNotifier<int> {
  final StorageService _storageService;

  HighScoreNotifier(this._storageService) : super(0) {
    _loadHighScore();
  }

  Future<void> _loadHighScore() async {
    final highScore = await _storageService.getHighScore();
    state = highScore;
  }

  Future<void> updateHighScore(int score) async {
    if (score > state) {
      await _storageService.setHighScore(score);
      state = score;
    }
  }
}

final highScoreProvider = StateNotifierProvider<HighScoreNotifier, int>((ref) {
  return HighScoreNotifier(StorageService());
});
```

**How it works:**
1. On initialization, loads the high score from SharedPreferences
2. `updateHighScore()` only updates if the new score is higher
3. Provides an `int` representing the current high score
4. UI widgets can `watch` this provider to reactively update

### GameProvider

The core game logic is managed by `GameNotifier`:

```11:206:lib/providers/game_provider.dart
class GameNotifier extends StateNotifier<GameState> {
  final Ref ref;
  Timer? _fallTimer;
  bool _isFastDrop = false;

  GameNotifier(this.ref) : super(_initialState()) {
    _startGame();
  }

  static GameState _initialState() {
    final board = List.generate(
      Constants.boardRows,
      (_) => List<Color?>.filled(Constants.boardCols, null),
    );
    return GameState(board: board);
  }

  void _startGame() {
    _spawnPiece();
    _startFallTimer();
  }

  void _startFallTimer() {
    _fallTimer?.cancel();
    final interval = _isFastDrop
        ? Constants.fastDropIntervalMs
        : Constants.fallIntervalMs;
    _fallTimer = Timer.periodic(
      Duration(milliseconds: interval),
      (_) => moveDown(),
    );
  }

  void _spawnPiece() {
    final tetrominoType = Tetromino.random();
    final tetromino = Tetromino(tetrominoType);
    final startCol = Constants.boardCols ~/ 2 - 1;

    if (!_canPlacePiece(tetromino, 0, startCol)) {
      state = state.copyWith(gameOver: true);
      _fallTimer?.cancel();
      ref.read(highScoreProvider.notifier).updateHighScore(state.score);
      return;
    }

    state = state.copyWith(
      currentPiece: tetromino,
      currentPieceRow: 0,
      currentPieceCol: startCol,
    );
  }

  bool _canPlacePiece(Tetromino piece, int row, int col) {
    final blocks = piece.getBlocks(row, col);
    for (final block in blocks) {
      if (block.row < 0 ||
          block.row >= Constants.boardRows ||
          block.col < 0 ||
          block.col >= Constants.boardCols) {
        return false;
      }
      if (state.board[block.row][block.col] != null) {
        return false;
      }
    }
    return true;
  }

  void moveLeft() {
    if (state.gameOver || state.currentPiece == null) return;

    final newCol = state.currentPieceCol - 1;
    if (_canPlacePiece(state.currentPiece!, state.currentPieceRow, newCol)) {
      state = state.copyWith(currentPieceCol: newCol);
    }
  }

  void moveRight() {
    if (state.gameOver || state.currentPiece == null) return;

    final newCol = state.currentPieceCol + 1;
    if (_canPlacePiece(state.currentPiece!, state.currentPieceRow, newCol)) {
      state = state.copyWith(currentPieceCol: newCol);
    }
  }

  void moveDown() {
    if (state.gameOver || state.currentPiece == null) return;

    final newRow = state.currentPieceRow + 1;
    if (_canPlacePiece(state.currentPiece!, newRow, state.currentPieceCol)) {
      state = state.copyWith(currentPieceRow: newRow);
    } else {
      _lockPiece();
    }
  }

  void fastDrop() {
    if (state.gameOver || state.currentPiece == null) return;

    if (!_isFastDrop) {
      _isFastDrop = true;
      _startFallTimer();
    }
  }

  void releaseFastDrop() {
    if (_isFastDrop) {
      _isFastDrop = false;
      _startFallTimer();
    }
  }

  void _lockPiece() {
    if (state.currentPiece == null) return;

    final newBoard = state.board.map((row) => List<Color?>.from(row)).toList();
    final blocks = state.currentPiece!.getBlocks(
      state.currentPieceRow,
      state.currentPieceCol,
    );

    for (final block in blocks) {
      if (block.row >= 0 &&
          block.row < Constants.boardRows &&
          block.col >= 0 &&
          block.col < Constants.boardCols) {
        newBoard[block.row][block.col] = block.color;
      }
    }

    final clearedLines = _clearLines(newBoard);
    final newScore = state.score + clearedLines * 100;

    state = state.copyWith(
      board: newBoard,
      currentPiece: null,
      score: newScore,
    );

    if (newScore > ref.read(highScoreProvider)) {
      ref.read(highScoreProvider.notifier).updateHighScore(newScore);
    }

    _spawnPiece();
    if (!_isFastDrop) {
      _startFallTimer();
    }
  }

  int _clearLines(List<List<Color?>> board) {
    int clearedCount = 0;
    final rowsToRemove = <int>[];

    for (int row = Constants.boardRows - 1; row >= 0; row--) {
      bool isFull = true;
      for (int col = 0; col < Constants.boardCols; col++) {
        if (board[row][col] == null) {
          isFull = false;
          break;
        }
      }

      if (isFull) {
        rowsToRemove.add(row);
      }
    }

    rowsToRemove.sort();

    for (final row in rowsToRemove.reversed) {
      board.removeAt(row);
      board.insert(0, List<Color?>.filled(Constants.boardCols, null));
      clearedCount++;
    }

    return clearedCount;
  }

  void restart() {
    _fallTimer?.cancel();
    _isFastDrop = false;
    state = _initialState();
    _startGame();
  }

  @override
  void dispose() {
    _fallTimer?.cancel();
    super.dispose();
  }
}

final gameProvider = StateNotifierProvider<GameNotifier, GameState>((ref) {
  return GameNotifier(ref);
});
```

**Key Methods Explained:**

1. **`_startFallTimer()`**: Sets up a periodic timer that calls `moveDown()` every 500ms (or 50ms if fast drop is active)

2. **`_spawnPiece()`**: 
   - Generates a random tetromino
   - Places it at the top center of the board
   - Checks if it can be placed - if not, triggers game over

3. **`_canPlacePiece()`**: 
   - Validates if a tetromino can be placed at a given position
   - Checks boundaries (not outside board)
   - Checks collisions (not overlapping existing blocks)

4. **`moveLeft()` / `moveRight()`**: 
   - Decrements/increments column position
   - Only moves if the new position is valid

5. **`moveDown()`**: 
   - Increments row position
   - If the piece can't move down, calls `_lockPiece()`

6. **`_lockPiece()`**: 
   - Adds the current piece's blocks to the board
   - Clears full lines
   - Updates score (100 points per line)
   - Spawns a new piece

7. **`_clearLines()`**: 
   - Scans each row bottom-to-top
   - Identifies full rows (no null cells)
   - Removes full rows and shifts remaining blocks down
   - Returns the number of cleared lines

8. **`restart()`**: Resets the game to initial state

---

## Game Logic

### Collision Detection

Collision detection happens in `_canPlacePiece()`:

```63:77:lib/providers/game_provider.dart
  bool _canPlacePiece(Tetromino piece, int row, int col) {
    final blocks = piece.getBlocks(row, col);
    for (final block in blocks) {
      if (block.row < 0 ||
          block.row >= Constants.boardRows ||
          block.col < 0 ||
          block.col >= Constants.boardCols) {
        return false;
      }
      if (state.board[block.row][block.col] != null) {
        return false;
      }
    }
    return true;
  }
```

**Algorithm:**
1. Get all blocks that would be occupied by the piece at the target position
2. For each block, check:
   - If row/col is within board boundaries
   - If the board cell is already occupied (`null` means empty)
3. Return `true` only if all blocks are valid

### Line Clearing Algorithm

```161:188:lib/providers/game_provider.dart
  int _clearLines(List<List<Color?>> board) {
    int clearedCount = 0;
    final rowsToRemove = <int>[];

    for (int row = Constants.boardRows - 1; row >= 0; row--) {
      bool isFull = true;
      for (int col = 0; col < Constants.boardCols; col++) {
        if (board[row][col] == null) {
          isFull = false;
          break;
        }
      }

      if (isFull) {
        rowsToRemove.add(row);
      }
    }

    rowsToRemove.sort();

    for (final row in rowsToRemove.reversed) {
      board.removeAt(row);
      board.insert(0, List<Color?>.filled(Constants.boardCols, null));
      clearedCount++;
    }

    return clearedCount;
  }
```

**Algorithm:**
1. Scan from bottom to top (row 19 → 0)
2. For each row, check if all columns are non-null (full)
3. Collect all full row indices
4. Sort the indices (ascending)
5. Remove rows from bottom to top (reversed), inserting empty rows at the top
6. Return the count of cleared lines

**Why bottom-to-top removal?** When removing a row, indices shift. Removing from bottom to top (highest index first) prevents index shifting issues.

### Game Loop

The game uses a `Timer.periodic` for automatic falling:

```33:42:lib/providers/game_provider.dart
  void _startFallTimer() {
    _fallTimer?.cancel();
    final interval = _isFastDrop
        ? Constants.fastDropIntervalMs
        : Constants.fallIntervalMs;
    _fallTimer = Timer.periodic(
      Duration(milliseconds: interval),
      (_) => moveDown(),
    );
  }
```

**How it works:**
1. Timer fires every 500ms (normal) or 50ms (fast drop)
2. Each tick calls `moveDown()`
3. Timer is canceled when:
   - Game ends
   - Restart is called
   - Provider is disposed

---

## UI Components

### GameScreen

The main screen that orchestrates all UI components:

```8:82:lib/ui/game_screen.dart
class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    final gameNotifier = ref.read(gameProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const ScoreboardWidget(),
              const SizedBox(height: 20),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 10 / 20,
                    child: const GameBoard(),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _ControlButton(
                    icon: Icons.arrow_back,
                    onPressed: gameNotifier.moveLeft,
                    enabled: !gameState.gameOver,
                  ),
                  _ControlButton(
                    icon: Icons.arrow_downward,
                    onPressed: gameNotifier.moveDown,
                    enabled: !gameState.gameOver,
                  ),
                  _ControlButton(
                    icon: Icons.arrow_forward,
                    onPressed: gameNotifier.moveRight,
                    enabled: !gameState.gameOver,
                  ),
                  _ControlButton(
                    icon: Icons.refresh,
                    onPressed: gameNotifier.restart,
                    enabled: true,
                  ),
                ],
              ),
              if (gameState.gameOver)
                Container(
                  margin: const EdgeInsets.only(top: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red[900],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Game Over!',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
```

**Layout Structure:**
- `ScoreboardWidget`: Shows current score and high score
- `GameBoard`: The actual game grid (centered with aspect ratio)
- Control buttons: Left, Down, Right, Restart
- Game Over banner: Conditionally displayed when game ends

**Key Riverpod Usage:**
- `ref.watch(gameProvider)`: Reactively watches game state, rebuilds when state changes
- `ref.read(gameProvider.notifier)`: Gets the notifier to call methods (non-reactive)

### ControlButton

Simple stateless button for game controls:

```84:115:lib/ui/game_screen.dart
class _ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool enabled;

  const _ControlButton({
    required this.icon,
    required this.onPressed,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onPressed : null,
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          color: enabled ? Colors.grey[800] : Colors.grey[900],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey[600]!, width: 2),
        ),
        child: Icon(
          icon,
          color: enabled ? Colors.white : Colors.grey[600],
          size: 30,
        ),
      ),
    );
  }
}
```

**Features:**
- Simple tap gesture (no hold/press state)
- Visual feedback via color (grey[800] when enabled, grey[900] when disabled)
- Icon color changes based on enabled state

### GameBoard

The game board uses a `CustomPainter` for efficient rendering:

```6:101:lib/ui/game_board.dart
class GameBoard extends ConsumerWidget {
  const GameBoard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    
    return Container(
      decoration: BoxDecoration(
        color: Constants.backgroundColor,
        border: Border.all(color: Constants.gridLineColor, width: 2),
      ),
      child: CustomPaint(
        size: Size(
          Constants.boardCols * Constants.blockSize,
          Constants.boardRows * Constants.blockSize,
        ),
        painter: _GameBoardPainter(gameState),
      ),
    );
  }
}

class _GameBoardPainter extends CustomPainter {
  final dynamic gameState;

  _GameBoardPainter(this.gameState);

  @override
  void paint(Canvas canvas, Size size) {
    final cellWidth = size.width / Constants.boardCols;
    final cellHeight = size.height / Constants.boardRows;

    for (int row = 0; row < Constants.boardRows; row++) {
      for (int col = 0; col < Constants.boardCols; col++) {
        final x = col * cellWidth;
        final y = row * cellHeight;

        Color? cellColor = gameState.board[row][col];

        if (gameState.currentPiece != null &&
            _isPieceBlock(row, col)) {
          cellColor = gameState.currentPiece.color;
        }

        final paint = Paint()
          ..color = cellColor ?? Constants.emptyCellColor
          ..style = PaintingStyle.fill;

        if (cellColor != null) {
          canvas.drawRect(
            Rect.fromLTWH(x, y, cellWidth, cellHeight),
            paint,
          );

          final borderPaint = Paint()
            ..color = Constants.gridLineColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1;
          
          canvas.drawRect(
            Rect.fromLTWH(x, y, cellWidth, cellHeight),
            borderPaint,
          );
        } else {
          final gridPaint = Paint()
            ..color = Constants.gridLineColor.withValues(alpha: 0.3)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.5;
          
          canvas.drawRect(
            Rect.fromLTWH(x, y, cellWidth, cellHeight),
            gridPaint,
          );
        }
      }
    }
  }

  bool _isPieceBlock(int row, int col) {
    if (gameState.currentPiece == null) return false;
    
    final blocks = gameState.currentPiece.getBlocks(
      gameState.currentPieceRow,
      gameState.currentPieceCol,
    );
    
    return blocks.any((block) => block.row == row && block.col == col);
  }

  @override
  bool shouldRepaint(_GameBoardPainter oldDelegate) {
    return true;
  }
}
```

**Rendering Logic:**
1. Calculates cell dimensions based on board size
2. Iterates through each cell (row, col)
3. Determines cell color:
   - From board if occupied
   - From current piece if that cell is part of the falling piece
   - Empty (transparent) otherwise
4. Draws filled rectangles for occupied cells with borders
5. Draws grid lines (semi-transparent) for empty cells

**Why CustomPainter?**
- More efficient than widget-based rendering (avoids 200 widget instances)
- Better performance for frequent repaints
- Direct canvas drawing gives more control

### ScoreboardWidget

Displays current score and high score:

```6:43:lib/ui/scoreboard_widget.dart
class ScoreboardWidget extends ConsumerWidget {
  const ScoreboardWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final score = ref.watch(gameProvider.select((state) => state.score));
    final highScore = ref.watch(highScoreProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Text(
            'Score: $score',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'High Score: $highScore',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
```

**Riverpod Optimization:**
- `ref.watch(gameProvider.select((state) => state.score))`: Only rebuilds when score changes, not when other game state changes
- `ref.watch(highScoreProvider)`: Watches high score separately

---

## Game Flow

### 1. App Initialization

```5:27:lib/main.dart
void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tetris',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const GameScreen(),
    );
  }
}
```

**Flow:**
1. `main()` wraps app in `ProviderScope` (required for Riverpod)
2. `MyApp` creates `MaterialApp` with `GameScreen` as home

### 2. Game Start

When `GameNotifier` is created:
1. Initializes empty board (20×10 grid of nulls)
2. Calls `_startGame()`:
   - Spawns first piece (`_spawnPiece()`)
   - Starts falling timer (`_startFallTimer()`)

### 3. Gameplay Loop

```
Timer ticks (every 500ms)
    ↓
moveDown() called
    ↓
Check if piece can move down
    ↓
If YES: Move piece down
If NO:  Lock piece
    ↓
Lock piece:
    - Add blocks to board
    - Clear full lines
    - Update score
    - Spawn new piece
    ↓
Timer continues...
```

### 4. User Interactions

**Left/Right Movement:**
- User taps left/right button
- Calls `moveLeft()` or `moveRight()`
- Validates new position with `_canPlacePiece()`
- Updates state if valid

**Down Movement:**
- User taps down button
- Calls `moveDown()` immediately (faster than timer)

**Restart:**
- User taps restart button
- Cancels timer
- Resets state to initial
- Starts new game

### 5. Line Clearing Flow

```
Piece locks
    ↓
_lockPiece() called
    ↓
Add piece blocks to board
    ↓
_clearLines() scans board
    ↓
Find all full rows
    ↓
Remove full rows, shift down
    ↓
Calculate score (100 × lines cleared)
    ↓
Update high score if needed
    ↓
Spawn new piece
```

### 6. Game Over

```
Spawn new piece
    ↓
Check if piece can be placed at start
    ↓
If NO:
    - Set gameOver = true
    - Cancel timer
    - Update high score
    ↓
Display "Game Over!" banner
```

---

## Key Design Patterns

### 1. Immutable State
- `GameState` is immutable
- Changes create new instances via `copyWith()`
- Benefits: Predictable state, easier debugging, reactive updates

### 2. Provider Pattern (Riverpod)
- Separation of state from UI
- Reactive updates via `watch()`
- Dependency injection via `ref`

### 3. Separation of Concerns
- **Models**: Data structures
- **Services**: External dependencies (SharedPreferences)
- **Providers**: Business logic and state
- **UI**: Presentation only

### 4. CustomPainter for Performance
- Avoids widget tree overhead
- Direct canvas drawing
- Efficient for grid-based rendering

---

## Extension Points

The codebase is designed for easy extension:

1. **Add Rotation**: Modify `Tetromino.getBlocks()` to accept rotation parameter
2. **Add More Shapes**: Add new cases to `TetrominoType` enum
3. **Different Scoring**: Modify score calculation in `_lockPiece()`
4. **Pause Feature**: Use `isPaused` flag in `GameState`
5. **Sound Effects**: Add audio service, call from game events
6. **Animations**: Add animation controller for line clearing

---

This implementation provides a solid foundation for a Tetris game while maintaining clean, readable, and maintainable code.

