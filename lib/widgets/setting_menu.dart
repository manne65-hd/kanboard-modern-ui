import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';

/// Drawer entry with a single-choice dialog for a global setting.
class SettingMenu<T> extends StatelessWidget {
  /// The choices must include the current value, including any system default.
  const SettingMenu({
    super.key,
    required this.title,
    required this.symbol,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  /// Localized setting name.
  final String title;

  /// Decorative menu symbol.
  final String symbol;

  /// Choices in display order with their decorative symbols and text.
  final Map<T, ({String symbol, String label})> options;

  /// Confirmed preference, independent of the current device state.
  final T selected;

  /// Disabled while storage is unavailable or a write is pending.
  final ValueChanged<T>? onSelect;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      enabled: onSelect != null,
      leading: ExcludeSemantics(child: Text(symbol)),
      title: Text(title),
      subtitle: Text(options[selected]!.label),
      onTap: onSelect == null
          ? null
          : () {
              Scaffold.of(context).closeDrawer();
              showDialog<void>(context: context, builder: _dialog);
            },
    );
  }

  Widget _dialog(BuildContext context) {
    return SimpleDialog(
      title: Text(title),
      children: [
        for (final entry in options.entries)
          ListTile(
            leading: ExcludeSemantics(child: Text(entry.value.symbol)),
            title: Text(entry.value.label),
            selected: selected == entry.key,
            trailing: selected == entry.key
                ? const ExcludeSemantics(child: Text('✓'))
                : null,
            onTap: () {
              Navigator.of(context).pop();
              if (entry.key != selected) onSelect!(entry.key);
            },
          ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).cancel),
          ),
        ),
      ],
    );
  }
}
