// CHANGELOG 5.0.0, "Moving from 4.x": an app with Material or Cupertino
// widgets of its own under ComicApp gives their words itself. The lines the
// CHANGELOG gives are compiled and run here, and the first test checks the
// CHANGELOG still says what this file runs. The last test checks its word on
// ComicSheetPage.
import 'dart:io';

import 'package:comic_ui/comic_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show ListTile, Material, MaterialLocalizations, MaterialType, TextField;

// A page with a Material text field on it.
class PanelsPage extends StatelessWidget {
  const PanelsPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const Material(child: Center(child: TextField()));
}

// The app the CHANGELOG gives.
Widget _moved() => const ComicApp(
  localizationsDelegates: [
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: PanelsPage(),
);

// The lines of the CHANGELOG's code under "Moving from 4.x", each trimmed.
List<String> _changelogCode() {
  final changelog = File('CHANGELOG.md').readAsStringSync();
  final moving = changelog.substring(
    changelog.indexOf('### Moving from 4.x'),
    changelog.indexOf('## 4.1.1'),
  );
  final start = moving.indexOf('```dart') + '```dart'.length;
  final end = moving.indexOf('```', start);
  return [
    for (final line in moving.substring(start, end).split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];
}

void main() {
  test("the CHANGELOG's lines are this file's, in order", () {
    final here = [
      for (final line in File(
        'test/moving_from_4x_test.dart',
      ).readAsLinesSync())
        line.trim(),
    ];
    final code = _changelogCode();
    expect(code, isNotEmpty);
    // The imports, then the app, each a run of this file's lines.
    final app = code.indexWhere((l) => l.contains('ComicApp('));
    for (final run in [code.sublist(0, app), code.sublist(app)]) {
      // The app's first line may follow a declaration on this file's line.
      final at = here.indexWhere((l) => l.endsWith(run.first));
      expect(at, isNot(-1), reason: run.first);
      // A statement's own ';' after the app's last ')' is this file's.
      String bare(String l) => l.replaceFirst(RegExp(r'[;,]$'), '');
      expect(
        here.sublist(at + 1, at + run.length).map(bare),
        run.sublist(1).map(bare),
      );
    }
  });

  testWidgets('without them, a Material text field under ComicApp finds no '
      "Material words: 5.0's ComicApp gives none", (tester) async {
    await tester.pumpWidget(const ComicApp(home: PanelsPage()));
    expect(tester.takeException(), isA<FlutterError>());
  });

  testWidgets("with them, it builds, and Material's and Cupertino's words are "
      'there', (tester) async {
    await tester.pumpWidget(_moved());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final context = tester.element(find.byType(TextField));
    expect(MaterialLocalizations.of(context).copyButtonLabel, 'Copy');
    expect(
      CupertinoLocalizations.of(context).selectAllButtonLabel,
      'Select All',
    );
  });

  testWidgets('with them, in German, the words are German', (tester) async {
    await tester.pumpWidget(
      const ComicApp(
        locale: Locale('de'),
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: PanelsPage(),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final context = tester.element(find.byType(TextField));
    expect(MaterialLocalizations.of(context).copyButtonLabel, 'Kopieren');
  });

  testWidgets("a ComicSheetPage's screen finds no Material; one it puts round "
      'its own Material widgets works', (tester) async {
    Object? found = 'unset';
    var taps = 0;
    await tester.pumpWidget(
      ComicApp(
        home: Navigator(
          pages: [
            ComicSheetPage<void>(
              child: Builder(
                builder: (context) {
                  found = Material.maybeOf(context);
                  return Material(
                    type: MaterialType.transparency,
                    child: ListTile(
                      title: const Text('Row'),
                      onTap: () => taps++,
                    ),
                  );
                },
              ),
            ),
          ],
          onDidRemovePage: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(found, isNull);
    await tester.tap(find.text('Row'));
    expect(taps, 1);
  });
}
