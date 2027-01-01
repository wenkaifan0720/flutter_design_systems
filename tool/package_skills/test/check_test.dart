import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:package_skills/package_skills.dart';
import 'package:path/path.dart' as p;

void main() {
  final workspace = Workspace.find();

  test('every look with a page has its test', () {
    expect(
      [
        for (final look in workspace.written)
          if (!File(
            p.join(workspace.tool, 'test', 'looks', '${look}_test.dart'),
          ).existsSync())
            look,
      ],
      isEmpty,
      reason: "Copy another look's: test/looks/frosted_test.dart",
    );
  });

  test('every look says what a component of its own is made with', () {
    for (final look in workspace.written) {
      final page = LookPage.read(workspace, look);
      if (page.component.isNotEmpty) continue;
      expect(
        page.own?.lead,
        anyOf(
          contains('`RawButton`'),
          matches(RegExp(r'`\w+(Pressable|Tap)`')),
        ),
        reason: 'site/look_pages/$look.md, "Make a component of your own"',
      );
    }
  });

  group('a list names', () {
    late final PackageLibrary library;
    setUpAll(() async {
      library = await PackageLibrary.open(workspace, 'ant_design_ui');
    });

    List<String> names(String type, String reach) => [
      for (final (name, _) in library.values(type, reach)) name,
    ];

    test("an object's values where the way leads through one", () {
      expect(
        names('AntColors', 'theme.colors.primary'),
        allOf(contains('primary'), isNot(contains('daybreak'))),
      );
    });

    test("the class's own where the way names the class", () {
      expect(
        names('AntIcons', 'AntIcon(AntIcons.plusOutlined)'),
        contains('plusOutlined'),
      );
    });
  });

  group('a description says', () {
    late final PackageLibrary terminal, frosted, one, glass;
    setUpAll(() async {
      glass = await PackageLibrary.open(workspace, 'liquid_glass_design_ui');
      one = await PackageLibrary.open(workspace, 'one_design_ui');
      terminal = await PackageLibrary.open(workspace, 'terminal_ui');
      frosted = await PackageLibrary.open(workspace, 'frosted_ui');
    });

    test('what only a named constructor needs', () {
      expect(
        terminal.describe('TermScaffold'),
        matches(
          RegExp(r'TermScaffold\.branches\(…\).*Needs .*`selectedIndex`'),
        ),
      );
    });

    test('what the asserts hold the parameters to', () {
      expect(
        frosted.describe('FrostedRadioGroup'),
        contains('Has to be true: `labelText != null || label != null`'),
      );
    });

    test('what only the comment of the whole says of a parameter', () {
      expect(
        one.describe('showOneDialog'),
        contains('- `Rect? from`: On a wide window it opens beside `from`;'),
      );
    });

    test('nothing of a default that is private', () {
      final page = one.describe('OnePage');
      expect(page, contains('onPopInvoked`: Called after'));
      expect(page, isNot(contains('= _')));
    });

    test("in one line what is as in Flutter's app or in another field", () {
      expect(
        one.describe('OneApp'),
        matches(RegExp(r'- As in `WidgetsApp`: `navigatorKey`, .*`actions`')),
      );
      expect(
        frosted.describe('FrostedTextFormField'),
        matches(RegExp(r'- As in `FrostedTextField`: `labelText`, ')),
      );
    });

    test('what a piece is, where it is asked for', () {
      expect(
        one.describe('OneDialog', introduced: true),
        startsWith('`OneDialog(…)`: A dialog, for a question'),
      );
      expect(one.describe('OneDialog'), startsWith('`OneDialog(…)`\n'));
    });

    test("ui_core's classes that a part takes", () {
      expect(
        frosted.related(['FrostedDataTable'], prefix: 'Frosted'),
        containsAll(['RawDataTableController', 'RawDataColumn']),
      );
    });

    test('how the theme hands out a class', () {
      expect(frosted.handedOut('FrostedHue', 'FrostedThemeData'), 'hue(i)');
      expect(frosted.handedOut('FrostedSpacing', 'FrostedThemeData'), isNull);
    });

    test("nothing of what is the package's own business", () {
      expect(glass.describe('GlassKind'), '`GlassKind`: `regular`, `clear`');
      expect(
        [
          for (final (name, _) in glass.values('GlassKind', 'GlassKind.clear'))
            name,
        ],
        ['regular', 'clear'],
      );
      expect(
        glass.describe('GlassGroup'),
        allOf(contains('`GlassGroup(…)`'), isNot(contains('GlassGroup.held'))),
      );
      expect(glass.takes('GlassRow', 'onTap'), isTrue);
      expect(glass.takes('GlassUnfold', 'framed'), isFalse);
      expect(
        glass.related(['GlassUnfold'], prefix: 'Glass'),
        isNot(contains('GlassFade')),
      );
    });

    test("a grid's lengths", () {
      expect([
        for (final (name, _) in terminal.values('TermGrid', 'grid.cell')) name,
      ], allOf(contains('cols(n)'), contains('colsIn(width)')));
    });
  });

  group("the screens' test loads Roboto", () {
    for (final (look, loads) in [('ant', true), ('frosted', false)]) {
      test('$look: $loads', () async {
        final page = LookPage.read(workspace, look);
        final files = await buildSkill(
          workspace,
          page,
          await PackageLibrary.open(workspace, page.package),
        );
        expect(
          files['assets/screens_test.dart'],
          loads ? contains('Roboto-') : isNot(contains('Roboto-')),
        );
      });
    }
  });

  test('the skill says how a day is written', () async {
    final page = LookPage.read(workspace, 'one_ui');
    final files = await buildSkill(
      workspace,
      page,
      await PackageLibrary.open(workspace, page.package),
    );
    expect(files['SKILL.md'], contains('formatNarrowWeekday'));
  });

  test("the screens' test draws shadows soft", () async {
    final page = LookPage.read(workspace, 'frosted');
    final files = await buildSkill(
      workspace,
      page,
      await PackageLibrary.open(workspace, page.package),
    );
    expect(
      files['assets/screens_test.dart'],
      contains('debugDisableShadows = false'),
    );
  });

  group('the check finds', () {
    final page = LookPage.read(workspace, 'frosted');
    late final PackageLibrary library;
    setUpAll(() async {
      library = await PackageLibrary.open(workspace, page.package);
    });

    Future<List<String>> faults(String text) =>
        checkSkill(page, library, {'SKILL.md': text});

    test("the package's own names in code with a package that only the "
        'documentation has', () async {
      Future<List<String>> inPart(String button) => checkSkill(page, library, {
        'references/parts/note.md':
            '''
```dart
import 'package:flutter/widgets.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:frosted_ui/frosted_ui.dart';

Widget note(QuillController note) => Column(
  children: [QuillEditor.basic(controller: note), $button],
);
```
''',
      });
      const say = "onPressed: () {}, child: Text('Send')";
      expect(await inPart('FrostedButton($say)'), isEmpty);
      expect(await inPart('FrostedKnopf($say)'), [contains('FrostedKnopf')]);
      expect(await inPart('FrostedButton($say, big: 1)'), [contains("'big'")]);
    });

    test('nothing in text that is right', () async {
      expect(
        await faults(
          'A `FrostedCard` takes `onPressed:`; `FrostedButton.quiet`, '
          '`FrostedListSection(title: …)`, `theme.textTheme.bodySmall`.',
        ),
        isEmpty,
      );
    });

    test('a mark for dartdoc', () async {
      expect(await faults('`{@template a.b}` Whether it opens.'), [
        contains('{@template a.b}'),
      ]);
    });

    group('on the page on drawing', () {
      Future<List<String>> drawing(String text) =>
          checkSkill(page, library, {'references/drawing.md': text});
      const parts = "import 'package:frosted_ui/frosted_parts.dart';";
      const edge = 'The edge is `frostedLitEdge(theme, …)`.';

      test('nothing in code told in pieces', () async {
        expect(
          await drawing(
            '```dart\ndouble gap() => 2;\n```\n\n'
            '```dart\n$parts\n\ndouble twice() => gap() * 2;\n```',
          ),
          isEmpty,
        );
      });

      test('nothing in a name of a library its code imports', () async {
        expect(await drawing('$edge\n\n```dart\n$parts\n```'), isEmpty);
      });

      test('a name of a library its code does not import', () async {
        expect((await drawing(edge)).join('\n'), contains('frostedLitEdge'));
      });

      test('nothing in what a painter calls its own', () async {
        const call = 'Now is `Color.lerp(color, ink, x)`.';
        expect(await drawing(call), isEmpty);
        expect(await faults(call), isNotEmpty);
      });
    });

    group('in the table of choices', () {
      Future<String> rows(String use, String not) async =>
          (await faults('| Something | $use | $not |')).join('\n');

      test('nothing where the two sides differ', () async {
        expect(
          await rows('`FrostedSwitch`', '`FrostedCheckbox` for a setting'),
          isEmpty,
        );
        expect(await rows('`FrostedSwitch`', '–'), isEmpty);
      });

      test('nothing where the part is told from its wrong use', () async {
        expect(
          await rows(
            '`FrostedSwitch`',
            '`FrostedSwitch` beside a text by hand',
          ),
          isEmpty,
        );
      });

      test('a row that says no to the part it says yes to', () async {
        expect(
          await rows('`FrostedSwitch`', 'a `FrostedSwitch`'),
          contains('is what to use'),
        );
        expect(
          await rows('`FrostedSwitch`', '`FrostedCard`, or `FrostedSwitch`'),
          contains('is what to use'),
        );
      });

      test('a part joined to itself', () async {
        expect(
          await rows('`FrostedSwitch`', 'a `FrostedCard` in a `FrostedCard`'),
          contains('is what to use'),
        );
      });
    });

    group('on the page on components of one\'s own', () {
      Future<List<String>> component(String text) =>
          checkSkill(page, library, {'references/components.md': text});
      const own =
          "```dart\nimport 'package:frosted_ui/frosted_ui.dart';\n\n"
          'class Pill extends StatelessWidget {\n'
          '  const Pill({super.key, this.glow = 0});\n\n'
          '  final double glow;\n\n'
          '  @override\n'
          '  Widget build(BuildContext context) => const SizedBox();\n'
          '}\n```';

      test('nothing in a class the page makes itself', () async {
        expect(await component('A `Pill` stays.\n\n$own'), isEmpty);
      });

      test('a class nobody makes', () async {
        expect(
          (await component('A `FrostedPill` stays.\n\n$own')).join('\n'),
          contains('FrostedPill'),
        );
      });
    });

    for (final (what, text, name) in [
      ('a class', 'Use `FrostedThing`.', 'FrostedThing'),
      ('a constructor', 'Use `FrostedButton.loud`.', 'loud'),
      ('a parameter in a call', 'Use `FrostedCard(glow: 2)`.', 'glow'),
      ('a parameter by itself', '`FrostedCard` takes `glow:`.', 'glow'),
      ('a text style', 'Use `theme.textTheme.huge`.', 'huge'),
      (
        'a name in code',
        "```dart\nimport 'package:frosted_ui/frosted_ui.dart';\n"
            'const card = FrostedCard(glow: 2, child: Text(""));\n```',
        'glow',
      ),
      ('a link', 'See [cards](references/cards.md).', 'references/cards.md'),
    ]) {
      test('$what that does not exist', () async {
        final found = await faults(text);
        expect(found, isNotEmpty);
        expect(found.join('\n'), contains(name));
      });
    }
  });
}
