import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/project_documents.dart';

/// Opens an approved project destination and reports failures locally.
Future<void> openProjectLink(
  BuildContext context,
  ProjectDocument document,
) async {
  final opened = await document.open(Localizations.localeOf(context));
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).linkError)),
    );
  }
}
