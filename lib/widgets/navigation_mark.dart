import 'package:material_ui/material_ui.dart';

/// Decorative destination hint for a navigation row or button.
class NavigationMark extends StatelessWidget {
  /// Indicates a destination within the application.
  const NavigationMark.internal({super.key}) : _symbol = '›';

  /// Indicates a link handled outside the application.
  const NavigationMark.external({super.key}) : _symbol = '↗';

  final String _symbol;

  /// Keeps the mark beside a wrapping label even at large text sizes.
  Widget beside(String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(child: Text(label)),
      const SizedBox(width: 8),
      this,
    ],
  );

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Text(_symbol, style: const TextStyle(fontSize: 20)),
  );
}
