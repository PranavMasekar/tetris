import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../models/game_state.dart';
import '../models/tetromino.dart';
import 'highscore_provider.dart';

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

    // Checking board boundaries
    for (final block in blocks) {
      if (block.row < 0 ||
          block.row >= Constants.boardRows ||
          block.col < 0 ||
          block.col >= Constants.boardCols) {
        return false;
      }

      // Checking if the cell is already occupied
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
