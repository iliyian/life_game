import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'ui/game_screen.dart';

class LifeGameApp extends StatefulWidget {
  const LifeGameApp({super.key});

  @override
  State<LifeGameApp> createState() => _LifeGameAppState();
}

class _LifeGameAppState extends State<LifeGameApp> {
  ThemeMode _mode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Life Game',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _mode,
      home: GameScreen(
        isDark: _mode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
