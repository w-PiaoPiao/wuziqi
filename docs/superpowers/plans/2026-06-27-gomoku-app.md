# 五子棋 App 实施计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**目标：** 用 Flutter 创建一个双人同屏五子棋 Android App

**架构：** MVVM 三层（GameState 纯逻辑 → GameProvider 状态管理 → UI Widgets），Provider 做状态管理

**技术栈：** Flutter 3.44.2 / Dart 3.12.2 / provider ^6.x

## 全局约束

- 最低 Android SDK：API 21
- 棋盘大小：支持 11×11 / 13×13 / 15×15
- 双人同屏轮流落子，白棋先手（传统五子棋白先）
- 悔棋使用历史栈实现
- 胜负判定：横/竖/正斜/反斜四方向五子连珠
- 主题跟随系统（Material 3）
- 不引入 provider 以外的任何第三方依赖

---

### Task 1：创建 Flutter 项目

**Files:**
- Create: 整个 Flutter 项目骨架
- Modify: `pubspec.yaml`（添加 provider）

- [ ] **Step 1: 运行 `flutter create`**

```bash
cd /Users/yizhiwang/Desktop/opencode/wuziqi
flutter create --org com.wuziqi --project-name wuziqi .
```

- [ ] **Step 2: 添加 provider 依赖**

在 `pubspec.yaml` 的 `dependencies:` 下添加：

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.1.2
```

- [ ] **Step 3: 安装依赖并验证编译**

```bash
flutter pub get
flutter analyze
flutter build apk --debug
```

Expected: BUILD SUCCESSFUL

---

### Task 2: 实现游戏核心逻辑 — GameState

**Files:**
- Create: `lib/models/game_state.dart`

**Produced interfaces:**
- `enum Player { black, white }`
- `class Move { final int row; final int col; final Player player; }`
- `class GameState`
  - `GameState({int boardSize = 15})` — 构造函数
  - `int boardSize` — 棋盘大小
  - `List<List<int>> board` — 棋盘数据 (0=空, 1=黑, 2=白)
  - `Player currentPlayer` — 当前玩家
  - `List<Move> moveHistory` — 历史记录（用于悔棋）
  - `Player? winner` — 赢家
  - `bool get isGameOver` — 游戏是否结束
  - `bool placeStone(int row, int col)` — 落子，返回是否成功
  - `bool undo()` — 悔棋，返回是否成功
  - `void reset()` — 重新开始

- [ ] **Step 1: 创建 `lib/models/game_state.dart`**

```dart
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
    currentPlayer = Player.white; // 白先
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
    if (isGameOver) return false; // 游戏结束后不能悔棋

    final last = moveHistory.removeLast();
    board[last.row][last.col] = 0;
    currentPlayer = last.player;
    return true;
  }

  bool _checkWin(int row, int col, int value) {
    // 检查四个方向
    const directions = [
      [0, 1],  // 水平
      [1, 0],  // 垂直
      [1, 1],  // 正斜
      [1, -1], // 反斜
    ];

    for (final d in directions) {
      int count = 1;
      // 正方向
      for (int i = 1; i < 5; i++) {
        final r = row + d[0] * i;
        final c = col + d[1] * i;
        if (r < 0 || r >= boardSize || c < 0 || c >= boardSize) break;
        if (board[r][c] != value) break;
        count++;
      }
      // 反方向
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
```

- [ ] **Step 3: 运行 `flutter analyze` 验证无错误**

---

### Task 3: 实现状态管理层 — GameProvider

**Files:**
- Create: `lib/providers/game_provider.dart`

**Consumes:** GameState (from Task 2)
**Produces:** GameProvider (ChangeNotifier)

- [ ] **Step 1: 创建 `lib/providers/game_provider.dart`**

```dart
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
```

- [ ] **Step 2: 运行 `flutter analyze` 验证无错误**

---

### Task 4: 实现棋盘和棋子 UI

**Files:**
- Create: `lib/widgets/board_widget.dart`
- Create: `lib/widgets/stone_widget.dart`

**Consumes:** GameProvider (board, currentPlayer, etc.)

- [ ] **Step 1: 创建 `lib/widgets/stone_widget.dart`**

```dart
import 'package:flutter/material.dart';

class StoneWidget extends StatelessWidget {
  final int value;
  final double radius;
  final bool isLastMove;

  const StoneWidget({
    super.key,
    required this.value,
    required this.radius,
    this.isLastMove = false,
  });

  @override
  Widget build(BuildContext context) {
    if (value == 0) return const SizedBox.shrink();

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.3, -0.3),
          colors: value == 1
              ? [Colors.grey[400]!, Colors.black]
              : [Colors.white, Colors.grey[300]!],
          radius: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 3,
            offset: const Offset(1, 1),
          ),
        ],
      ),
      child: isLastMove
          ? Center(
              child: Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red,
                ),
              ),
            )
          : null,
    );
  }
}
```

- [ ] **Step 2: 创建 `lib/widgets/board_widget.dart`**

```dart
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
                      if (row >= 0 && row < boardSize && col >= 0 && col < boardSize) {
                        provider.placeStone(row, col);
                      }
                    },
                    child: Stack(
                      children: [
                        // 先画空棋盘背景，再在上面绘制棋子
                        ...List.generate(boardSize, (r) {
                          return ...List.generate(boardSize, (c) {
                            if (board[r][c] == 0) return const SizedBox.shrink();
                            return Positioned(
                              left: c * cellSize + cellSize / 2 - cellSize * 0.4,
                              top: r * cellSize + cellSize / 2 - cellSize * 0.4,
                              child: StoneWidget(
                                value: board[r][c],
                                radius: cellSize * 0.4,
                                isLastMove: lastMove?.row == r && lastMove?.col == c,
                              ),
                            );
                          });
                        }),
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

    // 背景色
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = const Color(0xFFDEB887),
    );

    // 画网格线
    for (int i = 0; i < boardSize; i++) {
      // 横线
      canvas.drawLine(
        Offset(0, i * cellSize + cellSize / 2),
        Offset(size.width, i * cellSize + cellSize / 2),
        paint,
      );
      // 竖线
      canvas.drawLine(
        Offset(i * cellSize + cellSize / 2, 0),
        Offset(i * cellSize + cellSize / 2, size.height),
        paint,
      );
    }

    // 画星位（天元 + 四角星）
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
```

- [ ] **Step 3: 运行 `flutter analyze` 验证无错误**

---

### Task 5: 实现游戏页面 GameScreen

**Files:**
- Create: `lib/screens/game_screen.dart`

**Consumes:** GameProvider, BoardWidget, StoneWidget

- [ ] **Step 1: 创建 `lib/screens/game_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../widgets/board_widget.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('五子棋'),
        centerTitle: true,
      ),
      body: Consumer<GameProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              const SizedBox(height: 8),
              // 状态栏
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
              // 棋盘
              const Expanded(child: BoardWidget()),
              // 操作栏
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: provider.moveHistory.isEmpty ? null : () => provider.undo(),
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
}
```

- [ ] **Step 2: 运行 `flutter analyze` 验证无错误**

---

### Task 6: 实现主页 HomeScreen

**Files:**
- Create: `lib/screens/home_screen.dart`

**Produces:** 棋盘大小选择界面 + 开始按钮

- [ ] **Step 1: 创建 `lib/screens/home_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'game_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('五子棋'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.grid_on, size: 80, color: Colors.brown),
              const SizedBox(height: 16),
              const Text(
                '双人五子棋',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '黑白轮流，五子连珠',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 48),
              const _BoardSizeSelector(),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChangeNotifierProvider(
                        create: (_) => GameProvider(boardSize: _selectedSize),
                        child: const GameScreen(),
                      ),
                    ),
                  ),
                  child: const Text('开始游戏', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

嗯，这里有个问题。`_selectedSize` 和 `_BoardSizeSelector` 需要在 HomeScreen 中管理状态。让我重新设计——HomeScreen 应该是一个 StatefulWidget。

- [ ] **Step 1: 创建 `lib/screens/home_screen.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _boardSize = 15;

  static const _sizes = [11, 13, 15];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('五子棋'),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.grid_on, size: 80, color: Colors.brown),
              const SizedBox(height: 16),
              const Text(
                '双人五子棋',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                '黑白轮流，五子连珠',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              const SizedBox(height: 48),
              Text(
                '棋盘大小',
                style: TextStyle(fontSize: 16, color: Colors.grey[700]),
              ),
              const SizedBox(height: 12),
              SegmentedButton<int>(
                segments: _sizes.map((s) =>
                  ButtonSegment(value: s, label: Text('$s×$s'))
                ).toList(),
                selected: {_boardSize},
                onSelectionChanged: (v) => setState(() => _boardSize = v.first),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) => GameProvider(boardSize: _boardSize),
                          child: const GameScreen(),
                        ),
                      ),
                    );
                  },
                  child: const Text('开始游戏', style: TextStyle(fontSize: 18)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

---

### Task 7: 编写 main.dart 并集成收尾

**Files:**
- Modify: `lib/main.dart`

- [ ] **Step 1: 修改 `lib/main.dart`**

```dart
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const WuziqiApp());
}

