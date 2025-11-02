import 'package:flutter/material.dart';
import 'tetromino.dart';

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

