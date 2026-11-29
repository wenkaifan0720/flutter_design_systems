// The laws the M1 reviews found broken, each pinned: focus lives inside a
// small control's face and never rings it; at 200% text no words are cut
// short; a slider is 40 dp tall to a finger and a screen reader; the words
// of a part that is off read at 4.5:1 in every palette; in a right-to-left
// page a count stays with its words; and on Books one state drives the
// list, the chosen row, the open book and every action.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:sketch_ui/sketch_parts.dart' show SketchPickerBox;
import 'package:sketch_ui/sketch_ui.dart';

import '../example/lib/everyday_screens.dart';
import '../example/lib/kit_gallery/shelf/data.dart' show shelfBooks;

Future<void> _loadFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;
  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final family = entry['family'] as String;
    final loader = FontLoader(
      family.startsWith('packages/') ? family : sketchRegisteredFamily(family),
    );
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

Widget _screen(
  String id, {
  TextDirection direction = TextDirection.ltr,
  Locale? locale,
}) => everydayScreens
    .firstWhere((s) => s.id == id)
    .app(Brightness.light, direction, locale: locale);

void _size(WidgetTester tester, double width, {double? textScale}) {
  tester.view.physicalSize = Size(width, width < 600 ? 844 : 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  if (textScale != null) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
}

/// Every run of words cut short: lines lost, or an ellipsis.
List<String> _cut(WidgetTester tester) => [
  for (final p in tester.allRenderObjects.whereType<RenderParagraph>())
    if (p.attached && p.hasSize && p.firstChild == null)
      if (p.didExceedMaxLines)
        '"${p.text.toPlainText()}": ends in an ellipsis'
      else if (p.getDryLayout(BoxConstraints(maxWidth: p.size.width))
          case final natural when p.size.height + 0.5 < natural.height)
        '"${p.text.toPlainText()}": ${p.size.height} of ${natural.height}',
];

double _luminance(Color c) {
  double l(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * l(c.r) + 0.7152 * l(c.g) + 0.0722 * l(c.b);
}

double _contrast(Color a, Color b) {
  final x = _luminance(a), y = _luminance(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

final _shot = GlobalKey();

void _none() {}

Widget _part(SketchThemeData theme, Widget child, {Locale? locale}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        RawWidgetsLocalizations.delegate,
        _MaterialWords(),
        _CupertinoWords(),
        DefaultWidgetsLocalizations.delegate,
      ],
      builder: (context, page) => SketchTheme(data: theme, child: page!),
      home: ColoredBox(
        color: theme.colors.paper,
        child: Center(
          child: RepaintBoundary(key: _shot, child: child),
        ),
      ),
    );

Future<(ByteData, Size)> _pixels(WidgetTester tester) async {
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  final image = (await tester.runAsync(() => box.toImage()))!;
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final size = Size(image.width.toDouble(), image.height.toDouble());
  image.dispose();
  return (bytes, size);
}

/// The points of [size] where [a] and [b] differ.
List<Offset> _changed(ByteData a, ByteData b, Size size) {
  final out = <Offset>[];
  for (var y = 0; y < size.height; y++) {
    for (var x = 0; x < size.width; x++) {
      final i = (y * size.width.toInt() + x) * 4;
      var d = 0;
      for (var k = 0; k < 4; k++) {
        d = math.max(d, (a.getUint8(i + k) - b.getUint8(i + k)).abs());
      }
      if (d > 8) out.add(Offset(x + 0.5, y + 0.5));
    }
  }
  return out;
}

/// The points of [area] whose colour is within [tolerance] of [color].
List<Offset> _near(
  ByteData px,
  Size size,
  Rect area,
  Color color, {
  int tolerance = 56,
}) {
  final want = [color.r, color.g, color.b].map((v) => (v * 255).round());
  final w = size.width.toInt();
  final out = <Offset>[];
  for (var y = area.top.floor(); y < area.bottom.ceil(); y++) {
    for (var x = area.left.floor(); x < area.right.ceil(); x++) {
      final i = (y * w + x) * 4;
      var d = 0;
      var k = 0;
      for (final v in want) {
        d = math.max(d, (px.getUint8(i + k) - v).abs());
        k++;
      }
      if (d <= tolerance) out.add(Offset(x + 0.5, y + 0.5));
    }
  }
  return out;
}

/// A glyph drawn in [ink] inside [area] stays itself under focus: its
/// pixels keep their ink, and the pixels round it (not its own soft edge)
/// take none of it, so no focus mark in [ink] runs into it.
void _legible(
  ByteData rest,
  ByteData focused,
  Size size,
  Rect area,
  Color ink,
  String what,
) {
  final glyph = _near(rest, size, area, ink);
  expect(glyph.length, greaterThan(12), reason: '$what shows');
  final own = {for (final p in glyph) p};
  final edge = {
    for (final p in _near(rest, size, area.inflate(2), ink, tolerance: 160)) p,
  };
  final round = <Offset>{
    for (final p in glyph)
      for (final dx in const [-1.0, 0.0, 1.0])
        for (final dy in const [-1.0, 0.0, 1.0])
          if (!own.contains(p + Offset(dx, dy)) &&
              !edge.contains(p + Offset(dx, dy)))
            p + Offset(dx, dy),
  };
  final kept = {for (final p in _near(focused, size, area, ink)) p};
  final still = glyph.where(kept.contains).length / glyph.length;
  expect(still, greaterThan(0.9), reason: '$what keeps its ink');
  final inked = {for (final p in _near(focused, size, area.inflate(2), ink)) p};
  final touching = round.where(inked.contains).length;
  expect(
    touching / math.max(1, round.length),
    lessThan(0.04),
    reason: '$touching of ${round.length} pixels round $what take its ink',
  );
}

// Material's few words in English for any locale, as Shelf's are.
class _MaterialWords extends LocalizationsDelegate<MaterialLocalizations> {
  const _MaterialWords();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      DefaultMaterialLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_MaterialWords old) => false;
}

// Cupertino's few words in English for any locale, as Material's.
class _CupertinoWords extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CupertinoWords();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_CupertinoWords old) => false;
}

