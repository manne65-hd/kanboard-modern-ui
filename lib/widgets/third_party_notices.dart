import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/project_documents.dart';
import 'project_link.dart';

/// Formats the bundled project notices, with the original text always available.
class ThirdPartyNotices extends StatefulWidget {
  /// Only the project's local notices file is intended for this reader.
  const ThirdPartyNotices({
    super.key,
    required this.source,
    required this.openLicense,
  });

  /// Unmodified contents of the bundled Markdown asset.
  final String source;

  /// Opens a local license with its display title and asset path.
  final void Function(String title, String asset) openLicense;

  @override
  State<ThirdPartyNotices> createState() => _ThirdPartyNoticesState();
}

class _ThirdPartyNoticesState extends State<ThirdPartyNotices> {
  bool _original = false;

  void _follow(String text, String? href, String title) {
    switch (href) {
      case 'licenses/libjpeg-turbo.txt':
        widget.openLicense('libjpeg-turbo', href!);
      case 'licenses/unicode-icu.txt':
        widget.openLicense(AppLocalizations.of(context).unicode, href!);
      case 'https://kanboard.org/':
        openProjectLink(context, ProjectDocument.website);
      case 'https://github.com/kanboard/kanboard':
        openProjectLink(context, ProjectDocument.upstream);
      case 'https://www.apache.org/licenses/LICENSE-2.0':
        openProjectLink(context, ProjectDocument.apacheLicense);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    // Keep the indented BSD conditions verbatim. Markdown can interpret
    // individual lines of the license as code blocks or list items.
    final terms = widget.source.indexOf('Copyright 2008 Google Inc.');
    return Scrollbar(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () => setState(() => _original = !_original),
                child: Text(
                  _original ? strings.noticeFormatted : strings.noticeSource,
                ),
              ),
            ),
            if (_original)
              Text(widget.source)
            else ...[
              MarkdownBody(
                data: terms < 0
                    ? widget.source
                    : widget.source.substring(0, terms),
                onTapLink: _follow,
                // Never fetch images or read local files referenced by Markdown.
                imageBuilder: (_, _, alt) => Text(alt ?? ''),
              ),
              if (terms >= 0) ...[
                const SizedBox(height: 16),
                Text(widget.source.substring(terms)),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
