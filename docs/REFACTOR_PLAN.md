# life_game 重构方案（只设计，不写实现）

> 状态：2026-12-01 已按 P0–P4 落地，提交 `cc62736`；P5 的缩放/平移与 PNG 导出暂缓。

审查对象：`lib/main.dart`（238 行，单文件）· Flutter 3.16 时代工程（2024-01-23 初始提交）
设计参考：`ui-ux-pro-max` skill（design-system + domain ux/style/color/typography + stack flutter）

---

## 1. 现状诊断

### 1.1 真实 Bug（会崩 / 会错）

| # | 位置 | 问题 | 后果 |
|---|------|------|------|
| B1 | `checkRatio()` 在 `build()` 内调用 `setState` | 构建期改状态 | `setState() called during build` 断言，热重载/旋转时高概率触发 |
| B2 | `siz = (screenWidth * 0.8 / len).round()` | 窄屏时 round 可能得到 `0` | `siz * len = 0` → 画布尺寸 0；`x / siz` 除零 → NaN 坐标 |
| B3 | `draw()` 用 `(x / siz).round()` | 取整方式错误 | 落笔点偏移半格，最右/最下一列永远画不到，且越界判定失效 |
| B4 | `GestureDetector` 只有 `onPanUpdate` | 缺 `onPanStart` | 快速点按/起笔第一格丢失 |
| B5 | `evolve()` 每次新建整张 `List.generate` 再逐格拷回 | 每帧 14 400 次分配 + 28 800 次写 | 25fps 下 GC 抖动明显，中低端机掉帧 |

### 1.2 结构性债务

- **单文件混装**：模型、规则、计时器、手势、绘制、UI 全在 `LifeGameState`，无法单测、无法复用。
- **`setState` 驱动 25fps 全树重建**：每帧重建 `Column` + 6 个 `ElevatedButton` + `CustomPaint`。`ui-ux-pro-max` 的 flutter 规则把此项标为 Severity **High**（Avoid rebuilding entire tree / setState on parent）。
- **绘制无剔除**：14 400 个 `drawRect` 每帧全量跑，死细胞也画一遍；`shouldRepaint` 恒 `true`。
- **计算在主 isolate**：每帧 11.5 万次邻域加法（14 400 × 8）压 UI 线程，网格再大必然卡。
- **死代码**：`class Life` 从未使用；import 顺序混乱。
- **硬编码**：`len=120 / siz=5 / fps=25`，颜色 `Colors.black` / `Colors.white` 写死在 Painter 内，与 theme 无关联。
- **工程元数据未改**：`pubspec.yaml` description 仍是 "A new Flutter project."，README 一行，`web/manifest.json` 还是默认蓝 `#0175C2`。
- **依赖漂移**：`pubspec.lock` 已变动未提交，`environment` 仍钉 `>=3.1.5`。
- **字体成本**：`MiSans-Normal.ttf` 单文件 7.8 MB 进包，Web 首包明显偏重。

---

## 2. 目标架构

```
lib/
  main.dart                     # 仅 runApp + 初始化
  app.dart                      # MaterialApp、ThemeData、路由
  core/
    theme/app_theme.dart        # 亮/暗 ThemeData（唯一颜色出口）
    theme/tokens.dart           # 间距/圆角/动效时长/字号 token
  domain/
    life_grid.dart              # 纯 Dart 网格 + 邻域计数（零 Flutter 依赖）
    life_rules.dart             # B3/S23，可替换规则（HighLife B36/S23 等）
    patterns.dart               # glider / pulsar / gun / r-pentomino 预设
  engine/
    simulation.dart             # ChangeNotifier：tick、代数、人口、速度、边界模式
    simulation_worker.dart      # 大网格分帧/isolate 求解
  ui/
    game_screen.dart            # 页面骨架（Scaffold + SafeArea）
    widgets/
      grid_canvas.dart          # CustomPainter + RepaintBoundary，repaint 走 Listenable
      control_bar.dart          # 播放/单步/重置
      stats_bar.dart            # 代数 / 人口 / 实测 fps
      tool_bar.dart             # 画笔 / 橡皮 / 预设 / 网格 / 更多
      preset_sheet.dart         # 预设图案选择
test/
  life_grid_test.dart           # block / blinker / glider / 边界
```

分层原则：
1. `domain/` 零 Flutter import → 纯 Dart 单测，改规则不碰 UI。
2. `engine/` 只暴露 `ChangeNotifier` + `ValueNotifier<int>`，Painter 直接订阅，**不触发 widget 重建**。
3. `ui/widgets/grid_canvas.dart` 是唯一绘制入口，用 `CustomPainter(repaint: listenable)` 实现零重建刷新。

---

## 3. 视觉设计（skill 输出 + 取舍）

`--design-system` 首轮给的是 "Minimalism & Swiss Style" + Space Mono + 中性灰/洋红。方向对（技术艺术类，不是娱乐卡通），但洋红 accent 与细胞自动机的冷调气质冲突；结合 `dark-mode-oled` 与 `Terminal CLI Monospace` 两条结果，取混合方案：

**定位**：深色优先的「仪器感」技术画布——像显微镜下的菌落，不是糖果色游戏。

### 3.1 色彩 token

| 语义 | 亮色 | 暗色 | 说明 |
|------|------|------|------|
| `canvas` | `#FAFAFA` | `#0A0A0B` | 网格底 |
| `cell` | `#18181B` | `#E6F4EA` | 活细胞（暗色偏薄荷白，不刺眼） |
| `cellGlow` | — | `#22C55E @8%` | 仅暗色，1px 外发光，克制使用 |
| `gridLine` | `#E4E4E7` | `#1C1C1F` | 网格线，每 8 格一条粗线 |
| `surface` | `#FFFFFF` | `#121214` | 控制条底 |
| `foreground` | `#09090B` | `#FFFFFF` | 主文字（暗色 7:1+） |
| `muted` | `#475569` | `#94A3B8` | 次级信息 |
| `accent` | `#15803D` | `#22C55E` | 运行态指示 / 焦点环 |
| `danger` | `#DC2626` | `#F87171` | 清空确认 |

