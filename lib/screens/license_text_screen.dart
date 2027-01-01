import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../widgets/third_party_notices.dart';

/// Opens an offline license without translating or rewriting its terms.
class LicenseTextScreen extends StatefulWidget {
  /// Loads a bundled document on demand.
  const LicenseTextScreen({
    super.key,
    required this.title,
    required this.asset,
  });

  /// Localized title for this document.
  final String title;

  /// Repository-relative asset path.
  final String asset;

  /// Pushes an offline document onto the current navigation stack.
  static void open(BuildContext context, String title, String asset) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LicenseTextScreen(title: title, asset: asset),
      ),
    );
  }

  @override
  State<LicenseTextScreen> createState() => _LicenseTextScreenState();
}

class _LicenseTextScreenState extends State<LicenseTextScreen> {
  late Future<List<String>> _blocks;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _blocks = DefaultAssetBundle.of(context)
        .loadString(widget.asset)
        .then(
          (text) => widget.asset == 'THIRD_PARTY_NOTICES.md'
              ? [text]
              : text.split('\n\n'),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: FutureBuilder<List<String>>(
          future: _blocks,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text(AppLocalizations.of(context).assetError),
              );
            }
            final blocks = snapshot.data;
            if (blocks == null) {
              return const Center(child: CircularProgressIndicator());
            }
            if (widget.asset == 'THIRD_PARTY_NOTICES.md') {
              return ThirdPartyNotices(
                source: blocks.single,
                openLicense: (title, asset) =>
                    LicenseTextScreen.open(context, title, asset),
              );
            }
            return Scrollbar(
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: blocks.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(blocks[index]),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
