// A value is never cut to another: a gauge's and a dial's reading, a segmented
// control's choices, a date and time field's value and a heatmap's picked cell
// show every word, on the lines they need, on a phone, a tablet and a desk, at
// 100% and 200% text, in both reading directions, and as the value changes while
// it is up. Words that belong together stand at one size, and a heatmap's
// column names keep one step and end inside it.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core/ui_core.dart';

/// A length of time in hours, as "15h 45m".
String _time(double hours) {
  final minutes = (hours * 60).round();
  final (h, m) = (minutes ~/ 60, minutes % 60);
  return m == 0 ? '${h}h' : '${h}h ${m}m';
}

class _TimeFormat extends RawChartValueFormat {
  const _TimeFormat();

  @override
  String format(
    double value,
    RawWidgetsLocalizations l, {
    int? fractionDigits,
  }) => _time(value);
}

/// A part that shows one of two values, short then long.
class _Host extends StatefulWidget {
  const _Host(this.part);

  final Widget Function(bool long) part;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  var _long = false;

  void grow() => setState(() => _long = true);

  @override
  Widget build(BuildContext context) => widget.part(_long);
}

/// Shows [part] on every page, makes its value the long one from inside and
/// expects [words] whole, then runs [also].
Future<void> _everywhere(
  WidgetTester tester,
  Widget Function(bool long) part,
  List<String> words, {
  double maxWidth = double.infinity,
  Future<void> Function(String at)? also,
}) async {
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.runAsync(pixelLoadFonts);
  for (final width in const [390.0, 820.0, 1440.0]) {
    for (final scale in const [1.0, 2.0]) {
      for (final direction in TextDirection.values) {
        final at = '${direction.name} ${scale}x at $width';
        tester.view.physicalSize = Size(width, 900);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        await tester.pumpWidget(
          PixelApp(
            key: UniqueKey(),
            builder: (context, page) =>
                Directionality(textDirection: direction, child: page!),
            home: Align(
              alignment: AlignmentDirectional.topStart,
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: _Host(part),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        tester.state<_HostState>(find.byType(_Host)).grow();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: at);
        for (final word in words) {
          _expectWhole(tester, word, at);
        }
        await also?.call(at);
      }
    }
  }
}

/// Expects the page to show [words] with none of them cut off or left out.
void _expectWhole(WidgetTester tester, String words, String at) {
  final finder = find.byWidgetPredicate(
    (w) => w is RichText && w.text.toPlainText() == words,
  );
  expect(finder, findsOneWidget, reason: '$at: "$words"');
  final paragraph = tester.renderObject<RenderParagraph>(finder);
  expect(paragraph.didExceedMaxLines, isFalse, reason: '$at: "$words" is cut');
  final box = Offset.zero & paragraph.size;
  final lines = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: words.length),
  );
  expect(lines, isNotEmpty, reason: at);
  for (final line in lines) {
    final rect = line.toRect();
    // A line left out has its middle outside.
    expect(box.contains(rect.center), isTrue, reason: '$at: "$words" at $rect');
  }
  final part = tester.getRect(find.byType(_Host)).inflate(1);
  final place = MatrixUtils.transformRect(
    paragraph.getTransformTo(null),
    Offset.zero & paragraph.size,
  );
  expect(part.expandToInclude(place), part, reason: '$at: "$words" at $place');
}

/// The size [words] are drawn at.
double _sizeOf(WidgetTester tester, String words) {
  final text = tester.widget<RichText>(
    find.byWidgetPredicate(
      (w) => w is RichText && w.text.toPlainText() == words,
    ),
  );
  double? size = text.text.style?.fontSize;
  text.text.visitChildren((span) {
    size = span.style?.fontSize ?? size;
    return true;
  });
  return text.textScaler.scale(size!);
}