硬规则：Painter 内**禁止**字面量颜色，全部从 `Theme.of(context).extension<LifePalette>()` 取。

### 3.2 字体

- 中文：MiSans 保留，但**子集化**（常用 3500 字），7.8 MB → ~1.2 MB。
- 数字与英文标签：JetBrains Mono（代数、人口、fps 等宽，数字变化不引起布局抖动）。
- 字号只三档：12 / 14 / 16，标题 20，不做中间值。

### 3.3 动效

- 单步演化细胞淡入 120ms `easeOut`，**仅单步**启用；连续运行关掉，避免 25fps 叠加动画造成频闪眩晕。
- 按钮按压 90ms 缩放 0.97，不改布局盒。
- 跟随 `MediaQuery.disableAnimations` / 系统减弱动效 → 全部降为瞬时。

---

## 4. 交互重设计

### 4.1 现状痛点
两排各三个纯文字按钮（运行/暂停/单步/随机/作画/清空）：语义重复（运行与暂停该是一个按钮），「作画」是模式开关，用户必须先切模式才能画，反直觉。

### 4.2 目标布局（移动竖屏）

```
┌──────────────────────────────┐
│  代数 1,204   人口 342   25fps │  stats_bar，等宽数字
├──────────────────────────────┤
│                              │
│           网格画布            │  撑满可用宽，正方形居中
│      （双指缩放 / 拖动平移）    │
│                              │
├──────────────────────────────┤
│  [▶/⏸]   [⏭ 单步]   [↺ 重置]  │  主控，≥48dp
│  画笔  橡皮  预设  网格   ⋯    │  工具条，图标 + 选中态
└──────────────────────────────┘
```

- **播放/暂停合一**：单主按钮，图标随状态切换，运行中 accent 色。
- **直接作画**：默认即画笔模式，补 `onPanStart`；点按单格 = 切换死活（比"只能置活"合理）。
- **橡皮**：画笔的镜像模式，长按画布可快捷切换。
- **单步**：运行中先自动暂停再步进。
- **重置/清空**：danger 色 + 二次确认或长按。
- **撤销栈**：≥20 步，覆盖随机/清空/手绘——手绘工具的心理刚需。
- **速度**：fps 1–60 可调，滑杆收进 ⋯，不占主界面。
- **边界模式**：死边（现状）/ 环面 torus 切换，生命游戏类产品标配。

### 4.3 无障碍与触控（对应 skill checklist）
- 所有按钮 ≥48dp，显式 `Semantics(label:)` 给中文名（"暂停""单步演化"）。
- 画布不逐格无障碍，但提供 `Semantics` 摘要：当前代数与人口。
- 画布拖拽绘制不抢占系统手势（不做横向 swipe 主交互）。
- 亮/暗两模式独立验证对比度，不共用一套值。

---

## 5. 性能方案

1. **双缓冲**：两块 `Uint8List` 交替读写，不再每帧分配嵌套 `List`。
2. **绘制剔除**：只遍历活细胞集合（位图 + `drawRawPoints` 批量上色），背景与网格线缓存成 `Picture` 一次画完。14 400 → 通常 <2000 次绘制调用。
3. **零 widget 重建**：`CustomPainter(repaint: notifier)`，每帧只递增 notifier。
4. **计算旁路**：`len > 100` 时 `Isolate.run` 算下一代，UI 线程只收结果；小网格走主线程避免通信开销。
5. **自适应格宽**：`LayoutBuilder` 取最短边，`cellSize = floor(shortest / len).clamp(1, ...)`，不再有 round 归零的除零风险。
6. **字体子集化**：`fonttools subset` 处理 MiSans。
7. **Web 首包**：`--tree-shake-icons`，manifest 主题色改 `#0A0A0B`。

---

## 6. 分阶段路线（不含代码）

| 阶段 | 内容 | 验收 |
|------|------|------|
| P0 | 拆出 `domain/life_grid.dart` + 单测（block/blinker/glider/边界） | `flutter test` 全绿，规则与现状等价 |
| P1 | 修 B1–B5，`LayoutBuilder` 替 `checkRatio`，双缓冲 + 绘制剔除 | 120×120 @25fps 无断言、无掉帧 |
| P2 | `Simulation` 控制器 + 零重建画布 | 演化时按钮层不重绘（DevTools repaint 检查） |
| P3 | 新布局三区，播放暂停合一，直接作画，撤销栈 | 单手全流程可用，触控 ≥48dp |
| P4 | 主题 token 化（亮/暗），JetBrains Mono 数字，字体子集化 | 两模式对比度 ≥4.5:1，包体下降 |
| P5 | 预设图案 + 边界模式 + 速度滑杆 + 导出 PNG | 增强功能不侵入主流程 |

先做 P0–P2（逻辑与性能）；P3–P5 属产品增强，按需推进。

---

## 7. 明确不做的事

- 不引入 Riverpod/BLoC：单页面状态规模不够，`ChangeNotifier` + `ValueNotifier` 已足够（skill 的 "complex apps" 前提不成立）。
- 不用 emoji 当图标（skill 硬性规则）；图标统一 Material Symbols 或 Phosphor 的 Flutter 端口，单一线性风格。
- 不在 Painter 写十六进制字面量。
- 不给每个细胞加动画——25fps 下会变成频闪，反面教材。
