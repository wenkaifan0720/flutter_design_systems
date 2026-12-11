// Round B part 3 in Fluent 2 (looks 5.2.0 on ui_core 3.5.0): the ruler
// picker's drag, fling, keys, screen reader, off and error states, large text
// and Reduce Motion; the dial's presses round its arc, right to left, keys
// and screen reader; the date-time picker's popup (a day picked, a time
// typed, one commit), Escape, the field typed in both parts, right to left
// and large text.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart'
    show RawInputDecorator, RawTimeField, RawWidgetsLocalizations;
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  double width = 420,
  double height = 1000,
  double textScale = 1,
  bool reduceMotion = false,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Fluent2App(
      debugShowCheckedModeBanner: false,
      supportedLocales: RawWidgetsLocalizations.supportedLocales,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(textScale),
          disableAnimations: reduceMotion,
        ),
        child: Directionality(textDirection: direction, child: page!),
      ),
      home: Align(
        alignment: Alignment.topCenter,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

SemanticsData _node(WidgetTester tester, Finder finder) =>
    tester.getSemantics(finder).getSemanticsData();

// Types [digits] one key at a time, as a keyboard does.
Future<void> _type(WidgetTester tester, String digits) async {
  for (final c in digits.split('')) {
    await tester.sendKeyEvent(
      LogicalKeyboardKey(LogicalKeyboardKey.digit0.keyId + int.parse(c)),
      character: c,
    );
    await tester.pump();
  }
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

// Tab until [finder] holds the focus.
Future<void> _focus(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 12; i++) {
    await _key(tester, LogicalKeyboardKey.tab);
    final at = FocusManager.instance.primaryFocus?.context;
    if (at == null) continue;
    final target = tester.element(finder);
    var inside = false;
    (at as Element).visitAncestorElements((e) => !(inside = e == target));
    if (inside) return;
  }
  fail('the focus did not reach $finder');
}

String _kg(double v, RawWidgetsLocalizations words) =>
    '${words.formatDecimal(v)} kg';

String _degrees(double v, RawWidgetsLocalizations words) =>
    '${words.formatDecimal(v)} °C';

// A ruler from 30 to 200 kg at [start], its value kept in [values].
class _Ruler extends StatefulWidget {
  const _Ruler({super.key, this.values, this.enabled = true});

  final List<double>? values;
  final bool enabled;

  @override
  State<_Ruler> createState() => _RulerState();
}

class _RulerState extends State<_Ruler> {
  double _value = 68;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 360,
    child: Fluent2RulerPicker(
      value: _value,
      min: 30,
      max: 200,
      semanticLabel: 'Weight',
      format: _kg,
      onChanged: widget.enabled
          ? (v) => setState(() {
              _value = v;
              widget.values?.add(v);
            })
          : null,
    ),
  );
}

// A dial from 10 to 30 °C by half degrees at [start].
class _Dial extends StatefulWidget {
  const _Dial({this.values});

  final List<double>? values;

  @override
  State<_Dial> createState() => _DialState();
}

class _DialState extends State<_Dial> {
  double _value = 21;

  @override
  Widget build(BuildContext context) => Fluent2DialPicker(
    value: _value,
    min: 10,
    max: 30,
    step: 0.5,
    label: 'Living room',
    format: _degrees,
    onChanged: (v) => setState(() {
      _value = v;
      widget.values?.add(v);
    }),
  );
}

// A date-time picker for a call in November and December 2026.
class _Call extends StatefulWidget {
  const _Call({this.start, this.sent, this.width = 360, this.hours24});

  final DateTime? start;
  final List<DateTime?>? sent;
  final double width;
  final bool? hours24;

  @override
  State<_Call> createState() => _CallState();
}

class _CallState extends State<_Call> {
  late DateTime? _value = widget.start;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    child: Fluent2FormField(
      labelText: 'Call starts',
      child: Fluent2DateTimePicker(
        value: _value,
        firstDate: DateTime(2026, 11),
        lastDate: DateTime(2026, 12, 31),
        today: DateTime(2026, 11, 10),
        alwaysUse24HourFormat: widget.hours24,
        onChanged: (when) => setState(() {
          _value = when;
          widget.sent?.add(when);
        }),
      ),
    ),
  );
}

// The colour [text] is drawn in.
Color? _ink(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text).first);
  return paragraph.text.style?.color;
}

Finder get _pick => find.bySemanticsLabel('Select date').last;

