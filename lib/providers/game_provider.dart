import 'package:flutter/foundation.dart';
import '../models/game_state.dart';

class GameProvider extends ChangeNotifier {
  late GameState _gameState;

  GameProvider({int boardSize = 15}) {
    _gameState = GameState(boardSize: boardSize);
  }

  GameState get gameState => _gameState;
  int get boardSize => _gameState.boardSize;
  List<List<int>> get board => _gameState.board;
  Player get currentPlayer => _gameState.currentPlayer;
  Player? get winner => _gameState.winner;
  bool get isGameOver => _gameState.isGameOver;
  List<Move> get moveHistory => _gameState.moveHistory;

  bool placeStone(int row, int col) {
    final result = _gameState.placeStone(row, col);
    if (result) notifyListeners();
    return result;
  }

  bool undo() {
    final result = _gameState.undo();
    if (result) notifyListeners();
    return result;
  }

  void reset() {
    _gameState.reset();
    notifyListeners();
  }
}
