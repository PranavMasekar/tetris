## ✅ **implementation.md (No Rotation Version)**

### 🎯 Objective

Build a basic Tetris-style falling blocks game in Flutter with:

* Riverpod (state management)
* SharedPreferences (persistent high score)
* **No rotation**
* Simple falling blocks + horizontal movement
* Line clearing + scoring
* Minimal UI, no tests

Goal: correct, stable, readable implementation — fit for an interview assignment.

---

### 📂 Project Structure

```
lib/
 ├─ main.dart
 ├─ core/
 │    └─ constants.dart
 ├─ providers/
 │    ├─ game_provider.dart
 │    └─ highscore_provider.dart
 ├─ models/
 │    ├─ block.dart
 │    ├─ tetromino.dart   # still needed but simpler
 │    └─ game_state.dart
 ├─ services/
 │    └─ storage_service.dart
 └─ ui/
      ├─ game_board.dart
      ├─ game_screen.dart
      └─ scoreboard_widget.dart
```

---

### 🎮 Gameplay Rules

* Blocks fall from top
* Player can move **left / right / fast-drop**
* **No rotation**
* When a block lands:

  * It locks into the board
  * Completed lines are cleared
  * Score increments
* If stack reaches top → Game Over
* Restart button should reset game
* Display `Score` + `High Score`

---

### 🧱 Shapes (No Rotation)

Use only vertical falling shapes (simple bars, squares, etc.)

Example set:

| Name | Shape                        |                                   |
| ---- | ---------------------------- | --------------------------------- |
| I    | 4×1 bar                      |                                   |
| O    | 2×2 square                   |                                   |
| S    | simple 2-block diagonal      |                                   |
| Z    | mirrored                     |                                   |
| L    | vertical 3-block with 1 side | (fixed orientation — no rotation) |

Represent each shape as a list of `(row, col)` offsets.

---

### 🧠 Game State

`GameState` contains:

* board matrix (`List<List<Color?>>`)
* currentPiece blocks positions
* currentPiece position (row, col)
* score
* gameOver flag

---

### ⛓ Riverpod Logic

#### `game_provider.dart`

Use `StateNotifier<GameState>`:

* spawn random piece
* move down on timer
* detect collision
* lock piece when touching ground or block
* clear full rows
* increment score
* restart game

#### `highscore_provider.dart`

Manages loading and saving high score via SharedPreferences.

---

### 💾 SharedPreferences

`storage_service.dart`:

* `Future<int> getHighScore()`
* `Future<void> setHighScore(int value)`

Save score when game ends if greater than stored.

---

### 🎨 UI

#### `game_board.dart`

* Render grid squares from board
* Color = block color or empty

#### `scoreboard_widget.dart`

Top bar:

```
Score: 120 | High Score: 450
```

#### `game_screen.dart`

Layout:

```
Column
 ├ Scoreboard
 ├ Game Board (grid)
 ├ Controls Row
```

Controls:

* ⬅ Left
* ➡ Right
* ⬇ Drop Faster
* 🔁 Restart (instead of rotate)

---

### ⏱ Game Loop

Use `Ticker` or `Timer.periodic`:

* Every X ms → move block down
* Faster when holding down button

### 🎯 Final Requirements Recap

* Simple, playable falling blocks
* No rotation mechanic
* Clean code + comments
* Riverpod for state
* SharedPreferences for high score
* Clean UI, no fancy effects
* Stable bug-free execution

---

### 🛂 Interview-Friendly Notes

* Keeping it simple shows discipline
* Demonstrates core Flutter + Riverpod + state gameplay logic
* Achieves persistence requirement cleanly

---