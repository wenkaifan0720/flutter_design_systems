// The family's two contrast floors (usability, not style). A bare Text under
// FrostedApp, with no screen or scaffold round it, reads in the theme's ink
// on the app's ground by day, by night and after a theme change, as
// CupertinoApp gives WidgetsApp its theme's text style. And the words of a
// row at rest, hovered, focused and chosen (a tree's, a list's, a menu's, a table's, a select's options and a segmented button's) read 4.5:1 on what
// is drawn under them by day and by night, left to right and right to left,
// on the host's own ground and on a screen's: read in the drawn pixels, in
// Frosted's own faces, by ui_core_test's DesignContrastCheck. Each word's
// reading prints as a CENSUS line.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

Future<void> _fonts() async {
  final manifest = (json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>).cast<Map<String, dynamic>>();
  for (final family in manifest) {
    final name = family['family'] as String;
    final fonts = (family['fonts'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    for (final alias in [
      name,
      if (!name.startsWith('packages/')) 'packages/frosted_ui/$name',
    ]) {
      final loader = FontLoader(alias);
      for (final font in fonts) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  }
}

const _look = 'Frosted';

double _luminance(Color c) {
  double ch(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double _ratio(Color a, Color b) {
  final x = _luminance(a), y = _luminance(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

// --- A bare Text under the app ---------------------------------------------

const _bare = 'Nothing here yet';

/// The bare words' ink on the ground of the theme they stand in: Flutter
/// draws a Text with no colour black.
void _bareReads(WidgetTester tester, String when) {
  final words = find.text(_bare);
  final ink =
      tester.renderObject<RenderParagraph>(words).text.style?.color ??
      const Color(0xFF000000);
  final ground = FrostedTheme.of(tester.element(words)).colorScheme.background;
  final ratio = _ratio(Color.alphaBlend(ink, ground), ground);
  // ignore: avoid_print
  print(
    'CENSUS bare text $when: ${_hex(ink)} on ${_hex(ground)} '
    '${ratio.toStringAsFixed(2)}:1',
  );
  expect(
    ratio,
    greaterThanOrEqualTo(4.5),
    reason:
        '$when: a bare Text reads ${_hex(ink)} on ${_hex(ground)}, '
        '${ratio.toStringAsFixed(2)}:1',
  );
}

Future<void> _pumpBare(
  WidgetTester tester,
  Brightness brightness, {
  FrostedThemeData? theme,
  FrostedThemeData? darkTheme,
}) async {
  await tester.pumpWidget(
    FrostedApp(
      debugShowCheckedModeBanner: false,
      brightness: brightness,
      theme: theme,
      darkTheme: darkTheme,
      home: const Text(_bare),
    ),
  );
  await tester.pumpAndSettle();
}

// --- Rows in their states --------------------------------------------------

// Under the family's floor every word is a fault.
const _floor = DesignContrastCheck(
  look: _look,
  wordsFloor: 4.5,
  wordsBar: 4.5,
  largeWordsBar: 4.5,
);

// A bar no two colours meet (21:1 is the most there is): it lists every run
// of words it reads, with its ink, its ground and its ratio, so the test
// knows each row's words were read rather than passed over.
const _every = DesignContrastCheck(
  look: _look,
  wordsFloor: 22,
  wordsBar: 22,
  largeWordsBar: 22,
);

final _line = RegExp(
  r'"(.+?)" \(([\d.]+) px\): (#\w+) on (#\w+) reads ([\d.]+):1',
);

class _Scene {
  const _Scene(
    this.part,
    this.make, {
    required this.words,
    this.open,
    this.hover,
    this.focus,
    this.keys,
  });

  final String part;

  /// The part, made once for a test (what it makes, it disposes).
  final Widget Function() make;

  /// Each row's words, by the state its row is in.
  final Map<String, String> words;

  /// The words of the control that opens the popup the rows stand in.
  final String? open;

  /// The words of the row the mouse rests on.
  final String? hover;

  /// The words of the row the keyboard reaches.
  final String? focus;

  /// The keys that reach [focus], where the walk down the rows can't find
  /// it on its own (a header's check before a table's rows).
  final List<LogicalKeyboardKey>? keys;
}

const _owners = {
  'Budget.xlsx': 'Kai',
  'Roadmap.pptx': 'Mira',
  'Minutes.docx': 'Ola',
  'Notes.txt': 'Lin',
};

final _scenes = <_Scene>[
  _Scene(
    'tree',
    () {
      final controller = RawTreeController<String>(
        roots: const ['Notes', 'Design', 'Archive'],
        childrenOf: (n) =>
            n == 'Design' ? const ['Brief.docx', 'Plan.docx'] : const [],
        expanded: const ['Design'],
      )..select('Brief.docx');
      addTearDown(controller.dispose);
      return FrostedTreeView<String>(
        controller: controller,
        labelOf: (n) => n,
        semanticLabel: 'Files',
      );
    },
    words: const {
      'Notes': 'rest',
      'Brief.docx': 'chosen',
      'Plan.docx': 'focused',
      'Archive': 'hovered',
    },
    hover: 'Archive',
    focus: 'Plan.docx',
  ),
  _Scene(
    'list',
    () => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FrostedListTile(
          title: 'Inbox',
          meta: 'Twelve unread',
          selected: true,
          onPressed: () {},
        ),
        FrostedListTile(title: 'Drafts', meta: 'Two saved', onPressed: () {}),
        FrostedListTile(title: 'Sent', meta: 'Last today', onPressed: () {}),
        FrostedListTile(title: 'Trash', meta: 'Emptied', onPressed: () {}),
      ],
    ),
    words: const {
      'Inbox': 'chosen',
      'Twelve unread': 'chosen',
      'Drafts': 'hovered',
      'Two saved': 'hovered',
      'Sent': 'focused',
      'Last today': 'focused',
      'Trash': 'rest',
      'Emptied': 'rest',
    },
    hover: 'Drafts',
    focus: 'Sent',
  ),
  _Scene(
    'table',
    () {
      final controller = RawDataTableController<String>(
        rows: _owners.keys.toList(),
        columns: const [
          RawDataColumn(id: 'name', label: 'Name'),
          RawDataColumn(id: 'owner', label: 'Owner'),
        ],
      )..toggle('Budget.xlsx');
      addTearDown(controller.dispose);
      return FrostedDataTable<String>(
        controller: controller,
        semanticLabel: 'Files',
        cellBuilder: (context, row, column) =>
            Text(column.id == 'name' ? row : _owners[row]!),
      );
    },
    words: const {
      'Budget.xlsx': 'chosen',
      'Kai': 'chosen',
      'Roadmap.pptx': 'hovered',
      'Mira': 'hovered',
      'Minutes.docx': 'focused',
      'Ola': 'focused',
      'Notes.txt': 'rest',
      'Lin': 'rest',
    },
    hover: 'Roadmap.pptx',
    focus: 'Minutes.docx',
    // The header's check, the first row, then down the rows.
    keys: const [
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.tab,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
    ],
  ),
  _Scene(
    'menu',
    () => Builder(
      builder: (context) => FrostedButton(
        'Open menu',
        onPressed: () => FrostedMenu.show<String>(
          context,
          items: const [
            FrostedMenuItem('rename', 'Rename'),
            FrostedMenuItem('hidden', 'Show hidden', checked: true),
            FrostedMenuItem('move', 'Move to'),
            FrostedMenuItem('copy', 'Copy link'),
          ],
        ),
      ),
    ),
    words: const {
      'Rename': 'rest',
      'Show hidden': 'chosen',
      'Move to': 'hovered',
      'Copy link': 'focused',
    },
    open: 'Open menu',
    hover: 'Move to',
    focus: 'Copy link',
  ),
  _Scene(
    'select options',
    () => FrostedSelect<String>(
      labelText: 'Channel',
      value: 'bravo',
      options: const [
        FrostedSelectOption('alpha', 'Alpha'),
        FrostedSelectOption('bravo', 'Bravo'),
        FrostedSelectOption('charlie', 'Charlie'),
        FrostedSelectOption('delta', 'Delta'),
      ],
      onChanged: (_) {},
    ),
    words: const {
      'Alpha': 'rest',
      'Bravo': 'chosen',
      'Charlie': 'focused',
      'Delta': 'hovered',
    },
    open: 'Bravo',
    hover: 'Delta',
    focus: 'Charlie',
  ),
  _Scene(
    'segments',
    () => FrostedSegmentedButton<String>(
      label: 'Calendar view',
      segments: const [
        FrostedButtonSegment('day', 'Day'),
        FrostedButtonSegment('week', 'Week'),
        FrostedButtonSegment('month', 'Month'),
        FrostedButtonSegment('year', 'Year'),
      ],
      value: 'day',
      onChanged: (_) {},
    ),
    words: const {
      'Day': 'chosen',
      'Week': 'hovered',
      'Month': 'focused',
      'Year': 'rest',
    },
    hover: 'Week',
    focus: 'Month',
  ),
];

/// Words a ground of more than one colour stands under (glass over a
/// gradient), which the shared check passes over: the paragraph's ink, over
/// each pixel of the ground in a band just over and under its line, read at
/// the worst of them. Pixels far from the band's middle colour (another
/// line's letters) are not ground.
Future<List<String>> _readOnBlend(
  WidgetTester tester,
  RenderRepaintBoundary boundary,
  String words,
) async {
  final image = (await tester.runAsync(() => boundary.toImage()))!;
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final out = <String>[];
  int at(int x, int y) {
    final i = (y * image.width + x) * 4;
    return 0xFF000000 |
        bytes.getUint8(i) << 16 |
        bytes.getUint8(i + 1) << 8 |
        bytes.getUint8(i + 2);
  }

  for (final e in find.text(words).evaluate()) {
    final p = e.renderObject;
    if (p is! RenderParagraph || !p.attached || !p.hasSize) continue;
    final ink = p.text.style?.color ?? const Color(0xFF000000);
    final glyphs = p.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: p.text.toPlainText().length),
    );
    if (glyphs.isEmpty) continue;
    var r = glyphs.first.toRect();
    for (final b in glyphs.skip(1)) {
      r = r.expandToInclude(b.toRect());
    }
    r = MatrixUtils.transformRect(p.getTransformTo(boundary), r);
    final samples = <int>[];
    for (var x = r.left.ceil(); x < r.right.floor(); x++) {
      for (final y in [
        for (var d = 1; d <= 3; d++) ...[
          r.top.floor() - d,
          r.bottom.ceil() + d - 1,
        ],
      ]) {
        if (x >= 0 && y >= 0 && x < image.width && y < image.height) {
          samples.add(at(x, y));
        }
      }
    }
    if (samples.isEmpty) continue;
    int channel(int c, int s) => (c >> s) & 0xFF;
    final sorted = [
      for (final s in [16, 8, 0])
        ([for (final c in samples) channel(c, s)]..sort())[samples.length ~/ 2],
    ];
    final ground = [
      for (final c in samples)
        if ([
          16,
          8,
          0,
        ].indexed.every((e) => (channel(c, e.$2) - sorted[e.$1]).abs() <= 40))
          c,
    ];
    var worst = double.infinity;
    var worstGround = 0;
    for (final c in ground) {
      final g = Color(c);
      final ratio = _ratio(Color.alphaBlend(ink, g), g);
      if (ratio < worst) {
        worst = ratio;
        worstGround = c;
      }
    }
    if (ground.isEmpty) continue;
    out.add(
      '"$words" (blend, ${ground.length} px): ${_hex(ink)} on '
      '${_hex(Color(worstGround))} reads ${worst.toStringAsFixed(2)}:1',
    );
  }
  image.dispose();
  return out;
}

/// Whether the keyboard's focus is on the row [words] stand in.
bool _focusOn(WidgetTester tester, String words) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  for (final e in find.text(words).evaluate()) {
    var hit = false;
    e.visitAncestorElements((up) {
      if (up == focused) {
        hit = true;
        return false;
      }
      return true;
    });
    if (hit) return true;
  }
  return false;
}

/// Brings the keyboard's focus to the row [words] stand in: in an open
/// popup down its rows with the arrows; on a page down the rows (or along
/// them, in the reading direction) with the arrows, Tab where an arrow moves
/// nothing; or by [keys].
Future<void> _reach(
  WidgetTester tester,
  String words, {
  required bool popup,
  required TextDirection direction,
  List<LogicalKeyboardKey>? keys,
}) async {
  final trace = <String>[];
  Future<bool> press(LogicalKeyboardKey key) async {
    final before = FocusManager.instance.primaryFocus;
    await tester.sendKeyEvent(key);
    await tester.pump();
    trace.add(
      '${key.keyLabel}: ${FocusManager.instance.primaryFocus?.debugLabel}',
    );
    return FocusManager.instance.primaryFocus != before;
  }

  final along = direction == TextDirection.rtl
      ? LogicalKeyboardKey.arrowLeft
      : LogicalKeyboardKey.arrowRight;
  if (keys != null) {
    for (final key in keys) {
      await press(key);
    }
  }
  for (var i = 0; i < 40 && !_focusOn(tester, words); i++) {
    final focused = FocusManager.instance.primaryFocus?.context != null;
    if (popup) {
      await press(LogicalKeyboardKey.arrowDown);
    } else if (!focused ||
        (!await press(LogicalKeyboardKey.arrowDown) &&
            !_focusOn(tester, words) &&
            !await press(along))) {
      await press(LogicalKeyboardKey.tab);
    }
  }
  await tester.pumpAndSettle();
  expect(
    _focusOn(tester, words),
    isTrue,
    reason: 'the keyboard reaches "$words" (${trace.join(', ')})',
  );
}

void main() {
  setUpAll(_fonts);

  testWidgets('a bare Text under FrostedApp reads in the theme\'s ink, by '
      'day, by night and after a theme change', (tester) async {
    final theme = FrostedThemeData.from(accent: const Color(0xFF8A3FFC));
    final darkTheme = FrostedThemeData.from(
      accent: const Color(0xFF8A3FFC),
      brightness: Brightness.dark,
    );
    await _pumpBare(tester, Brightness.light);
    _bareReads(tester, 'day');
    await _pumpBare(tester, Brightness.dark);
    _bareReads(tester, 'night (the brightness changed)');
    await _pumpBare(
      tester,
      Brightness.light,
      theme: theme,
      darkTheme: darkTheme,
    );
    _bareReads(tester, 'day (a theme from an accent)');
    await _pumpBare(
      tester,
      Brightness.dark,
      theme: theme,
      darkTheme: darkTheme,
    );
    _bareReads(tester, 'night (a theme from an accent)');
  });

  for (final scene in _scenes) {
    for (final brightness in Brightness.values) {
      for (final direction in TextDirection.values) {
        // On the host's own ground (a page that paints none) and on a
        // screen's.
        for (final onScreen in const [false, true]) {
          // The pointer's pass and the keyboard's apart: a menu keeps one
          // row lit, the one the last input reached.
          for (final input in const ['pointer', 'keyboard']) {
            final where = onScreen ? 'on a screen' : 'on the host';
            testWidgets(
              '${scene.part}, ${brightness.name}, ${direction.name}, $where, '
              'by $input: rows at rest, hovered, focused and chosen read 4.5:1',
              (tester) async {
                tester.view
                  ..physicalSize = const Size(800, 900)
                  ..devicePixelRatio = 1;
                addTearDown(tester.view.reset);
                final part = scene.make();
                final page = Align(
                  alignment: AlignmentDirectional.topStart,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: SizedBox(width: 360, child: part),
                  ),
                );
                // The app inside a boundary of the test's own: a popup's
                // words are read over the page it opens on, as the screen
                // shows them, and what nothing paints reads as black.
                await tester.pumpWidget(
                  RepaintBoundary(
                    child: FrostedApp(
                      debugShowCheckedModeBanner: false,
                      brightness: brightness,
                      builder: (context, child) => Directionality(
                        textDirection: direction,
                        child: child!,
                      ),
                      home: onScreen
                          ? FrostedScaffold(scroll: false, body: page)
                          : page,
                    ),
                  ),
                );
                await tester.pumpAndSettle();
                if (scene.open case final open?) {
                  await tester.tap(find.text(open).first);
                  await tester.pumpAndSettle();
                }
                final shown = input == 'pointer' ? 'hovered' : 'focused';
                if (input == 'pointer') {
                  if (scene.hover case final hover?) {
                    final mouse = await tester.createGesture(
                      kind: PointerDeviceKind.mouse,
                    );
                    // In from a corner, as a hand moves a mouse: a menu
                    // lights the row a pointer moves onto, not one under a
                    // resting pointer.
                    await mouse.addPointer(location: const Offset(2, 2));
                    await tester.pump();
                    await mouse.moveTo(tester.getCenter(find.text(hover).last));
                    addTearDown(mouse.removePointer);
                    await tester.pumpAndSettle();
                  }
                } else if (scene.focus case final focus?) {
                  await _reach(
                    tester,
                    focus,
                    popup: scene.open != null,
                    direction: direction,
                    keys: scene.keys,
                  );
                }
                final words = {
                  for (final MapEntry(key: w, value: state)
                      in scene.words.entries)
                    if (state == 'rest' || state == 'chosen' || state == shown)
                      w: state,
                };
                final root = tester.element(find.byType(RepaintBoundary).first);
                final every = await _every.check(
                  root,
                  runAsync: tester.runAsync,
                );
                expect(
                  [
                    for (final p in every.problems)
                      if (p.contains("test's own font")) p,
                  ],
                  isEmpty,
                  reason: "the look's own faces are loaded",
                );
                final tag =
                    '${scene.part} ${brightness.name} ${direction.name} '
                    '${onScreen ? 'screen' : 'host'}';
                for (final MapEntry(key: w, value: state) in words.entries) {
                  final lines = [
                    for (final p in every.problems)
                      if (_line.firstMatch(p) case final m?
                          when m.group(1) == w)
                        m,
                  ];
                  if (lines.isEmpty) {
                    final blend = await _readOnBlend(
                      tester,
                      tester.renderObject<RenderRepaintBoundary>(
                        find.byType(RepaintBoundary).first,
                      ),
                      w,
                    );
                    expect(blend, isNotEmpty, reason: '"$w" ($state) is read');
                    for (final line in blend) {
                      // ignore: avoid_print
                      print('CENSUS rows $tag $state $line');
                      final ratio = double.parse(
                        RegExp(r'reads ([\d.]+):1').firstMatch(line)!.group(1)!,
                      );
                      expect(
                        ratio,
                        greaterThanOrEqualTo(4.5),
                        reason: '$tag $state: $line',
                      );
                    }
                  }
                  for (final m in lines) {
                    // ignore: avoid_print
                    print(
                      'CENSUS rows $tag $state "$w": '
                      '${m.group(3)} on ${m.group(4)} ${m.group(5)}:1',
                    );
                  }
                }
                final report = await _floor.check(
                  root,
                  runAsync: tester.runAsync,
                );
                expect([
                  for (final p in report.problems)
                    if (words.keys.any((w) => p.contains('"$w"'))) p,
                ], isEmpty);
              },
            );
          }
        }
      }
    }
  }
}
