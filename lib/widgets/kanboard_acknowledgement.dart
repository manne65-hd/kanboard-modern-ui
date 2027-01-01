import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/project_documents.dart';
import 'navigation_mark.dart';
import 'project_link.dart';

/// Credits the upstream project before any client or library details.
class KanboardAcknowledgement extends StatelessWidget {
  /// Defaults to the compact attribution for the license overview.
  const KanboardAcknowledgement({super.key, this.showIntroduction = false});

  /// Also explains the project scope and server requirement.
  final bool showIntroduction;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card.filled(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showIntroduction) ...[
              _heading(context, strings.notHeading, '❗'),
              Text(strings.notStandalone),
              const SizedBox(height: 20),
              _heading(context, strings.purposeHeading, '💡'),
              Text(strings.purpose),
              const SizedBox(height: 8),
              Text(strings.goal),
              const SizedBox(height: 8),
              Text(strings.serverRequirement),
              const SizedBox(height: 20),
            ],
            _heading(context, strings.thanks, '👍'),
            Text(showIntroduction ? strings.communityCredit : strings.credit),
            const SizedBox(height: 8),
            Text(showIntroduction ? strings.appreciation : strings.independent),
            const SizedBox(height: 8),
            Wrap(
              children: [
                TextButton(
                  onPressed: () =>
                      openProjectLink(context, ProjectDocument.website),
                  child: const NavigationMark.external().beside(
                    strings.website,
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      openProjectLink(context, ProjectDocument.upstream),
                  child: const NavigationMark.external().beside(
                    strings.upstream,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, String label, String symbol) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        header: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Text(
                symbol,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.titleLarge),
            ),
          ],
        ),
      ),
    );
  }
}
