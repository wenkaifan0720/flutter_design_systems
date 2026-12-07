// sketch_ui 0.2.0's adopter round (r7): one test to each of its papercuts and
// to the one fault it saw, the side column's header standing about 8 dp under
// the page title beside it at 1440. The swatch part (papercut 7) has its own
// tests (palette_swatch_test.dart), as do the text input types (papercut 9,
// text_input_types_test.dart).
import 'dart:io';

import 'package:material_ui/material_ui.dart'
    show MaterialApp, PageTransitionsTheme, Theme, ThemeData;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sketch_ui/sketch_ui.dart';

final _readme = File('README.md').readAsStringSync();

String _section(String from, String to) =>
    _readme.substring(_readme.indexOf(from), _readme.indexOf(to));

// The doc comment over the top-level declaration that [line] opens.
String _docOver(List<String> lines, int line) {
  var j = line - 1;
  while (j >= 0 &&
      (lines[j].startsWith('@') ||
          // A long annotation's message and its closing parenthesis.
          lines[j].startsWith('  ') ||
          lines[j] == ')' ||
          (lines[j].startsWith('//') && !lines[j].startsWith('///')))) {
    j--;
  }
  final doc = <String>[];
  while (j >= 0 && lines[j].startsWith('///')) {
    doc.insert(0, lines[j]);
    j--;
  }
  return doc.join('\n');
}

final _declaration = RegExp(
  r'^(?:(?:abstract|final|sealed|base|interface|mixin)\s+)*'
  r'(?:class|mixin|enum|extension|typedef)\s+([A-Za-z_]\w*)'
  r'|^(?:const|final)\s+(?:[\w<>?, ]+\s+)?([a-z_]\w*)\s*='
  r'|^[A-Za-z][\w<>?, ]*\s+([a-z_]\w*)\s*(?:<[^>(]*>)?\(',
);

// Where [text]'s line is drawn: its box's top as painted (a cap-centred
// label is drawn moved, and its transform says so).
double _top(WidgetTester tester, Finder text) => tester.getTopLeft(text).dy;

TextStyle _style(WidgetTester tester, Finder text) =>
    tester.renderObject<RenderParagraph>(text).text.style!;