void main() {
  setUpAll(_loadFonts);

  group('focus lives inside a small control, never round it', () {
    // Each control alone, its face where it stands in its box: what focus
    // changes must show and stay inside that face.
    final cases = <String, (Widget, Rect Function(Size box))>{
      'checkbox': (
        SketchCheckbox(value: false, onChanged: (_) {}, semanticLabel: 'Lent'),
        (box) => Rect.fromCenter(
          center: box.center(Offset.zero),
          width: 20,
          height: 20,
        ),
      ),
      'switch': (
        SketchSwitch(value: false, onChanged: (_) {}, semanticLabel: 'Remind'),
        (box) => Rect.fromCenter(
          center: box.center(Offset.zero),
          width: 50,
          height: 28,
        ),
      ),
      'slider thumb': (
        SizedBox(
          width: 240,
          child: SketchSlider(
            value: 0,
            onChanged: (_) {},
            semanticLabel: 'Goal',
          ),
        ),
        (box) => Rect.fromCircle(center: Offset(20, box.height / 2), radius: 9),
      ),
    };
    // Under every preset of the effects: the hatch, flat or sparse, still
    // shows focus inside the face.
    for (final MapEntry(key: name, value: (part, face)) in cases.entries) {
      for (final MapEntry(key: preset, value: effects)
          in SketchEffects.presets.entries) {
        testWidgets('$name, $preset', (tester) async {
          _size(tester, 400);
          await tester.pumpWidget(
            _part(SketchThemeData.light().copyWith(effects: effects), part),
          );
          await tester.pumpAndSettle();
          final (rest, size) = await _pixels(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
          final (focused, _) = await _pixels(tester);
          final changed = _changed(rest, focused, size);
          final inside = face(size).inflate(1.5);
          expect(changed.length, greaterThan(12), reason: 'focus shows');
          final outside = changed.where((p) => !inside.contains(p)).toList();
          expect(
            outside,
            isEmpty,
            reason: '${outside.length} pixels changed outside the face',
          );
        });
      }
    }

    testWidgets('a radio face', (tester) async {
      _size(tester, 400);
      Future<(ByteData, Size)> shoot(Set<WidgetState> states) async {
        await tester.pumpWidget(
          _part(SketchThemeData.light(), SketchRadioFace(states: states)),
        );
        await tester.pumpAndSettle();
        return _pixels(tester);
      }

      final (rest, size) = await shoot(const {});
      final (focused, _) = await shoot(const {WidgetState.focused});
      final changed = _changed(rest, focused, size);
      final inside = Rect.fromCenter(
        center: size.center(Offset.zero),
        width: 20,
        height: 20,
      ).inflate(1.5);
      expect(changed.length, greaterThan(12), reason: 'focus shows');
      final outside = changed.where((p) => !inside.contains(p)).toList();
      expect(
        outside,
        isEmpty,
        reason: '${outside.length} pixels changed outside the face',
      );
    });
  });

  group('a glyph stays legible under the keyboard focus', () {
    // A ticked box, a chosen radio and a chosen glyph key keep their glyph
    // clear of the focus mark: the tick and the dot stand on a halo of
    // their face's fill over the hatch, the glyph key's zigzag runs under
    // the glyph, never through it.
    for (final night in [false, true]) {
      final when = night ? 'by night' : 'by day';
      SketchThemeData theme() =>
          night ? SketchThemeData.dark() : SketchThemeData.light();

      testWidgets('a ticked box, $when', (tester) async {
        _size(tester, 400);
        final c = theme().colors;
        await tester.pumpWidget(
          _part(
            theme(),
            SketchCheckbox(
              value: true,
              onChanged: (_) {},
              semanticLabel: 'Lent',
            ),
          ),
        );
        await tester.pumpAndSettle();
        final (rest, size) = await _pixels(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final (focused, _) = await _pixels(tester);
        expect(
          _changed(rest, focused, size).length,
          greaterThan(12),
          reason: 'focus shows',
        );
        final face = Rect.fromCenter(
          center: size.center(Offset.zero),
          width: 20,
          height: 20,
        ).deflate(3);
        _legible(rest, focused, size, face, c.onAccent, 'the tick');
      });

      testWidgets('a chosen radio, $when', (tester) async {
        _size(tester, 400);
        final c = theme().colors;
        Future<(ByteData, Size)> shoot(Set<WidgetState> states) async {
          await tester.pumpWidget(
            _part(theme(), SketchRadioFace(states: states)),
          );
          await tester.pumpAndSettle();
          return _pixels(tester);
        }

        final (rest, size) = await shoot(const {WidgetState.selected});
        final (focused, _) = await shoot(const {
          WidgetState.selected,
          WidgetState.focused,
        });
        expect(
          _changed(rest, focused, size).length,
          greaterThan(12),
          reason: 'focus shows',
        );
        final dot = Rect.fromCenter(
          center: size.center(Offset.zero),
          width: 12,
          height: 12,
        );
        _legible(rest, focused, size, dot, c.accent, 'the dot');
      });

      testWidgets('a chosen glyph key, $when', (tester) async {
        _size(tester, 400);
        final c = theme().colors;
        await tester.pumpWidget(
          _part(
            theme(),
            const SketchIconButton(
              icon: Icon(LucideIcons.star),
              semanticLabel: 'Starred',
              selected: true,
              onPressed: _none,
            ),
          ),
        );
        await tester.pumpAndSettle();
        final (rest, size) = await _pixels(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final (focused, _) = await _pixels(tester);
        final mark = _changed(rest, focused, size);
        expect(mark.length, greaterThan(12), reason: 'focus shows');
        final glyph = _near(
          rest,
          size,
          Rect.fromCenter(
            center: size.center(Offset.zero),
            width: 22,
            height: 22,
          ),
          c.accent,
        );
        expect(glyph.length, greaterThan(20), reason: 'the glyph shows');
        var closest = double.infinity;
        for (final p in mark) {
          for (final g in glyph) {
            closest = math.min(closest, (p - g).distance);
          }
        }
        expect(
          closest,
          greaterThanOrEqualTo(2),
          reason:
              'the zigzag runs within ${closest.toStringAsFixed(1)} px '
              'of the glyph',
        );
        // And clear of the face's own line: a mark that runs into the
        // circle reads as part of it.
        final centre = size.center(Offset.zero);
        final widest = mark.map((p) => (p - centre).distance).reduce(math.max);
        expect(
          widest,
          lessThanOrEqualTo(17.5),
          reason:
              'the zigzag reaches ${widest.toStringAsFixed(1)} px from '
              'the centre of a face 20 px round',
        );
      });
    }
  });

  // Words keep their ink under the focus zigzag: it runs under them and
  // breaks where a letter dips through it (an Arabic letter's dots, the
  // hamza under its alif, a y's tail), as a printed underline skips a
  // descender; a row's zigzag runs under its last line, clear of the words
  // above it.
  group('words keep their ink under the focus zigzag', () {
    final cases = <String, (TextDirection, Widget, List<String>)>{
      'an Arabic chip': (
        TextDirection.rtl,
        SketchChip(label: 'ورقي', selected: false, onSelected: (_) {}),
        ['ورقي'],
      ),
      'an Arabic key': (
        TextDirection.rtl,
        const SketchButton(onPressed: _none, child: Text('إعارة')),
        ['إعارة'],
      ),
      'a chip with tails': (
        TextDirection.ltr,
        SketchChip(label: 'Gray days', selected: false, onSelected: (_) {}),
        ['Gray days'],
      ),
      'a row with a subtitle': (
        TextDirection.ltr,
        const SizedBox(
          width: 320,
          child: SketchListTile(
            title: Text('Sort books by'),
            subtitle: Text('Title'),
            onTap: _none,
          ),
        ),
        ['Sort books by', 'Title'],
      ),
    };
    for (final MapEntry(key: what, value: (direction, part, words))
        in cases.entries) {
      testWidgets(what, (tester) async {
        _size(tester, 400);
        await tester.pumpWidget(
          _part(
            SketchThemeData.light(),
            Directionality(textDirection: direction, child: part),
          ),
        );
        await tester.pumpAndSettle();
        final (rest, size) = await _pixels(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final (focused, _) = await _pixels(tester);
        final mark = _changed(rest, focused, size);
        expect(mark.length, greaterThan(12), reason: 'focus shows');
        for (final word in words) {
          final ink = tester
              .renderObject<RenderParagraph>(find.text(word))
              .text
              .style!
              .color!;
          final box = tester
              .getRect(find.text(word))
              .shift(-tester.getTopLeft(find.byKey(_shot)));
          // An Arabic letter reaches half its line under the line's box.
          final area = Rect.fromLTRB(
            box.left - 2,
            box.top - 2,
            box.right + 2,
            box.bottom + box.height / 2,
          ).intersect(Offset.zero & size);
          final glyph = _near(rest, size, area, ink);
          expect(glyph.length, greaterThan(20), reason: '"$word" shows');
          var closest = double.infinity;
          for (final m in mark) {
            for (final g in glyph) {
              closest = math.min(closest, (m - g).distance);
            }
          }
          expect(
            closest,
            greaterThanOrEqualTo(1.5),
            reason:
                'the zigzag runs within ${closest.toStringAsFixed(1)} px '
                'of "$word"',
          );
        }
        if (words.length > 1) {
          // Under lines of words, the zigzag is as wide as the last line.
          final last = tester
              .getRect(find.text(words.last))
              .shift(-tester.getTopLeft(find.byKey(_shot)));
          final reach = math.max(last.width, 12.0) + 2;
          final under = [
            for (final m in mark)
              if (m.dy > last.bottom) m,
          ];
          expect(under, isNotEmpty, reason: 'a zigzag under "${words.last}"');
          final past = under.where(
            (m) => direction == TextDirection.ltr
                ? m.dx > last.left + reach
                : m.dx < last.right - reach,
          );
          expect(
            past,
            isEmpty,
            reason: '${past.length} zigzag pixels past "${words.last}"',
          );
        }
      });
    }
  });

  // One day is written one way: the book's chip and a date field both
  // write it as ui_core's formatMediumDate does, in the app's locale.
  for (final direction in TextDirection.values) {
    final locale = Locale(direction == TextDirection.rtl ? 'ar' : 'en');
    testWidgets('a day reads the same on the book page and in a date field, '
        '${locale.languageCode}', (tester) async {
      _size(tester, 390);
      await tester.pumpWidget(_screen('book', direction: direction));
      await tester.pumpAndSettle();
      final tags = [
        for (final t in tester.widgetList<SketchTag>(find.byType(SketchTag)))
          t.label,
      ];
      await tester.pumpWidget(
        _part(
          SketchThemeData.light(),
          SizedBox(
            width: 320,
            child: SketchDatePicker(
              labelText: 'Started on',
              value: shelfBooks.first.started,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
              onChanged: (_) {},
            ),
          ),
          locale: locale,
        ),
      );
      await tester.pumpAndSettle();
      final field = tester
          .widget<SketchPickerBox>(find.byType(SketchPickerBox))
          .text;
      expect(field, isNotNull);
      expect(
        tags.where((t) => t.contains(field!)),
        hasLength(1),
        reason: 'no chip of $tags writes the day as the field does: $field',
      );
    });
  }

  // Neither hand draws Arabic: every style falls back to the bundled Noto
  // Sans Arabic, so an Arabic word is set in it, never in boxes or in the
  // platform's face of the moment.
  testWidgets('an Arabic word is set in Noto Sans Arabic in every style', (
    tester,
  ) async {
    // One word: a space is the hand's own glyph, not Noto's.
    const word = 'الإعدادات';
    double width(TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: word, style: style),
        textDirection: TextDirection.rtl,
      )..layout();
      final w = painter.width;
      painter.dispose();
      return w;
    }

    final t = SketchThemeData.light().textTheme;
    for (final (name, style) in [
      ('display', t.display),
      ('title', t.title),
      ('label', t.label),
      ('body', t.body),
      ('bodySmall', t.bodySmall),
      ('figure', t.figure),
    ]) {
      final arabic = TextStyle(
        fontFamily: sketchRegisteredFamily(sketchArabicFamily),
        fontSize: style.fontSize,
        fontWeight: style.fontWeight,
        letterSpacing: style.letterSpacing,
      );
      // The test's own face draws every letter as a box: Noto's Arabic
      // is narrower, so this law cannot pass on boxes.
      final boxes = TextStyle(
        fontFamily: 'FlutterTest',
        fontSize: style.fontSize,
        letterSpacing: style.letterSpacing,
      );
      expect(
        (width(arabic) - width(boxes)).abs(),
        greaterThan(4),
        reason: 'Noto Sans Arabic is not loaded',
      );
      expect(
        width(style),
        closeTo(width(arabic), 0.5),
        reason: '$name sets Arabic in another face',
      );
    }
  });

  // The example's figures come from one log, so its Overview and its
  // reading log never disagree: the week's pages, today's minutes, the
  // minutes still to read and the streak.
  testWidgets('the Overview and the reading log tell the same numbers', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_screen('progress'));
    await tester.pumpAndSettle();
    final bars = tester.widget<SketchBarChart>(find.byType(SketchBarChart));
    final week = bars.series.single.points
        .fold<double>(0, (sum, p) => sum + (p.y ?? 0))
        .round();
    final meter = tester.widget<SketchMeter>(find.byType(SketchMeter));
    final streak = tester
        .widget<SketchDescriptionList>(find.byType(SketchDescriptionList))
        .entries
        .firstWhere((e) => e.term == 'Reading streak')
        .description;
    expect(bars.semanticSummary, startsWith('$week pages this week'));

    // A fresh app, not the log's with its page popped.
    await tester.pumpWidget(
      KeyedSubtree(key: const Key('overview'), child: _screen('overview')),
    );
    await tester.pumpAndSettle();
    final stats = {
      for (final s in tester.widgetList<SketchStat>(find.byType(SketchStat)))
        s.label: s.value,
    };
    expect(stats['Pages this week'], '$week');
    expect(stats['Reading streak'], streak);
    final words = [
      for (final t in tester.widgetList<Text>(find.byType(Text))) ?t.data,
    ];
    expect(words, contains(meter.valueText));
    final left = (meter.max - meter.value).round();
    expect(
      words.where((t) => t.contains('$left minutes left')),
      hasLength(1),
      reason: 'the greeting tells another day than the log: $words',
    );
  });

  group('effects never break a law', () {
    // A wobble under the least draws at the least: the line never goes a
    // ruler's, so the look stays the look whatever an app sets.
    testWidgets('a line wobbles at least the least', (tester) async {
      _size(tester, 400);
      Future<(ByteData, Size)> shoot(SketchEffects effects) async {
        await tester.pumpWidget(
          _part(
            SketchThemeData.light().copyWith(effects: effects),
            const SizedBox(
              width: 240,
              height: 120,
              child: SketchCard(child: SizedBox.expand()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return _pixels(tester);
      }

      final (least, size) = await shoot(
        SketchEffects.plain.copyWith(wobble: SketchEffects.leastWobble),
      );
      final (none, _) = await shoot(SketchEffects.plain.copyWith(wobble: 0));
      final (below, _) = await shoot(SketchEffects.plain.copyWith(wobble: -3));
      final (full, _) = await shoot(SketchEffects.plain.copyWith(wobble: 1));
      expect(_changed(least, none, size), isEmpty, reason: 'wobble 0');
      expect(_changed(least, below, size), isEmpty, reason: 'wobble -3');
      expect(_changed(least, full, size), isNotEmpty, reason: 'wobble 1');
    });

    // Knobs past their ends hold to them: the line and its overshoot stay
    // inside the part's box, where the look's laws were measured.
    testWidgets('knobs past their ends draw as their ends', (tester) async {
      _size(tester, 400);
      Future<(ByteData, Size)> shoot(SketchEffects effects) async {
        await tester.pumpWidget(
          _part(
            SketchThemeData.light().copyWith(effects: effects),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SketchButton(onPressed: _none, child: Text('Shelve')),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 300,
                    child: SketchTabBar<String>(
                      tabs: const [
                        SketchSegment(value: 'notes', label: 'Notes'),
                        SketchSegment(value: 'quotes', label: 'Quotes'),
                      ],
                      value: 'notes',
                      onChanged: (_) {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return _pixels(tester);
      }

      final (most, size) = await shoot(
        SketchEffects.full.copyWith(wobble: 1, overshoot: 1),
      );
      final (past, _) = await shoot(
        SketchEffects.full.copyWith(wobble: 9, overshoot: 9),
      );
      expect(_changed(most, past, size), isEmpty);
    });
  });

  // Words that outgrow the row stack its segments; none is laid past its
  // edge, where it would be cut off unseen.
  testWidgets('at 200% a segmented row keeps every segment inside it', (
    tester,
  ) async {
    _size(tester, 390, textScale: 2);
    const labels = ['Comfortable', 'Standard', 'Compact'];
    await tester.pumpWidget(
      _part(
        SketchThemeData.light(),
        SizedBox(
          width: 358,
          child: SketchSegmentedButton<String>(
            segments: [
              for (final l in labels) SketchSegment(value: l, label: l),
            ],
            selected: const {'Standard'},
            onSelectionChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final row = tester.getRect(find.byType(SketchSegmentedButton<String>));
    for (final l in labels) {
      // Laid narrower than its longest word, a segment's label is cut.
      final label = tester.renderObject<RenderParagraph>(find.text(l));
      expect(
        label.size.width,
        greaterThanOrEqualTo(label.getMinIntrinsicWidth(double.infinity) - 0.5),
        reason: '$l is cut',
      );
      final words = tester.getRect(find.text(l));
      expect(
        row.inflate(0.5).contains(words.topLeft) &&
            row.inflate(0.5).contains(words.bottomRight),
        isTrue,
        reason: '$l at $words, the row at $row',
      );
    }
  });

  // At twice the text the axes' words grow with it: the day names under a
  // bar chart stand about twice as tall, and the plot makes room for them.
  testWidgets("at 200% a chart's axis words grow with the text", (
    tester,
  ) async {
    Future<int> labelRows(double scale) async {
      _size(tester, 390, textScale: scale);
      await tester.pumpWidget(
        _part(
          SketchThemeData.light(),
          const SizedBox(
            width: 358,
            child: SketchBarChart(
              semanticLabel: 'Pages a day',
              categories: ['Mon', 'Tue', 'Wed'],
              series: [
                SketchChartSeries(
                  label: 'Pages',
                  points: [
                    SketchChartPoint(0, 12),
                    SketchChartPoint(1, 30),
                    SketchChartPoint(2, 18),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final (bytes, size) = await _pixels(tester);
      final width = size.width.toInt();
      bool inked(int y) {
        for (var x = 0; x < width; x++) {
          if (bytes.getUint8((y * width + x) * 4 + 3) > 60) return true;
        }
        return false;
      }

      // The day names are the lowest ink: count their rows up from it.
      var y = size.height.toInt() - 1;
      while (y > 0 && !inked(y)) {
        y--;
      }
      var rows = 0;
      while (y > 0 && inked(y)) {
        rows++;
        y--;
      }
      return rows;
    }

    final one = await labelRows(1);
    final two = await labelRows(2);
    expect(
      two,
      greaterThanOrEqualTo(one * 1.6),
      reason: '$one rows at 100%, $two at 200%',
    );
  });

  // A chosen row's tint shows on every paper, by night too, where a
  // darkening wash would vanish into the dark surface.
  for (final name in SketchThemeData.presets) {
    for (final b in Brightness.values) {
      testWidgets('a chosen row stands out in $name by ${b.name}', (
        tester,
      ) async {
        final theme = SketchThemeData.preset(name, b);
        await tester.pumpWidget(
          _part(
            theme,
            const SizedBox(
              width: 358,
              child: SketchListTile(title: Text('Middlemarch'), selected: true),
            ),
          ),
        );
        final tint = tester
            .widget<ColoredBox>(
              find
                  .ancestor(
                    of: find.text('Middlemarch'),
                    matching: find.byType(ColoredBox),
                  )
                  .first,
            )
            .color;
        final under = theme.colors.surface;
        expect(
          _contrast(Color.alphaBlend(tint, under), under),
          greaterThanOrEqualTo(1.15),
          reason: '$name by ${b.name}: the tint $tint over $under',
        );
      });
    }
  }

  // At twice the text a key's face grows round its words: they keep 4 px
  // from its top and its foot (the face-inset law).
  testWidgets('at 200% words keep 4 px inside their face', (tester) async {
    _size(tester, 390, textScale: 2);
    await tester.pumpWidget(
      _part(
        SketchThemeData.light(),
        SizedBox(
          width: 358,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SketchButton(onPressed: _none, child: Text('Keep it')),
              SketchChip(label: 'Sepia', selected: true, onSelected: (_) {}),
              SketchSegmentedButton<String>(
                segments: const [
                  SketchSegment(value: 'a', label: 'Full'),
                  SketchSegment(value: 'b', label: 'Quiet'),
                ],
                selected: const {'a'},
                onSelectionChanged: (_) {},
              ),
              SketchTabBar<String>(
                tabs: const [
                  SketchSegment(value: 'n', label: 'Notes'),
                  SketchSegment(value: 'q', label: 'Quotes'),
                ],
                value: 'n',
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final words in ['Keep it', 'Sepia', 'Full', 'Quiet', 'Notes']) {
      final text = tester.getRect(find.text(words));
      final face = tester.getRect(
        find
            .ancestor(
              of: find.text(words),
              // The face: the box holding the part at its least height.
              matching: find.byWidgetPredicate(
                (w) => w is ConstrainedBox && w.constraints.minHeight >= 32,
              ),
            )
            .first,
      );
      expect(text.top - face.top, greaterThanOrEqualTo(4), reason: words);
      expect(face.bottom - text.bottom, greaterThanOrEqualTo(4), reason: words);
    }
  });

  group('200% text cuts no words', () {
    for (final id in const ['settings', 'books', 'add']) {
      testWidgets('$id at 390', (tester) async {
        _size(tester, 390, textScale: 2);
        await tester.pumpWidget(_screen(id));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(_cut(tester), isEmpty);
      });
    }
  });

  group('a slider is at least 40 dp tall to a finger and a screen reader', () {
    for (final density in const [
      SketchDensity.standard,
      SketchDensity.comfortable,
      SketchDensity.compact,
    ]) {
      testWidgets('density ${density.vertical}', (tester) async {
        _size(tester, 400);
        final semantics = tester.ensureSemantics();
        var value = 0.0;
        await tester.pumpWidget(
          _part(
            SketchThemeData.preset('blue', Brightness.light, density: density),
            StatefulBuilder(
              builder: (context, setState) => SizedBox(
                width: 240,
                child: SketchSlider(
                  value: value,
                  semanticLabel: 'Goal',
                  onChanged: (v) => setState(() => value = v),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final node = tester.getSemantics(find.bySemanticsLabel('Goal'));
        expect(node.rect.height, greaterThanOrEqualTo(40));
        final line = tester.getCenter(find.byType(SketchSlider));
        for (final dy in const [-19.5, 19.5]) {
          value = 0;
          await tester.pumpWidget(
            _part(
              SketchThemeData.preset(
                'blue',
                Brightness.light,
                density: density,
              ),
              StatefulBuilder(
                builder: (context, setState) => SizedBox(
                  width: 240,
                  child: SketchSlider(
                    value: value,
                    semanticLabel: 'Goal',
                    onChanged: (v) => setState(() => value = v),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tapAt(line + Offset(60, dy));
          await tester.pumpAndSettle();
          expect(value, greaterThan(0), reason: 'a tap $dy dp off the line');
        }
        semantics.dispose();
      });
    }
  });

  group("an off part's words read at 4.5:1", () {
    for (final palette in SketchThemeData.palettes) {
      for (final brightness in Brightness.values) {
        testWidgets('${palette.id} by ${brightness.name}', (tester) async {
          _size(tester, 400);
          final theme = SketchThemeData.preset(palette.id, brightness);
          await tester.pumpWidget(
            _part(
              theme,
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SketchButton(onPressed: null, child: Text('Plain off')),
                  const SketchButton.primary(
                    onPressed: null,
                    child: Text('Primary off'),
                  ),
                  const SketchButton.text(
                    onPressed: null,
                    child: Text('Words off'),
                  ),
                  const SketchChip(
                    label: 'Chip off',
                    selected: false,
                    onSelected: null,
                  ),
                  SketchSegmentedButton<int>(
                    expand: false,
                    segments: const [
                      SketchSegment(value: 0, label: 'Seg off'),
                      SketchSegment(value: 1, label: 'Other off'),
                    ],
                    selected: const {0},
                    onSelectionChanged: null,
                  ),
                  const SizedBox(
                    width: 300,
                    child: SketchListTile(
                      title: Text('Row off'),
                      enabled: false,
                    ),
                  ),
                ],
              ),
            ),
          );
          await tester.pumpAndSettle();
          final c = theme.colors;
          final low = <String>[];
          var seen = 0;
          for (final p
              in tester.allRenderObjects.whereType<RenderParagraph>()) {
            final words = p.text.toPlainText();
            if (!words.contains('off')) continue;
            seen++;
            final ink = p.text.style?.color;
            expect(ink, isNotNull, reason: words);
            for (final (name, under) in [
              ('disabledFill', c.disabledFill),
              ('paper', c.paper),
              ('surface', c.surface),
              ('sunk', c.sunk),
            ]) {
              final r = _contrast(ink!, under);
              if (r < 4.5) {
                low.add('"$words" on $name: ${r.toStringAsFixed(2)}');
              }
            }
          }
          expect(seen, greaterThanOrEqualTo(7));
          expect(low, isEmpty);
        });
      }
    }
  });

  group('right to left, a count stays with its words', () {
    // How far right the first [b] in [p] stands of the first [a].
    double gap(RenderParagraph p, String a, String b) {
      final text = p.text.toPlainText();
      Rect box(String s) {
        final at = text.indexOf(s);
        expect(at, isNonNegative, reason: '"$s" in "$text"');
        return p
            .getBoxesForSelection(
              TextSelection(baseOffset: at, extentOffset: at + s.length),
            )
            .first
            .toRect();
      }

      return box(b).left - box(a).left;
    }

    RenderParagraph paragraph(WidgetTester tester, String words) => tester
        .allRenderObjects
        .whereType<RenderParagraph>()
        .firstWhere((p) => p.text.toPlainText().contains(words));

    testWidgets('settings at 1440', (tester) async {
      _size(tester, 1440);
      await tester.pumpWidget(
        _screen(
          'settings',
          direction: TextDirection.rtl,
          locale: const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();
      // An English run inside a right-to-left page still reads left to
      // right: its number first, then its words.
      expect(
        gap(paragraph(tester, 'minutes'), '30', 'minutes'),
        greaterThan(0),
      );
      final foot = paragraph(tester, 'being read');
      expect(gap(foot, '7', 'books'), greaterThan(0));
      expect(gap(foot, '2', 'being'), greaterThan(0));
      expect(gap(foot, 'books', 'being'), greaterThan(0));
    });
  });

  group('a part that is off says so to a screen reader', () {
    for (final (name, part) in [
      ('key', const SketchButton(onPressed: null, child: Text('Save'))),
      (
        'main key',
        const SketchButton.primary(onPressed: null, child: Text('Save')),
      ),
      (
        'glyph key',
        const SketchIconButton(
          icon: Icon(Icons.star),
          semanticLabel: 'Save',
          onPressed: null,
        ),
      ),
    ]) {
      testWidgets(name, (tester) async {
        _size(tester, 400);
        final semantics = tester.ensureSemantics();
        await tester.pumpWidget(_part(SketchThemeData.light(), part));
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.bySemanticsLabel('Save')),
          isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
        );
        semantics.dispose();
      });
    }
  });

  group('Books: one state for the list, the chosen row, the open book', () {
    testWidgets('at 1440, Remove names the book chosen', (tester) async {
      _size(tester, 1440);
      await tester.pumpWidget(_screen('books'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Winter Kitchen').first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(SketchButton, 'Remove'));
      await tester.pumpAndSettle();
      expect(find.textContaining('“Winter Kitchen”'), findsOneWidget);
      expect(find.textContaining('“The Salt Orchard”'), findsNothing);
    });

    testWidgets('at 1440, a filter hiding the open book opens one it shows', (
      tester,
    ) async {
      _size(tester, 1440);
      await tester.pumpWidget(_screen('books'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Winter Kitchen').first);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(SketchChip, 'Finished'));
      await tester.pumpAndSettle();
      expect(find.text('Winter Kitchen'), findsNothing);
      expect(find.widgetWithText(SketchButton, 'Remove'), findsOneWidget);
    });

    testWidgets('at 390, a filter shows only what it keeps', (tester) async {
      _size(tester, 390);
      await tester.pumpWidget(_screen('books'));
      await tester.pumpAndSettle();
      expect(find.text('The Salt Orchard'), findsOneWidget);
      await tester.tap(find.widgetWithText(SketchChip, 'Finished'));
      await tester.pumpAndSettle();
      expect(find.text('The Salt Orchard'), findsNothing);
    });

    testWidgets('at 1440, Tab finishes the list before the open book', (
      tester,
    ) async {
      _size(tester, 1440);
      await tester.pumpWidget(_screen('books'));
      await tester.pumpAndSettle();
      // The panes start at the filters; the list's pane is the rows' column,
      // the open book's everything to its end. One whole round of Tab.
      final top = tester.getRect(find.widgetWithText(SketchChip, 'All')).top;
      final rows = tester.getRect(find.byType(SketchListGroup));
      final panes = <String>[];
      FocusNode? first;
      for (var i = 0; i < 80; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final node = FocusManager.instance.primaryFocus;
        if (node == null) continue;
        if (identical(node, first)) break;
        first ??= node;
        final at = node.rect;
        if (at.top < top - 4 || at.center.dx < rows.left - 32) continue;
        final pane = at.center.dx <= rows.right ? 'list' : 'book';
        if (panes.isEmpty || panes.last != pane) panes.add(pane);
      }
      expect(panes, const ['list', 'book']);
    });
  });
}
