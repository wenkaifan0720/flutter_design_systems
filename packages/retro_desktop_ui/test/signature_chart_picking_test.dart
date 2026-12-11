import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
// ignore: implementation_imports
import 'package:retro_desktop_ui/src/retro_desktop/press.dart'
    show RetroDesktopHighlight;
import 'package:ui_core/ui_core.dart' show RawChart, RawChartTable;

Widget _app(Widget chart, {TextDirection direction = TextDirection.ltr}) =>
    RetroDesktopApp(
      brightness: Brightness.light,
      debugShowCheckedModeBanner: false,
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(
            width: 420,
            child: SingleChildScrollView(child: chart),
          ),
        ),
      ),
    );

String? _said(WidgetTester tester, String name) =>
    tester.getSemantics(find.bySemanticsLabel(name)).value;

Future<void> _showTable(WidgetTester tester, String label) async {
  final node = tester.getSemantics(find.bySemanticsLabel(label));
  final id = CustomSemanticsAction.getIdentifier(
    const CustomSemanticsAction(label: 'Show data table'),
  );
  tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
    node.id,
    SemanticsAction.customAction,
    id,
  );
  await tester.pumpAndSettle();
}

// The picked bar's ring, over its column.
Finder _ring() => find.descendant(
  of: find.byType(RawChart),
  matching: find.byType(RetroDesktopHighlight),
);

const _hatch = RetroDesktopHatchBars(
  values: [.8, 1.4, 0, 0, .3, .6, .9, 1.1],
  max: 1.5,
  axis: ['1.5', '1.0', '0.5', '0'],
  labels: ['09', '', '', '12', '', '', '15', ''],
  names: [
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
  ],
  notes: [RetroDesktopBarNote(1, '1.4 at 10:00')],
  spanFrom: 2,
  spanTo: 3,
  spanLabel: Text('Dry'),
  divider: 4,
  semanticLabel: 'Rain, mm',
);

const _days = RetroDesktopDayBars(
  values: [41, 52, 47, 38, 55],
  labels: ['Thu\n5', 'Fri\n6', 'Sat\n7', 'Sun\n8', 'Mon\n9'],
  limit: 50,
  max: 62,
  semanticLabel: 'Steps',
);

void main() {
  group('hatched bars', () {
    testWidgets('say their notes; the keys ring the first bar, step the bars '
        'and say each by its name', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(_hatch));
      await tester.pumpAndSettle();
      expect(_said(tester, 'Rain, mm'), '1.4 at 10:00, Dry');
      expect(_ring(), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(tester.widget<RetroDesktopHighlight>(_ring()).focused, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(_said(tester, 'Rain, mm'), '10:00, Rain, mm: 1.4');
      expect(find.text('10:00 · 1.4'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a tap picks the bar under it, washed with no ring; mirrored '
        'right to left', (tester) async {
      final semantics = tester.ensureSemantics();
      for (final (direction, name) in [
        (TextDirection.ltr, '16:00'),
        (TextDirection.rtl, '09:00'),
      ]) {
        await tester.pumpWidget(_app(_hatch, direction: direction));
        await tester.pumpAndSettle();
        final plot = tester.getRect(find.byType(RawChart));
        await tester.tapAt(Offset(plot.right - 8, plot.center.dy));
        await tester.pumpAndSettle();
        expect(_said(tester, 'Rain, mm'), startsWith(name));
        expect(_ring(), findsNothing);
      }
      semantics.dispose();
    });

    testWidgets('the values open as a table on request, and with the toggle', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(_hatch));
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable), findsNothing);
      await _showTable(tester, 'Rain, mm');
      expect(find.byType(RawChartTable), findsOneWidget);
      expect(find.text('16:00'), findsOneWidget);
      semantics.dispose();
    });
  });

  group('day bars', () {
    testWidgets('the keys ring the first day, step the days and say each', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(_app(_days));
      await tester.pumpAndSettle();
      expect(_ring(), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(tester.widget<RetroDesktopHighlight>(_ring()).focused, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(_said(tester, 'Steps'), 'Fri 6, Steps: 52');
      final ring = tester.getRect(_ring());
      final x = tester.getCenter(find.text('Fri\n6')).dx;
      expect(ring.left, lessThan(x));
      expect(ring.right, greaterThan(x));
      semantics.dispose();
    });

    testWidgets('a tap picks the day under it, mirrored right to left', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(_app(_days, direction: direction));
        await tester.pumpAndSettle();
        final plot = tester.getRect(find.byType(RawChart));
        // The bars' band is the chart, the labels under it.
        expect(
          plot.bottom,
          lessThanOrEqualTo(tester.getTopLeft(find.text('Sun\n8')).dy),
        );
        await tester.tapAt(
          Offset(tester.getCenter(find.text('Sun\n8')).dx, plot.center.dy),
        );
        await tester.pumpAndSettle();
        expect(_said(tester, 'Steps'), 'Sun 8, Steps: 38');
      }
      semantics.dispose();
    });

    testWidgets('with showTableToggle the disclosure opens the table', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const RetroDesktopDayBars(
            values: [41, 52, 47],
            labels: ['Thu\n5', 'Fri\n6', 'Sat\n7'],
            semanticLabel: 'Steps',
            showTableToggle: true,
            labelHeader: 'Day',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable), findsNothing);
      await tester.tap(find.text('Show data table'));
      await tester.pumpAndSettle();
      expect(find.byType(RawChartTable), findsOneWidget);
      expect(find.text('Fri 6'), findsOneWidget);
    });
  });

  for (final direction in TextDirection.values) {
    testWidgets("DayBars' limit figure stands past the bars' end, where a bar "
        "past the limit can't cover it (${direction.name})", (tester) async {
      await tester.pumpWidget(
        _app(
          const RetroDesktopDayBars(
            values: [41, 52, 47, 38, 55],
            labels: ['Thu\n5', 'Fri\n6', 'Sat\n7', 'Sun\n8', 'Mon\n9'],
            limit: 50,
            max: 62,
            semanticLabel: 'Steps',
          ),
          direction: direction,
        ),
      );
      await tester.pumpAndSettle();
      final bars = tester.getRect(find.byType(RawChart));
      final limit = tester.getRect(find.text('50'));
      if (direction == TextDirection.ltr) {
        expect(limit.left, greaterThanOrEqualTo(bars.right));
      } else {
        expect(limit.right, lessThanOrEqualTo(bars.left));
      }
      // On the dashed line, at the limit's height in the bars' band.
      expect(limit.top, greaterThanOrEqualTo(bars.top));
      expect(limit.bottom, lessThan(bars.bottom));
    });
  }
}