void main() {
  test('1. the install line is sketch_ui alone, with a note for a Flutter '
      "3.50 template's material_ui import, and the first app is a SketchApp "
      'that imports only the look', () {
    final install = _section('## Install', '## A first app');
    expect(install, contains('flutter pub add sketch_ui\n'));
    expect(install, contains('Flutter 3.50'));
    expect(install, isNot(contains('flutter pub add sketch_ui material_ui')));
    final first = _section('## A first app', '## What');
    expect(first, contains('const SketchApp('));
    expect(
      RegExp(
        r"^import '([^']+)';",
        multiLine: true,
      ).allMatches(first).map((m) => m.group(1)),
      ['package:sketch_ui/sketch_ui.dart'],
    );
  });

  test("2. every public declaration names its group, the README's table's, "
      'so the API reference groups the parts', () {
    final missing = <String>[];
    final groups = <String>{};
    for (final f in Directory('lib/src/sketch').listSync().whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final m = _declaration.firstMatch(lines[i]);
        if (m == null ||
            lines[i].startsWith(RegExp('(import|export|part|library)\\b'))) {
          continue;
        }
        final name = m.group(1) ?? m.group(2) ?? m.group(3)!;
        if (name.startsWith('_')) continue;
        final category = RegExp(r'\{@category ([^}]+)\}')
            .firstMatch(_docOver(lines, i));
        if (category == null) {
          missing.add(name);
        } else {
          groups.add(category.group(1)!);
        }
      }
    }
    expect(missing, isEmpty);
    for (final row in RegExp(
      r'^\| ([^|]+?) \| `',
      multiLine: true,
    ).allMatches(_section("## What's inside", '## Colour'))) {
      expect(groups, contains(row.group(1)));
    }
  });

  test('3. the install section names the icons it brings, and for the rest of '
      'Lucide lucide_icons_flutter and its import', () {
    final install = _section('## Install', '## A first app');
    expect(install, contains('SketchIcons'));
    expect(install, contains('flutter pub add\nlucide_icons_flutter'));
    expect(install, contains('package:lucide_icons_flutter/lucide_icons.dart'));
  });

  test(
    "4. SketchSpacing's own page gives each step's value and where it goes",
    () {
      final lines = File('lib/src/sketch/theme.dart').readAsLinesSync();
      final at = lines.indexWhere(
        (l) => l.startsWith('abstract final class SketchSpacing'),
      );
      final doc = _docOver(lines, at).replaceAll(RegExp(r'\n/// ?'), ' ');
      for (final (name, value) in [
        ('tight', SketchSpacing.tight),
        ('small', SketchSpacing.small),
        ('medium', SketchSpacing.medium),
        ('regular', SketchSpacing.regular),
        ('large', SketchSpacing.large),
        ('huge', SketchSpacing.huge),
        ('section', SketchSpacing.section),
      ]) {
        expect(doc, contains('[$name] ${value.toInt()}'));
      }
      expect(doc, contains("between a form's fields"));
      expect(doc, contains('between keys side by side'));
    },
  );

  testWidgets("5. page motion: SketchHost leaves a MaterialApp's theme as "
      "the app gave it, and one that names sketchPageTransitions pushes Sketch's "
      'pages; the README needs no Material for it', (tester) async {
    Map<TargetPlatform, PageTransitionsBuilder>? builders;
    Future<void> pump(ThemeData? theme) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          builder: (context, child) => SketchHost(child: child!),
          home: Builder(
            builder: (context) {
              builders = Theme.of(context).pageTransitionsTheme.builders;
              return const SizedBox();
            },
          ),
        ),
      );
      // MaterialApp blends one theme into the next.
      await tester.pumpAndSettle();
    }

    await pump(null);
    expect(builders, isNot(sketchPageTransitions));
    await pump(
      ThemeData(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: sketchPageTransitions,
        ),
      ),
    );
    expect(builders, sketchPageTransitions);
    expect(
      _readme,
      isNot(contains('pageTransitionsTheme: PageTransitionsTheme(')),
    );
  });

  for (final scale in [1.0, 1.5]) {
    testWidgets("6. at 1440 the side column's header stands on the page "
        "title's baseline (text at ${scale}x)", (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: SketchHost(brightness: Brightness.light, child: child!),
          ),
          home: SketchScaffold(
            destinations: const [
              SketchDestination(
                icon: SketchIcon(LucideIcons.bookOpen),
                label: 'Books',
              ),
              SketchDestination(
                icon: SketchIcon(LucideIcons.settings),
                label: 'Settings',
              ),
            ],
            selectedIndex: 0,
            onDestinationSelected: (_) {},
            // Short enough for one line at 1.5x in the test font, whose
            // glyphs are each an em wide (the hand face's 'Shelf' is too).
            header: const Text('Ink'),
            body: const SketchScreen(
              topBar: SketchAppBar(title: Text('Reading list')),
              body: SizedBox(height: 200),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final name = find.text('Ink');
      final title = find.text('Reading list');
      // One face, one size, one line height: lines drawn from the same top
      // stand on the same baseline.
      expect(_style(tester, name).fontSize, _style(tester, title).fontSize);
      expect(_style(tester, name).height, _style(tester, title).height);
      expect(_style(tester, name).fontFamily, _style(tester, title).fontFamily);
      expect(
        _top(tester, name),
        moreOrLessEquals(_top(tester, title), epsilon: 0.5),
      );
    });
  }

  test("8. SketchScreen.footer shows a footer of two keys", () {
    final source = File('lib/src/sketch/navigation.dart').readAsLinesSync();
    // The first footer field is SketchSideNavigation's; the screen's is the
    // one whose doc shows the keys.
    final docs = [
      for (var i = 0; i < source.length; i++)
        if (source[i] == '  final Widget? footer;') _docOverIndented(source, i),
    ];
    expect(
      docs,
      contains(
        allOf(
          contains('footer: Wrap('),
          contains('WrapAlignment.end'),
          contains('SketchButton.primary('),
        ),
      ),
    );
  });
}

String _docOverIndented(List<String> lines, int line) {
  final doc = <String>[];
  for (var j = line - 1; j >= 0 && lines[j].trimLeft().startsWith('///'); j--) {
    doc.insert(0, lines[j]);
  }
  return doc.join('\n');
}
