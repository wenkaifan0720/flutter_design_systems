// Lacquer installs as the README shows, in the builder of any app widget:
// MaterialApp, CupertinoApp and WidgetsApp, by day and by night. A page, a
// field, a dialog and a toast work under each.
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoApp;
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

class _LibraryPage extends StatelessWidget {
  const _LibraryPage();

  @override
  Widget build(BuildContext context) => LacquerScreen(
    topBar: const LacquerAppBar(title: 'Library'),
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const LacquerTextField(labelText: 'Title'),
        const SizedBox(height: LacquerSpacing.regular),
        LacquerButton(
          onPressed: () => showLacquerDialog<void>(
            context: context,
            builder: (context) => LacquerDialog(
              title: 'Remove Orlando?',
              content: const Text('Its notes stay in Notes.'),
              actions: [
                LacquerButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Keep'),
                ),
              ],
            ),
          ),
          child: const Text('Remove'),
        ),
        LacquerButton(
          onPressed: () => showLacquerToast(context, 'Saved'),
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

void main() {
  final hosts = <String, Widget Function(Brightness)>{
    'MaterialApp': (b) => MaterialApp(
      builder: (context, child) => LacquerHost(brightness: b, child: child!),
      home: const _LibraryPage(),
    ),
    'CupertinoApp': (b) => CupertinoApp(
      builder: (context, child) => LacquerHost(brightness: b, child: child!),
      home: const _LibraryPage(),
    ),
    'WidgetsApp': (b) => WidgetsApp(
      color: const Color(0xFF982C1C),
      builder: (context, child) => LacquerHost(brightness: b, child: child!),
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      home: const _LibraryPage(),
    ),
  };

  for (final MapEntry(key: host, value: app) in hosts.entries) {
    for (final b in Brightness.values) {
      testWidgets(
        '${b.name}: a page, a field, a dialog and a toast under $host',
        (tester) async {
          await tester.pumpWidget(app(b));
          await tester.pumpAndSettle();
          final remove = find.bySemanticsLabel('Remove');
          expect(remove, findsOneWidget);
          expect(
            LacquerTheme.of(tester.element(find.byType(LacquerAppBar)))
                .colors
                .brightness,
            b,
          );

          await tester.enterText(find.byType(EditableText), 'Orlando');
          await tester.pump();
          expect(find.text('Orlando'), findsOneWidget);

          await tester.tap(remove);
          await tester.pumpAndSettle();
          expect(find.byType(LacquerDialog), findsOneWidget);
          await tester.tap(find.bySemanticsLabel('Keep'));
          await tester.pumpAndSettle();
          expect(find.byType(LacquerDialog), findsNothing);

          await tester.tap(find.bySemanticsLabel('Save'));
          await tester.pump(const Duration(milliseconds: 400));
          expect(find.text('Saved'), findsOneWidget);
          await tester.pumpAndSettle(const Duration(seconds: 10));
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
