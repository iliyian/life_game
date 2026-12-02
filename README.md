# Life Game

Conway's Game of Life，Flutter 实现的极简细胞自动机。

## 功能

- 点击切换单格死活，拖动连续绘制，支持橡皮
- 运行 / 暂停、单步、随机填充、清空，全部带撤销
- 60×60 / 90×90 / 120×120 三种网格
- 1–60 gen/s 速度调节，死边 / 环面边界切换
- 内置静物、闪烁器、滑翔机、轻量飞船、脉冲星、高斯帕滑翔机枪、R 五连块
- 亮色 / 暗色主题，手机竖屏与桌面宽屏自适应
- 纯 Canvas 批量绘制，演化时不重建控件树

## 运行

```bash
flutter pub get
flutter run -d chrome
```

## 测试与构建

```bash
flutter test
flutter analyze
flutter build web --release
```

## 结构

```
lib/
  app.dart                  MaterialApp + 主题模式
  core/theme/               颜色 token、亮暗主题
  domain/                   纯 Dart 网格、规则、预设图案
  engine/                   SimulationController（ValueNotifier）
  ui/                       页面、画布、控制条、工具条、面板
test/                       引擎、控制器、Widget 测试
```

## 操作

- 棋盘：点击切换，拖动绘制；画笔 / 橡皮在底部工具条切换
- 主控：运行 / 暂停、单步、撤销
- 工具：随机、预设、边界环绕、清空、设置
- 设置：速度滑杆、网格尺寸、边界模式

## 部署

- 正式站 `life-game.iliyian.com` 由 nginx 直接 serve，`root` 指向本仓库的 `build/web`：
  ```bash
  flutter build web --release --base-href /
  ```
- Canvas 预览是另一份构建，`base href` 必须指到 Canvas 子路径，不能和正式站共用：
  ```bash
  flutter build web --release \
    --base-href /__openclaw__/canvas/documents/life-game/
  ```
  然后把 `build/web/` 复制到 `/root/.openclaw/canvas/documents/life-game/`。
