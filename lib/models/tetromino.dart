import 'package:flutter/material.dart';

import '../core/constants.dart';
import 'block.dart';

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
