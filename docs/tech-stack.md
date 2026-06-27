# 技术选型文档

## 技术栈

| 层级 | 技术 | 版本 | 说明 |
|------|------|------|------|
| 框架 | Flutter | latest stable | 跨平台 UI 框架 |
| 语言 | Dart | 3.x | Flutter 官方语言 |
| 状态管理 | Provider | ^6.x | 官方推荐状态管理库 |
| 最低 SDK | Android 5.0 (API 21) | - | 覆盖 99% 设备 |

## 为什么选 Flutter
- 一套代码编译 Android 和鸿蒙（OpenHarmony）
- 2D 渲染能力强，适合棋盘游戏
- 开发效率高，热重载即时查看效果
- 社区活跃，遇到问题容易找到解决方案

## 为什么选 Provider
- Flutter 官方推荐
- 学习曲线平缓
- 本 app 状态简单，不需要 Bloc/Riverpod 等重型方案

## 开发环境要求
- Flutter SDK (latest stable)
- Android Studio 或 VS Code
- 一台 Android 真机或模拟器（用于测试）

## 鸿蒙移植预备
- 保持 Flutter 最新版本（每个新版本都加强对 OpenHarmony 的支持）
- 不依赖 Android 特有 API
- 文件/网络等操作使用纯 Dart 实现
