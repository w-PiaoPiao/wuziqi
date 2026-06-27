import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_state.dart';
import '../providers/game_provider.dart';
import '../widgets/board_widget.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  bool _showedWinDialog = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('五子棋'),
        centerTitle: true,
      ),
      body: Consumer<GameProvider>(
        builder: (context, provider, _) {
          if (provider.isGameOver && !_showedWinDialog) {
            _showedWinDialog = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showWinDialog(context, provider);
            });
          }
          if (!provider.isGameOver) {
            _showedWinDialog = false;
          }

          return Column(
            children: [
              const SizedBox(height: 8),
              Text(
                provider.isGameOver
                    ? '${provider.winner == Player.black ? "黑方" : "白方"}获胜！'
                    : '当前：${provider.currentPlayer == Player.black ? "黑方" : "白方"}落子',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: provider.currentPlayer == Player.black
                      ? Colors.black
                      : Colors.grey[600],
                ),
              ),
              const Expanded(child: BoardWidget()),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: provider.moveHistory.isEmpty
                            ? null
                            : () => provider.undo(),
                        icon: const Icon(Icons.undo),
                        label: const Text('悔棋'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => provider.reset(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('重新开始'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showWinDialog(BuildContext context, GameProvider provider) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('游戏结束'),
        content: Text(
          '${provider.winner == Player.black ? "黑方" : "白方"}获胜！',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
            },
            child: const Text('关闭'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              provider.reset();
            },
            child: const Text('再来一局'),
          ),
        ],
      ),
    );
  }
}
