import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../providers/game_provider.dart';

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
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: Constants.boardCols,
          childAspectRatio: 1.0,
          mainAxisSpacing: 0,
          crossAxisSpacing: 0,
        ),
        itemCount: Constants.boardRows * Constants.boardCols,
        itemBuilder: (context, index) {
          final row = index ~/ Constants.boardCols;
          final col = index % Constants.boardCols;

          Color? cellColor = gameState.board[row][col];

          if (gameState.currentPiece != null) {
            final blocks = gameState.currentPiece!.getBlocks(
              gameState.currentPieceRow,
              gameState.currentPieceCol,
            );
            if (blocks.any((block) => block.row == row && block.col == col)) {
              cellColor = gameState.currentPiece!.color;
            }
          }

          return Container(
            decoration: BoxDecoration(
              color: cellColor ?? Constants.emptyCellColor,
              border: Border.all(
                color: cellColor != null
                    ? Constants.gridLineColor
                    : Constants.gridLineColor.withValues(alpha: 0.3),
                width: cellColor != null ? 1 : 0.5,
              ),
            ),
          );
        },
      ),
    );
  }
}
