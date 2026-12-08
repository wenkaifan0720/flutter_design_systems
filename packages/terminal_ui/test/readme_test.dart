// The README's examples, as they are written there: if one stops compiling
// or stops doing what the README says, this fails. Its first Dart block is the
// minimal app: example/lib/minimal.dart word for word, which the example's
// analysis compiles; 12 lines or fewer, a TermApp importing Terminal alone.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'support/plain_page.dart';

// "Mount Terminal".
class Deploy extends StatelessWidget {
  const Deploy({super.key});

  @override
  Widget build(BuildContext context) => TermPane(
    title: const Text('new deploy'),
    child: TermButton.filled(label: const Text('deploy'), onPressed: () {}),
  );
}

void rollBack() {}

// "Make it yours".
(TermThemeData, Widget) makeItYours() {
  final base = TermThemeData.dark(
    // Your brand's colour, drawn as given.
    accent: const Color(0xFF0A7D4F),
  );

  final theme = base.copyWith(
    // Every primary button.
    filledButtonStyle: TermStyle(
      backgroundColor: WidgetStatePropertyAll(
        TermAnsi.magenta.of(base.palette),
      ),
      sideColor: WidgetStatePropertyAll(TermAnsi.magenta.of(base.palette)),
    ),
  );

  // One button.
  final button = TermButton(
    label: const Text('roll back'),
    onPressed: rollBack,
    style: TermStyle(
      foregroundColor: WidgetStatePropertyAll(theme.warning),
      sideColor: WidgetStatePropertyAll(theme.warning),
    ),
  );
  return (theme, button);
}

// The hover paragraph.
TermThemeData withHover() => TermThemeData.dark().copyWith(
  listTileStyle: TermStyle(
    backgroundColor: WidgetStateProperty.fromMap({
      WidgetState.hovered: TermAnsi.blue
          .of(TermPalette.night)
          .withValues(alpha: 0.2),
    }),
  ),
);

// "One part, or every part": the app's style set once, and one part's.
TermThemeData everyPart() => TermThemeData.dark().copyWith(
  buttonStyle: TermStyle.from(
    fixedSize: const Size.fromHeight(40),
    shape: const StadiumBorder(),
  ),
  checkboxStyle: TermStyle.from(fixedSize: const Size.square(28)),
);

void deploy() {}

Widget onePart() => TermButton(
  label: const Text('deploy'),
  onPressed: deploy,
  style: TermStyle.from(padding: const EdgeInsets.symmetric(horizontal: 24)),
);

// The painted face of the [n]th button or box: its brackets' or its outline's
// box.
Size _face(WidgetTester tester, Finder part) => tester.getSize(
  find
      .descendant(
        of: part,
        matching: find.byWidgetPredicate(
          (w) => w is CustomPaint && w.painter != null,
        ),
      )
      .first,
);

void main() {
  testWidgets(
    "the app's style sizes every button and box; one part's pads it",
    (tester) async {
      Widget app(TermThemeData theme) => TermApp(
        theme: theme,
        darkTheme: theme,
        home: Align(
          alignment: Alignment.topLeft,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TermButton(label: Text('deploy'), onPressed: deploy),
              onePart(),
              TermCheckbox(value: true, onChanged: (_) {}),
            ],
          ),
        ),
      );
      await tester.pumpWidget(app(TermThemeData.dark()));
      await tester.pump(const Duration(milliseconds: 400));
      final plain = _face(tester, find.byType(TermButton).first);
      await tester.pumpWidget(app(everyPart()));
      await tester.pump(const Duration(milliseconds: 400));
      expect(_face(tester, find.byType(TermButton).first).height, 40);
      expect(_face(tester, find.byType(TermCheckbox)), const Size(28, 28));
      expect(
        _face(tester, find.byType(TermButton).at(1)).width,
        greaterThan(plain.width),
      );
      expect(
        tester.getSize(find.byType(TermCheckbox)).height,
        greaterThanOrEqualTo(40),
      );
    },
  );

  test("the README's first Dart block is example/lib/minimal.dart", () {
    final readme = File('README.md').readAsStringSync();
    final block = RegExp(r'```dart\n([\s\S]*?)```')
        .firstMatch(readme)!
        .group(1)!;
    expect(block, File('example/lib/minimal.dart').readAsStringSync());
    expect(block.trimRight().split('\n').length, lessThanOrEqualTo(12));
    expect(block, contains("import 'package:terminal_ui/terminal_ui.dart';"));
    expect(block, contains('runApp('));
    expect(block, contains('TermApp('));
    expect(RegExp("^import ", multiLine: true).allMatches(block).length, 1);
  });

  test('the install line adds terminal_ui alone', () {
    final readme = File('README.md').readAsStringSync();
    final install = readme.substring(
      readme.indexOf('## Install'),
      readme.indexOf('## A first app'),
    );
    expect(install, contains('```sh\nflutter pub add terminal_ui\n```'));
    expect(install, isNot(contains('material_ui')));
  });

  testWidgets('the first app builds', (tester) async {
    await tester.pumpWidget(
      TermApp(
        home: Center(
          child: TermButton.filled(
            label: const Text('deploy'),
            onPressed: () {},
          ),
        ),
      ),
    );
    expect(find.textContaining('deploy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('under a MaterialApp the host still mounts', (tester) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: termPages,
        builder: (context, child) => TermHost(child: child!),
        home: Center(
          child: TermButton.filled(
            label: const Text('deploy'),
            onPressed: () {},
          ),
        ),
      ),
    );
    expect(find.textContaining('deploy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the theme setup builds', (tester) async {
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: termPages,
        builder: (context, child) =>
            TermTheme(data: TermThemeData.dark(), child: child!),
        home: const Deploy(),
      ),
    );
    expect(find.textContaining('new deploy'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('the brand is the accent and every primary button is magenta', () {
    final (theme, _) = makeItYours();
    expect(theme.accent, const Color(0xFF0A7D4F));
    expect(
      theme.components.filledButton?.backgroundColor?.resolve(const {}),
      TermAnsi.magenta.of(theme.palette),
    );
  });

  testWidgets('one button takes its own colours', (tester) async {
    final (theme, button) = makeItYours();
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: termPages,
        home: TermTheme(
          data: theme,
          child: Center(child: button),
        ),
      ),
    );
    expect(find.text('roll back'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('a hover style is one line away', () {
    final style = withHover().components.listTile!;
    expect(style.backgroundColor?.resolve(const {}), isNull);
    expect(
      style.backgroundColor?.resolve(const {WidgetState.hovered}),
      isNotNull,
    );
  });
}
