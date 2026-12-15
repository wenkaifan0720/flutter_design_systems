// DesignWordBreakCheck and DesignClipCheck: no word broken across two lines,
// and no control or line of words cut by a clip round it.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

// The Flutter SDK's Roboto, so words are drawn in a typeface, not the test's
// boxes.
Future<void> _loadRoboto() async {
  final root =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable)
          .parent
          .parent
          .parent
          .parent
          .parent
          .parent
          .path;
  final font = File(
    '$root/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf',
  );
  await (FontLoader('Roboto')
        ..addFont(Future.value(ByteData.sublistView(font.readAsBytesSync()))))
      .load();
}

const _ink = Color(0xFF16181D);
const _fill = Color(0xFFDDE4F5);
const _style = TextStyle(fontFamily: 'Roboto', fontSize: 14, color: _ink);

final _key = GlobalKey();

Future<void> _pump(WidgetTester tester, Widget body) async {
  tester.view.physicalSize = const Size(800, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFF7F7F5),
        child: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: KeyedSubtree(key: _key, child: body),
          ),
        ),
      ),
    ),
  );
}

List<String> _broken() =>
    const DesignWordBreakCheck(label: 'Fixture')
        .check(_key.currentContext!)
        .problems;

List<String> _cut() =>
    const DesignClipCheck(label: 'Fixture')
        .check(_key.currentContext!)
        .problems;