void main() {
  group('the ruler picker', () {
    testWidgets('a drag settles on a whole step; a fling stays inside', (
      tester,
    ) async {
      final values = <double>[];
      await _pump(tester, _Ruler(values: values));
      await tester.drag(find.byType(Fluent2RulerPicker), const Offset(-40, 0));
      await tester.pumpAndSettle();
      expect(values, isNotEmpty);
      expect(values.last, greaterThan(68));
      expect(values.last % 1, 0);
      await tester.fling(
        find.byType(Fluent2RulerPicker),
        const Offset(-300, 0),
        3000,
      );
      await tester.pumpAndSettle();
      expect(values.last, inInclusiveRange(30, 200));
      expect(values.last % 1, 0);
    });

    testWidgets('keys step it, mirrored right to left', (tester) async {
      for (final rtl in [false, true]) {
        final values = <double>[];
        await _pump(
          tester,
          _Ruler(key: ValueKey(rtl), values: values),
          direction: rtl ? TextDirection.rtl : TextDirection.ltr,
        );
        await _focus(tester, find.byType(Fluent2RulerPicker));
        await _key(tester, LogicalKeyboardKey.arrowRight);
        expect(values.last, rtl ? 67 : 69);
        await _key(tester, LogicalKeyboardKey.pageUp);
        expect(values.last, rtl ? 77 : 79);
        await _key(tester, LogicalKeyboardKey.home);
        expect(values.last, 30);
        await _key(tester, LogicalKeyboardKey.end);
        expect(values.last, 200);
        expect(find.text('200 kg'), findsWidgets);
      }
    });

    testWidgets('a screen reader hears a slider in the page\'s words', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, const _Ruler());
      final data = _node(tester, find.bySemanticsLabel('Weight'));
      expect(data.value, '68 kg');
      expect(data.increasedValue, '69 kg');
      expect(data.flagsCollection.isSlider, isTrue);
      expect(data.hasAction(SemanticsAction.increase), isTrue);
      await _pump(tester, const _Ruler(enabled: false));
      final off = _node(tester, find.bySemanticsLabel('Weight'));
      expect(off.hasAction(SemanticsAction.increase), isFalse);
      handle.dispose();
    });

    testWidgets('off, it does not move', (tester) async {
      final values = <double>[];
      await _pump(tester, _Ruler(values: values, enabled: false));
      await tester.drag(find.byType(Fluent2RulerPicker), const Offset(-60, 0));
      await tester.pumpAndSettle();
      expect(values, isEmpty);
      expect(find.text('68 kg'), findsWidgets);
    });

    testWidgets('in a field in error its value takes the danger colour', (
      tester,
    ) async {
      await _pump(tester, const _Ruler());
      final calm = _ink(tester, '68 kg');
      late Color danger;
      await _pump(
        tester,
        Builder(
          builder: (context) {
            danger = context.fluent2Theme.sharedColors.paletteRedForeground1;
            return RawInputDecorator(
              errorText: 'Too heavy',
              builder: (context, parts) => parts.control,
              child: const _Ruler(),
            );
          },
        ),
      );
      expect(_ink(tester, '68 kg'), danger);
      expect(_ink(tester, '68 kg'), isNot(calm));
    });

    testWidgets('at 200% text its value and labels grow, nothing overflows', (
      tester,
    ) async {
      await _pump(tester, const _Ruler());
      final small = tester.getSize(find.text('68 kg').first).height;
      final label = tester.getSize(find.text('70 kg').first).height;
      await _pump(tester, const _Ruler(), textScale: 2);
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.text('68 kg').first).height,
        greaterThan(small),
      );
      expect(
        tester.getSize(find.text('70 kg').first).height,
        greaterThan(label),
      );
    });

    testWidgets('under Reduce Motion a key\'s value is reached at once', (
      tester,
    ) async {
      final values = <double>[];
      await _pump(tester, _Ruler(values: values), reduceMotion: true);
      await _focus(tester, find.byType(Fluent2RulerPicker));
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(values.last, 200);
      await tester.pumpAndSettle();
      expect(find.text('200 kg'), findsWidgets);
    });
  });

  group('the dial picker', () {
    // A press at [angle] (radians from three o'clock, clockwise) on the arc.
    Future<void> press(WidgetTester tester, double angle) async {
      final box = tester.getRect(find.byType(Fluent2DialPicker));
      final r = box.shortestSide / 2 - 20;
      await tester.tapAt(box.center + Offset.fromDirection(angle, r));
      await tester.pumpAndSettle();
    }

    testWidgets('a press points it at the press, round the arc', (
      tester,
    ) async {
      final values = <double>[];
      await _pump(tester, _Dial(values: values));
      await press(tester, 3.14159 * 3 / 4); // the arc's start, lower left
      expect(values.last, 10);
      await press(tester, -3.14159 / 2); // the top: the middle of the scale
      expect(values.last, 20);
      await press(tester, 3.14159 / 4); // the arc's end, lower right
      expect(values.last, 30);
    });

    testWidgets('right to left the arc rises from the right', (tester) async {
      final values = <double>[];
      await _pump(tester, _Dial(values: values), direction: TextDirection.rtl);
      await press(tester, 3.14159 / 4);
      expect(values.last, 10);
      await press(tester, 3.14159 * 3 / 4);
      expect(values.last, 30);
    });

    testWidgets('keys step it; a screen reader hears a slider', (tester) async {
      final handle = tester.ensureSemantics();
      final values = <double>[];
      await _pump(tester, _Dial(values: values));
      final data = _node(tester, find.bySemanticsLabel('Living room'));
      expect(data.value, '21 °C');
      expect(data.flagsCollection.isSlider, isTrue);
      await _focus(tester, find.byType(Fluent2DialPicker));
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(values.last, 21.5);
      await _key(tester, LogicalKeyboardKey.home);
      expect(values.last, 10);
      await _key(tester, LogicalKeyboardKey.end);
      expect(values.last, 30);
      expect(find.text('30 °C'), findsWidgets);
      handle.dispose();
    });

    testWidgets('in a field in error its value takes the danger colour', (
      tester,
    ) async {
      late Color danger;
      await _pump(
        tester,
        Builder(
          builder: (context) {
            danger = context.fluent2Theme.sharedColors.paletteRedForeground1;
            return RawInputDecorator(
              errorText: 'Too warm',
              builder: (context, parts) => parts.control,
              child: const _Dial(),
            );
          },
        ),
      );
      expect(_ink(tester, '21 °C'), danger);
    });

    testWidgets('at 200% text nothing overflows', (tester) async {
      await _pump(tester, const _Dial(), textScale: 2);
      expect(tester.takeException(), isNull);
      expect(find.text('21 °C'), findsWidgets);
    });
  });

  group('the date-time picker', () {
    testWidgets('a day picked and OK commit the day at the time, once', (
      tester,
    ) async {
      final sent = <DateTime?>[];
      await _pump(tester, _Call(start: DateTime(2026, 11, 12, 9), sent: sent));
      await tester.tap(_pick);
      await tester.pumpAndSettle();
      await tester.tap(find.text('20').last);
      await tester.pumpAndSettle();
      expect(sent, isEmpty);
      await tester.tap(find.text('OK').last);
      await tester.pumpAndSettle();
      expect(sent, [DateTime(2026, 11, 20, 9)]);
      expect(find.text('OK'), findsNothing);
    });

    testWidgets('a time typed and Enter commit it with the day', (
      tester,
    ) async {
      final sent = <DateTime?>[];
      await _pump(
        tester,
        _Call(start: DateTime(2026, 11, 12, 9), sent: sent, hours24: true),
      );
      await tester.tap(_pick);
      await tester.pumpAndSettle();
      await tester.tap(find.text('20').last);
      await tester.pumpAndSettle();
      // Tab goes on from the month to the time's hour.
      await _focus(tester, find.byType(RawTimeField).last);
      await _type(tester, '1430');
      await _key(tester, LogicalKeyboardKey.enter);
      expect(sent, [DateTime(2026, 11, 20, 14, 30)]);
    });

    testWidgets('Escape drops the draft', (tester) async {
      final sent = <DateTime?>[];
      await _pump(tester, _Call(start: DateTime(2026, 11, 12, 9), sent: sent));
      await tester.tap(_pick);
      await tester.pumpAndSettle();
      await tester.tap(find.text('20').last);
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.escape);
      expect(sent, isEmpty);
      expect(find.text('OK'), findsNothing);
    });

    testWidgets('typed in both parts, the field sends one value', (
      tester,
    ) async {
      final sent = <DateTime?>[];
      await _pump(tester, _Call(sent: sent, hours24: true));
      await _focus(tester, find.byType(Fluent2DateTimePicker));
      await _type(tester, '11122026');
      expect(sent, isEmpty);
      // Tab from the year goes on to the hour.
      await _key(tester, LogicalKeyboardKey.tab);
      await _type(tester, '0930');
      await tester.pumpAndSettle();
      // One value: the day at the time, never the day alone.
      expect(sent.last, DateTime(2026, 11, 12, 9, 30));
      expect(sent, isNot(contains(null)));
    });

    testWidgets('right to left the button stands at the left', (tester) async {
      await _pump(
        tester,
        _Call(start: DateTime(2026, 11, 12, 9)),
        direction: TextDirection.rtl,
      );
      final field = tester.getRect(find.byType(Fluent2DateTimePicker));
      expect(tester.getCenter(_pick).dx, lessThan(field.center.dx));
      await tester.tap(_pick);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('20'), findsWidgets);
    });

    testWidgets('at 200% text a narrow field puts the time under the day', (
      tester,
    ) async {
      // The test font's figures are as wide as they are tall, so the day
      // alone takes a wider field than a phone's.
      await _pump(
        tester,
        _Call(start: DateTime(2026, 11, 12, 9), width: 480),
        width: 600,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getTopLeft(find.text('2026').first).dy,
        lessThan(tester.getTopLeft(find.text('00').first).dy),
      );
      await tester.tap(_pick);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