void main() {
  for (final (name, maxWidth) in const [
    ('a card', double.infinity),
    ('half a card', 160.0),
  ]) {
    testWidgets('a gauge in $name shows its whole reading', (tester) async {
      await _everywhere(
        tester,
        (long) => PixelGauge(
          value: long ? 15.75 : 15,
          max: 20,
          label: 'Focus',
          valueFormat: const _TimeFormat(),
        ),
        ['15h 45m'],
        maxWidth: maxWidth,
      );
    });
  }

  testWidgets('a dial shows its whole reading', (tester) async {
    await _everywhere(
      tester,
      (long) => PixelDialPicker(
        value: long ? 15.75 : 15,
        min: 0,
        max: 20,
        step: .25,
        semanticLabel: 'Focus',
        format: (v, _) => _time(v),
        onChanged: (_) {},
      ),
      ['15h 45m'],
    );
  });

  for (final (name, expanded) in const [
    ('across the width', true),
    ('of their own width', false),
  ]) {
    testWidgets('segments $name show every word of a choice', (tester) async {
      await _everywhere(
        tester,
        (long) => PixelSegmentedButton<int>(
          options: [
            PixelToggleOption(value: 0, label: long ? 'Einzelheiten' : 'Tag'),
            PixelToggleOption(
              value: 1,
              label: long ? 'Einzelgespräche' : 'Woche',
            ),
          ],
          value: 0,
          expanded: expanded,
          onChanged: (_) {},
        ),
        ['Einzelheiten', 'Einzelgespräche'],
        maxWidth: 560,
      );
    });
  }

  testWidgets('the choices of a segmented control stand at one size', (
    tester,
  ) async {
    const names = ['Niedrig', 'Normal', 'Hoch'];
    await _everywhere(
      tester,
      (long) => PixelSegmentedButton<int>(
        options: [
          for (final (i, name) in names.indexed)
            PixelToggleOption(value: i, label: long ? name : '$i'),
        ],
        value: 2,
        expanded: true,
        onChanged: (_) {},
      ),
      names,
      maxWidth: 560,
      also: (at) async => expect(
        {for (final name in names) _sizeOf(tester, name)},
        hasLength(1),
        reason: at,
      ),
    );
  });

  testWidgets("a stat's label wraps at the size of its other words", (
    tester,
  ) async {
    const label = 'Innerhalb der Schätzung';
    const against = 'letzte Woche';
    for (final maxWidth in const [double.infinity, 160.0]) {
      await _everywhere(
        tester,
        (long) => PixelStat(
          label: long ? label : 'Zeit',
          value: '3/4',
          comparison: against,
        ),
        [label, '3/4', against],
        maxWidth: maxWidth,
        also: (at) async => expect(
          _sizeOf(tester, label),
          _sizeOf(tester, against),
          reason: at,
        ),
      );
    }
  });

  testWidgets("a heatmap's column names end inside it, at one step, and its "
      'picked cell is read whole', (tester) async {
    final hours = [for (var h = 7; h < 19; h++) '${'$h'.padLeft(2, '0')}:00'];
    final name = RegExp(r'^\d\d:00$');
    // The second's days leave its hours no room at large text: they step down.
    for (final days in const [
      ['Mo', 'Di', 'Mi'],
      ['Montag', 'Dienstag', 'Mittwoch'],
    ]) {
      await _everywhere(
        tester,
        (long) => PixelHeatmap(
          semanticLabel: 'Zeiten',
          cell: 10,
          rowLabels: days,
          columnLabels: [
            for (final (i, hour) in hours.indexed) long ? hour : '$i',
          ],
          values: [
            for (var row = 0; row < 3; row++)
              [for (var i = 0; i < hours.length; i++) (i * 7 + row) % 5 / 4],
          ],
          valueFormat: const _TimeFormat(),
        ),
        const [],
        also: (at) async {
          final names = find.byWidgetPredicate(
            (w) => w is RichText && name.hasMatch(w.text.toPlainText()),
          );
          final map = tester.getRect(find.byType(PixelHeatmap)).inflate(1);
          final places = [
            for (var i = 0; i < names.evaluate().length; i++)
              tester.getRect(names.at(i)),
          ]..sort((a, b) => a.left.compareTo(b.left));
          expect(places, isNotEmpty, reason: at);
          for (final place in places) {
            expect(
              map.expandToInclude(place),
              map,
              reason: '$at: a name at $place in $map',
            );
          }
          final steps = {
            for (var i = 1; i < places.length; i++)
              (places[i].left - places[i - 1].left).round(),
          };
          expect(steps.length, lessThan(2), reason: '$at: $places');

          // The last cell of the last row: its reading stands whole in the page.
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.sendKeyEvent(LogicalKeyboardKey.end);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: at);
          final reading = find.byWidgetPredicate(
            (w) =>
                w is RichText &&
                w.text.toPlainText().contains(hours.last) &&
                w.text.toPlainText() != hours.last,
          );
          expect(reading, findsOneWidget, reason: at);
          final paragraph = tester.renderObject<RenderParagraph>(reading);
          expect(paragraph.didExceedMaxLines, isFalse, reason: at);
          final page = Offset.zero & tester.view.physicalSize;
          final place = tester.getRect(reading);
          expect(
            page.expandToInclude(place),
            page,
            reason: '$at: the reading at $place',
          );
        },
      );
    }
  });

  testWidgets('a toggle group shows every word of a choice', (tester) async {
    await _everywhere(
      tester,
      (long) => PixelToggleGroup<int>(
        options: [
          PixelToggleOption(value: 0, label: long ? 'Einzelheiten' : 'Tag'),
          PixelToggleOption(
            value: 1,
            label: long ? 'Einzelgespräche' : 'Woche',
          ),
        ],
        selected: const {0},
        onSelectionChanged: (_) {},
      ),
      ['Einzelheiten', 'Einzelgespräche'],
      maxWidth: 560,
    );
  });

  testWidgets('a date and time field shows the time too', (tester) async {
    await _everywhere(
      tester,
      (long) => PixelDateTimePicker(
        labelText: 'Start',
        value: long ? DateTime(2026, 11, 20, 14, 30) : null,
        firstDate: DateTime(2026),
        lastDate: DateTime(2027),
        onChanged: (_) {},
      ),
      ['Nov 20, 2026 2:30\u{202f}PM'],
      maxWidth: 560,
    );
  });
}