// A button: [label] on a face [width] wide (null: its words' own), 40 high.
Widget _button(String label, {double? width, Widget? child}) => Semantics(
  button: true,
  label: label,
  child: GestureDetector(
    onTap: () {},
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: _fill,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SizedBox(
        width: width,
        height: 40,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Center(
            widthFactor: 1,
            child: child ?? Text(label, style: _style, maxLines: 1),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  setUpAll(_loadRoboto);

  group('a word broken across lines', () {
    testWidgets('a word wider than its box is named with where it breaks', (
      tester,
    ) async {
      await _pump(
        tester,
        const SizedBox(width: 48, child: Text('Groceries', style: _style)),
      );
      expect(
        _broken(),
        equals([
          matches(
            RegExp(
              r'^the words "Groceries": "Groceries" is broken across two '
              r'lines as "\w+" and "\w+" \(it needs [0-9.]+ px, its box is 48\)$',
            ),
          ),
        ]),
      );
    });

    testWidgets('words that wrap between words, at a hyphen, or that keep to '
        'one line are not', (tester) async {
      await _pump(
        tester,
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 90,
              child: Text('Spending this month', style: _style),
            ),
            SizedBox(width: 60, child: Text('well-known', style: _style)),
            SizedBox(
              width: 48,
              child: Text(
                'Groceries',
                style: _style,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
      expect(_broken(), isEmpty);
    });

    testWidgets('what is not painted is not read', (tester) async {
      await _pump(
        tester,
        const Offstage(
          child: SizedBox(width: 48, child: Text('Groceries', style: _style)),
        ),
      );
      expect(_broken(), isEmpty);
    });
  });

  group('nothing cut', () {
    // Seven day buttons 48 wide side by side in a room [room] wide that
    // clips them.
    Widget week(double room) => ClipRect(
      child: SizedBox(
        width: room,
        height: 40,
        child: OverflowBox(
          alignment: Alignment.centerLeft,
          minWidth: 0,
          maxWidth: double.infinity,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final d in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'])
                _button(d, width: 48, child: Text(d, style: _style)),
            ],
          ),
        ),
      ),
    );

    testWidgets('a control a clip cuts is named; one wholly past it is '
        'hidden, not cut', (tester) async {
      // 320 shows six whole days and 32 of Sunday... 6 x 48 = 288, Sunday
      // from 288 to 336: 32 of its 48 show.
      await _pump(tester, week(320));
      expect(
        _cut(),
        equals([
          'a button "Sun" is cut at its right by 16 px: 32 of its 48 px '
              'across show',
        ]),
      );
      // 288: Sunday wholly past the clip, hidden.
      await _pump(tester, week(288));
      expect(_cut(), isEmpty);
      await _pump(tester, week(336));
      expect(_cut(), isEmpty);
    });

    testWidgets('what scrolls is not cut: the rest shows when scrolled', (
      tester,
    ) async {
      await _pump(
        tester,
        SizedBox(
          width: 320,
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final d in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'])
                _button(d, width: 48, child: Text(d, style: _style)),
            ],
          ),
        ),
      );
      expect(_cut(), isEmpty);
    });

    testWidgets('words past the end of a box that clips them are cut; an '
        'ellipsis shortens them, and is not read', (tester) async {
      await _pump(
        tester,
        const SizedBox(
          width: 60,
          child: Text(
            'Saturday morning',
            style: _style,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
          ),
        ),
      );
      expect(
        _cut(),
        equals([
          matches(
            RegExp(
              r'^the words "Saturday morning" are cut at their right by '
              r'[0-9.]+ px: 60 of their [0-9.]+ px across show$',
            ),
          ),
        ]),
      );
      await _pump(
        tester,
        const SizedBox(
          width: 60,
          child: Text(
            'Saturday morning',
            style: _style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
      expect(_cut(), isEmpty);
      // Run past their last line with no ellipsis: cut short there.
      await _pump(
        tester,
        const SizedBox(
          width: 60,
          child: Text(
            'Saturday morning and evening',
            style: _style,
            maxLines: 2,
            overflow: TextOverflow.clip,
          ),
        ),
      );
      expect(
        _cut(),
        equals([
          'the words "Saturday morning and ev…" run past their last line '
              'and are cut short there',
        ]),
      );
    });

    testWidgets("a wrapped line's trailing space is no cut: left-to-right "
        'words in a right-to-left paragraph at 2x text', (tester) async {
      // Each line that wraps keeps the space it broke at, set past the
      // paragraph's start edge (its right), where nothing is drawn.
      for (final width in [150.0, 190.0, 230.0]) {
        await _pump(
          tester,
          Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              width: width,
              child: const Text(
                'Order the quiet room for tonight before noon',
                style: _style,
                textScaler: TextScaler.linear(2),
              ),
            ),
          ),
        );
        expect(_cut(), isEmpty, reason: 'at $width px');
      }
      // Words that do run past the box in that paragraph are still cut.
      await _pump(
        tester,
        const Directionality(
          textDirection: TextDirection.rtl,
          child: SizedBox(
            width: 60,
            child: Text(
              'Wednesday',
              style: _style,
              softWrap: false,
              textScaler: TextScaler.linear(2),
            ),
          ),
        ),
      );
      expect(_cut(), [startsWith('the words "Wednesday" are cut at their ')]);
    });

    // [words] spaced [spacing] apart in a [direction] paragraph of its own
    // width, seen through a clip [clip] px wide from its left (null: only its
    // own box).
    Widget spaced(
      String words,
      double spacing,
      TextDirection direction, {
      double? clip,
      TextScaler textScaler = TextScaler.noScaling,
    }) {
      final line = Text(
        words,
        style: _style.copyWith(letterSpacing: spacing),
        textScaler: textScaler,
      );
      return Directionality(
        textDirection: direction,
        child: clip == null
            ? line
            : ClipRect(
                child: SizedBox(
                  width: clip,
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    minWidth: 0,
                    maxWidth: double.infinity,
                    child: line,
                  ),
                ),
              ),
      );
    }

    // Where the line's glyphs end, from its left: its last box's end, short
    // of the [spacing] that follows its last glyph. Where the line stands in
    // its paragraph is the engine's: half its spacing to the right of the
    // paragraph's start, or none, by its direction and how it is laid out.
    double glyphsEnd(WidgetTester tester, double spacing) {
      final p = tester.renderObject<RenderParagraph>(find.byType(RichText));
      final length = p.text.toPlainText().length;
      return p
              .getBoxesForSelection(
                TextSelection(baseOffset: 0, extentOffset: length),
              )
              .map((b) => b.right)
              .reduce(math.max) -
          spacing;
    }

    double width(WidgetTester tester) =>
        tester.renderObject<RenderParagraph>(find.byType(RichText)).size.width;

    testWidgets("a line's letter spacing past its last glyph is no cut, left "
        'to right and right to left', (tester) async {
      // A glyph's letter spacing follows it on its right, and a left-to-right
      // paragraph sets its line half its spacing to the right: its last box
      // ends 1.1 px past the paragraph, where nothing is drawn (the check
      // read "the words \"Hello\" are cut at their right by 1.1 px").
      for (final direction in TextDirection.values) {
        for (final words in ['Hello', 'Hello there', 'שלום עולם']) {
          for (final scale in [1.0, 2.0]) {
            await _pump(
              tester,
              spaced(
                words,
                2.2,
                direction,
                textScaler: TextScaler.linear(scale),
              ),
            );
            expect(_cut(), isEmpty, reason: '"$words", $direction, ${scale}x');
          }
        }
        // Spacing on the last word only.
        await _pump(
          tester,
          Directionality(
            textDirection: direction,
            child: const Text.rich(
              TextSpan(
                text: 'Hello ',
                style: _style,
                children: [
                  TextSpan(text: 'THERE', style: TextStyle(letterSpacing: 4)),
                ],
              ),
            ),
          ),
        );
        expect(_cut(), isEmpty, reason: 'spaced last word, $direction');
        // A clip at the last glyph's end, inside the paragraph, takes only
        // the spacing after it: it cuts nothing.
        await _pump(tester, spaced('Hello', 10, direction, clip: 300));
        final end = glyphsEnd(tester, 10);
        expect(end, lessThan(width(tester)), reason: '$direction');
        await _pump(tester, spaced('Hello', 10, direction, clip: end));
        expect(_cut(), isEmpty, reason: 'clipped at the glyphs, $direction');
      }
    });

    testWidgets('a letter-spaced last glyph a clip cuts is still named, left '
        'to right and right to left', (tester) async {
      for (final direction in TextDirection.values) {
        // A clip 1.5 px into the last glyph, past its 10 px of spacing.
        await _pump(tester, spaced('Hello', 10, direction, clip: 300));
        final end = glyphsEnd(tester, 10);
        await _pump(tester, spaced('Hello', 10, direction, clip: end - 1.5));
        expect(
          _cut(),
          equals([
            matches(
              RegExp(
                r'^the words "Hello" are cut at their right by 1\.5 px: '
                r'[0-9.]+ of their [0-9.]+ px across show$',
              ),
            ),
          ]),
          reason: '$direction',
        );
      }
      // Too narrow a box cuts a spaced line, in either direction.
      for (final direction in TextDirection.values) {
        await _pump(
          tester,
          Directionality(
            textDirection: direction,
            child: SizedBox(
              width: 40,
              child: Text(
                'שלום עולם',
                style: _style.copyWith(letterSpacing: 2.2),
                softWrap: false,
              ),
            ),
          ),
        );
        expect(_cut(), [
          startsWith('the words "שלום עולם" are cut at their '),
        ], reason: '$direction');
      }
    });

    testWidgets("a line's leading clipped off a tight pill is no cut", (
      tester,
    ) async {
      // A 16 px pill clips a 14 px line whose box is 16.4 high.
      await _pump(
        tester,
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: const SizedBox(
            height: 15,
            child: ColoredBox(
              color: _fill,
              child: Text('New', style: _style),
            ),
          ),
        ),
      );
      expect(_cut(), isEmpty);
    });
  });
}
