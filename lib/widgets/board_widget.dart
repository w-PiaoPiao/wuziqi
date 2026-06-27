import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import 'stone_widget.dart';

class BoardWidget extends StatelessWidget {
  const BoardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameProvider>(
      builder: (context, provider, _) {
        final boardSize = provider.boardSize;
        final board = provider.board;
        final history = provider.moveHistory;
        final lastMove = history.isNotEmpty ? history.last : null;

        return AspectRatio(
          aspectRatio: 1,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: CustomPaint(
              painter: _BoardPainter(boardSize: boardSize),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final cellSize = constraints.maxWidth / boardSize;

                  return GestureDetector(
                    onTapUp: (details) {
                      final row = (details.localPosition.dy / cellSize).floor();
                      final col = (details.localPosition.dx / cellSize).floor();
                      if (row >= 0 &&
                          row < boardSize &&
                          col >= 0 &&
                          col < boardSize) {
                        provider.placeStone(row, col);
                      }
                    },
                    child: Stack(
                      children: [
                        for (int r = 0; r < boardSize; r++)
                          for (int c = 0; c < boardSize; c++)
                            if (board[r][c] != 0)
                              Positioned(
                                left: c * cellSize + cellSize / 2 -
                                    cellSize * 0.4,
                                top: r * cellSize + cellSize / 2 -
                                    cellSize * 0.4,
                                child: StoneWidget(
                                  value: board[r][c],
                                  radius: cellSize * 0.4,
                                  isLastMove:
                                      lastMove?.row == r && lastMove?.col == c,
                                ),
                              ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BoardPainter extends CustomPainter {
  final int boardSize;

  _BoardPainter({required this.boardSize});

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / boardSize;
    final paint = Paint()
      ..color = Colors.brown[300]!
      ..strokeWidth = 1;

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFFDEB887),
    );

    for (int i = 0; i < boardSize; i++) {
      canvas.drawLine(
        Offset(0, i * cellSize + cellSize / 2),
        Offset(size.width, i * cellSize + cellSize / 2),
        paint,
      );
      canvas.drawLine(
        Offset(i * cellSize + cellSize / 2, 0),
        Offset(i * cellSize + cellSize / 2, size.height),
        paint,
      );
    }

    if (boardSize >= 15) {
      _drawStar(canvas, cellSize, boardSize ~/ 2, boardSize ~/ 2);
      _drawStar(canvas, cellSize, 3, 3);
      _drawStar(canvas, cellSize, 3, boardSize - 4);
      _drawStar(canvas, cellSize, boardSize - 4, 3);
      _drawStar(canvas, cellSize, boardSize - 4, boardSize - 4);
    }
  }

  void _drawStar(Canvas canvas, double cellSize, int row, int col) {
    final center = Offset(
      col * cellSize + cellSize / 2,
      row * cellSize + cellSize / 2,
    );
    canvas.drawCircle(center, 4, Paint()..color = Colors.black);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
