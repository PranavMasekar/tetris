import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/game_provider.dart';
import 'game_board.dart';
import 'scoreboard_widget.dart';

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
