# 设计规范文档

## 架构设计

### MVVM 三层结构（使用 Provider）

```
┌─────────────────────────────────────────────────┐
│  UI Layer (Screens & Widgets)                   │
│  home_screen.dart → game_screen.dart            │
│  board_widget.dart → stone_widget.dart          │
└───────────────────────┬─────────────────────────┘
                        │ 监听 (Consumer/context.watch)
┌───────────────────────▼─────────────────────────┐
│  State Layer (Provider)                         │
│  game_provider.dart (ChangeNotifier)            │
│  管理: 棋盘状态 / 当前回合 / 历史记录           │
└───────────────────────┬─────────────────────────┘
                        │ 调用
┌───────────────────────▼─────────────────────────┐
│  Model Layer (Business Logic)                   │
│  game_state.dart (纯 Dart 类)                   │
│  棋盘数据 / 落子逻辑 / 胜负判定 / 悔棋           │
└─────────────────────────────────────────────────┘
```

### 数据流
1. 用户点击棋盘 → Widget 调用 Provider 方法
2. Provider 更新 GameState（落子、切换回合、检查胜负）
3. Provider notifyListeners() → UI 自动刷新

## 目录结构
```
lib/
├── main.dart                  # 入口，MaterialApp + 主题 + Provider 注入
├── models/
│   └── game_state.dart        # 纯数据模型 + 游戏逻辑
├── providers/
│   └── game_provider.dart     # ChangeNotifier，暴露状态和方法
├── screens/
│   ├── home_screen.dart       # 主页（棋盘大小选择 + 开始按钮）
│   └── game_screen.dart       # 游戏页（棋盘 + 状态栏 + 操作栏）
└── widgets/
    ├── board_widget.dart      # 棋盘绘制（CustomPainter）
    └── stone_widget.dart      # 棋子绘制
```

## UI 设计规范

### 棋盘
- 背景色：浅木色 (#DEB887) / 深色模式深褐色
- 网格线：深灰色
- 棋盘尺寸：占屏幕宽度 90%，保持正方形
- 星位（天元/小目）：在标准位置画小圆点
- 坐标标注：A-O 列和 1-15 行（可选）

### 棋子
- 黑子：#333333 带渐变阴影
- 白子：#F5F5F5 带渐变阴影
- 棋子直径略小于格子间距，留出间隙

### 颜色主题
- 浅色主题：暖色调，木纹质感
- 深色主题：跟随系统自动切换

### 交互反馈
- 最后落子的位置用红色小点标记
- 点击时有轻微的按钮缩放动画
- 胜负弹窗：居中对话框，显示赢家 + 重新开始按钮

## 游戏逻辑规则
- 棋盘：二维数组，0=空, 1=黑子, 2=白子
- 落子：点击空格落子，已有棋子位置不可落子
- 胜负判定：以当前落子为中心，检查横/竖/正斜/反斜四个方向
- 悔棋：维护 List<Move> 历史栈，pop 回退
