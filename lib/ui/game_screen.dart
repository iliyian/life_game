import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/tokens.dart';
import '../engine/simulation_controller.dart';
import 'widgets/control_bar.dart';
import 'widgets/grid_canvas.dart';
import 'widgets/preset_sheet.dart';
import 'widgets/settings_sheet.dart';
import 'widgets/stats_bar.dart';
import 'widgets/tool_bar.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final SimulationController _controller;
  late final Ticker _ticker;

  Duration? _lastElapsed;
  double _accumulator = 0;
  bool _resumeAfterPause = false;

  @override
  void initState() {
    super.initState();
    _controller = SimulationController();
    _ticker = createTicker(_onTick);
    _controller.running.addListener(_syncTicker);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.running.removeListener(_syncTicker);
    _ticker.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final leaving = state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden;
    if (leaving) {
      _resumeAfterPause = _controller.running.value;
      _controller.pause();
    } else if (state == AppLifecycleState.resumed && _resumeAfterPause) {
      _resumeAfterPause = false;
      _controller.play();
    }
  }

  void _syncTicker() {
    if (_controller.running.value) {
      _lastElapsed = null;
      _accumulator = 0;
      if (!_ticker.isActive) _ticker.start();
    } else if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    final previous = _lastElapsed;
    _lastElapsed = elapsed;
    if (previous == null) return;

    final seconds =
        (elapsed - previous).inMicroseconds / Duration.microsecondsPerSecond;
    if (seconds <= 0) return;

    _accumulator += seconds;
    final interval = 1 / _controller.speed.value;
    var steps = 0;
    while (_accumulator >= interval && steps < 4) {
      _controller.advance();
      _accumulator -= interval;
      steps++;
    }
    if (steps == 4) _accumulator = 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 760 &&
                constraints.maxWidth > constraints.maxHeight;
            return wide ? _buildWide(context) : _buildPortrait(context);
          },
        ),
      ),
    );
  }

  Widget _buildPortrait(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.md,
        Space.sm,
        Space.md,
        Space.md,
      ),
      child: Column(
        children: [
          _statsBar(),
          const SizedBox(height: Space.sm),
          Expanded(child: GridCanvas(controller: _controller)),
          const SizedBox(height: Space.md),
          ControlBar(controller: _controller),
          const SizedBox(height: Space.sm),
          _toolBar(),
        ],
      ),
    );
  }

  Widget _buildWide(BuildContext context) {
    final palette = Theme.of(context).extension<LifePalette>()!;
    return Padding(
      padding: const EdgeInsets.all(Space.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: GridCanvas(controller: _controller)),
          const SizedBox(width: Space.lg),
          SizedBox(
            width: 360,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _statsBar(),
                const SizedBox(height: Space.lg),
                Text(
                  'LIFE GAME',
                  style: TextStyle(
                    color: palette.muted,
                    fontSize: 12,
                    letterSpacing: 4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: Space.sm),
                Text(
                  '点击切换细胞，拖动连续绘制。\n空格和边界属于实验的一部分。',
                  style: TextStyle(
                    color: palette.muted,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const Spacer(),
                ControlBar(controller: _controller),
                const SizedBox(height: Space.sm),
                _toolBar(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statsBar() {
    return StatsBar(
      controller: _controller,
      isDark: widget.isDark,
      onToggleTheme: widget.onToggleTheme,
    );
  }

  Widget _toolBar() {
    return ToolBar(
      controller: _controller,
      onRandom: _randomize,
      onClear: _clear,
      onPresets: () => showPresetSheet(context, _controller),
      onSettings: () => showSettingsSheet(context, _controller),
    );
  }

  void _randomize() {
    _controller.randomize();
    _showUndoSnack('已随机填充');
  }

  void _clear() {
    _controller.clear();
    _showUndoSnack('已清空');
  }

  void _showUndoSnack(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: '撤销',
            onPressed: _controller.undo,
          ),
        ),
      );
  }
}
