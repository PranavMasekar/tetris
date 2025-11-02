import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/storage_service.dart';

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

