// CHANGELOG 5.0.0, "Moving from 4.x": an app with Material or Cupertino
// widgets of its own under Fluent2App gives their words itself. The lines the
// CHANGELOG gives are compiled and run here, and the first test checks the
// CHANGELOG still says what this file runs.
import 'dart:io';

import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show Material, MaterialLocalizations, TextField;
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

// A page with a Material text field on it.
class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const Material(child: Center(child: TextField()));
}

// The app the CHANGELOG gives.
Widget _moved() => const Fluent2App(
  localizationsDelegates: [
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: InboxPage(),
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
    final app = code.indexWhere((l) => l.contains('Fluent2App('));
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

  testWidgets('without them, a Material text field under Fluent2App finds no '
      "Material words: 5.0's Fluent2App gives none", (tester) async {
    await tester.pumpWidget(const Fluent2App(home: InboxPage()));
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
      const Fluent2App(
        locale: Locale('de'),
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        localizationsDelegates: [
          GlobalMaterialLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: InboxPage(),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final context = tester.element(find.byType(TextField));
    expect(MaterialLocalizations.of(context).copyButtonLabel, 'Kopieren');
  });
}
