import 'package:material_ui/material_ui.dart';

/// The Material 3 application shell for Kanboard Modern-UI.
class KanboardApp extends StatelessWidget {
  /// Creates the application without platform initialization.
  const KanboardApp({super.key});

  static const _name = 'Kanboard Modern-UI';

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: _name,
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                _name,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