class WuziqiApp extends StatelessWidget {
  const WuziqiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '五子棋',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.brown,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.brown,
        brightness: Brightness.dark,
      ),
      home: const HomeScreen(),
    );
  }
}
```

- [ ] **Step 2: 运行 flutter analyze 确保零警告**

- [ ] **Step 3: 运行 flutter build apk --debug 验证编译通过**

---

### Task 8: 添加胜负弹窗

**Files:**
- Modify: `lib/screens/game_screen.dart`

- [ ] **Step 1: 在 GameScreen 中添加胜利弹窗**

在 GameScreen 的 Consumer builder 中添加 `WidgetsBindingObserver` 或直接在 build 中用 `showDialog`。

实际上，更好的方式是监听 provider.isGameOver 的变化并在 screen 中弹出 dialog。

修改 game_screen.dart，在 build 方法中加入：

```dart
// 在 Consumer<GameProvider> 的 builder 中，当 provider.isGameOver 变化时弹窗
// 使用 initState + didChangeDependencies 或在 build 中通过回调
```

更简单的方法：在 GameScreen 中创建 stateful widget，在 build 中用 `WidgetsBinding.instance.addPostFrameCallback` 来显示 dialog：

```dart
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
      ...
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
          ...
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
```

---

### Task 9: 删除默认生成的测试文件

- [ ] **Step 1: 删除 Flutter 默认的测试文件**

```bash
rm -f test/widget_test.dart
```

- [ ] **Step 2: 最终验证**

```bash
flutter analyze
flutter build apk --debug
```

Expected: 零警告，编译成功

---

### Task 10: 更新开发日志和步骤文档

- [ ] **Step 1: 更新 `logs/2026-06-27.md`**

记录今日完成的所有任务。

- [ ] **Step 2: 更新 `docs/steps.md`**

标记已完成的步骤，说明当前所处阶段。
