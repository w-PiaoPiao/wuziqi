enum Player { black, white }

class Move {
  final int row;
  final int col;
  final Player player;
  const Move(this.row, this.col, this.player);
}

class GameState {
  final int boardSize;
  late final List<List<int>> board;
  late Player currentPlayer;
  late List<Move> moveHistory;
  Player? winner;

  GameState({this.boardSize = 15}) {
    reset();
  }

  bool get isGameOver => winner != null;

  void reset() {
    board = List.generate(boardSize, (_) => List.filled(boardSize, 0));
    currentPlayer = Player.white;
    moveHistory = [];
    winner = null;
  }

  bool placeStone(int row, int col) {
    if (row < 0 || row >= boardSize || col < 0 || col >= boardSize) return false;
    if (board[row][col] != 0) return false;
    if (isGameOver) return false;

    final value = currentPlayer == Player.black ? 1 : 2;
    board[row][col] = value;
    moveHistory.add(Move(row, col, currentPlayer));

    if (_checkWin(row, col, value)) {
      winner = currentPlayer;
    }

    currentPlayer = currentPlayer == Player.black ? Player.white : Player.black;
    return true;
  }

  bool undo() {
    if (moveHistory.isEmpty) return false;
    if (isGameOver) return false;

    final last = moveHistory.removeLast();
    board[last.row][last.col] = 0;
    currentPlayer = last.player;
    return true;
  }

  bool _checkWin(int row, int col, int value) {
    const directions = [
      [0, 1],
      [1, 0],
      [1, 1],
      [1, -1],
    ];

    for (final d in directions) {
      int count = 1;
      for (int i = 1; i < 5; i++) {
        final r = row + d[0] * i;
        final c = col + d[1] * i;
        if (r < 0 || r >= boardSize || c < 0 || c >= boardSize) break;
        if (board[r][c] != value) break;
        count++;
      }
      for (int i = 1; i < 5; i++) {
        final r = row - d[0] * i;
        final c = col - d[1] * i;
        if (r < 0 || r >= boardSize || c < 0 || c >= boardSize) break;
        if (board[r][c] != value) break;
        count++;
      }
      if (count >= 5) return true;
    }
    return false;
  }
}
