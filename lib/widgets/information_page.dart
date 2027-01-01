import 'package:material_ui/material_ui.dart';

import 'kanboard_acknowledgement.dart';

/// Shared layout for About and the license overview.
class InformationPage extends StatelessWidget {
  /// Places the upstream acknowledgement before the page-specific content.
  const InformationPage({
    super.key,
    required this.title,
    this.showIntroduction = false,
    required this.children,
  });

  /// Localized navigation title.
  final String title;

  /// Includes the project introduction on the About page.
  final bool showIntroduction;

  /// Details and actions below the acknowledgement.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  KanboardAcknowledgement(showIntroduction: showIntroduction),
                  const SizedBox(height: 24),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
