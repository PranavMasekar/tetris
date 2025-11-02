import 'package:flutter/material.dart';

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
