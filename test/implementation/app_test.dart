import 'package:flutter_test/flutter_test.dart';
import 'package:kanboard_modern_ui/app.dart';
import 'package:kanboard_modern_ui/main.dart' as app;
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the entry point starts the application shell', (tester) async {
    app.main();
    await tester.pump();

    expect(find.byType(KanboardApp), findsOneWidget);
    expect(find.text('Kanboard Modern-UI'), findsOneWidget);
  });

  testWidgets('shows the app name in Material 3 across orientation changes', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(360, 800));
    await tester.pumpWidget(const KanboardApp());

    final name = find.text('Kanboard Modern-UI');
    expect(name, findsOneWidget);
    expect(Theme.of(tester.element(name)).useMaterial3, isTrue);

    await tester.binding.setSurfaceSize(const Size(800, 360));
    await tester.pumpAndSettle();
    expect(name, findsOneWidget);
    expect(tester.getCenter(name), const Offset(400, 180));
  });
}
