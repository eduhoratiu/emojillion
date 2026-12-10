/// The root widget, with the app's light and dark themes.
library;

import 'package:material_ui/material_ui.dart';

/// The single accent color the whole theme is generated from.
const Color _accentColor = Colors.amber;

/// The root of the app: title, themes and home screen.
class const EmojillionApp({super.key}) extends StatelessWidget {
  /// Creates the root of the app.
  this;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Emojillion',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: _accentColor),
      ),
      darkTheme: ThemeData(
        colorScheme: .fromSeed(
          seedColor: _accentColor,
          brightness: .dark,
        ),
      ),
      themeMode: .system,
      home: const _PlaceholderHome(),
    );
  }
}

/// Temporary home screen until the Pick screen exists.
class const _PlaceholderHome() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Emojillion')),
    );
  }
}
