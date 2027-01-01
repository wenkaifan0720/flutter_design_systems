// RawRulerPicker and RawDialPicker: pointer, fling and snap, wheel, keys,
// slider semantics, RTL, error, haptics, Reduce Motion, text scale.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

RawRulerDetails? _ruler;
final List<RawRulerTickDetails> _ticks = [];

class _Ruler extends StatefulWidget {
  const _Ruler({
    this.axis = Axis.horizontal,
    this.enabled = true,
    this.focusNode,
    this.log,
  });

  final Axis axis;
  final bool enabled;
  final FocusNode? focusNode;
  final List<String>? log;

  @override
  State<_Ruler> createState() => _RulerState();
}

class _RulerState extends State<_Ruler> {
  double value = 50;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: widget.axis == Axis.horizontal ? 300 : 80,
      height: widget.axis == Axis.horizontal ? 80 : 300,
      child: RawRulerPicker(
        value: value,
        axis: widget.axis,
        focusNode: widget.focusNode,
        semanticLabel: 'Weight',
        format: (v, l) => '${l.formatDecimal(v)} kg',
        onChanged: widget.enabled
            ? (v) {
                widget.log?.add('changed ${v.round()}');
                setState(() => value = v);
              }
            : null,
        onChangeStart: (v) => widget.log?.add('start ${v.round()}'),
        onChangeEnd: (v) => widget.log?.add('end ${v.round()}'),
        tickBuilder: (context, tick) {
          _ticks.add(tick);
          return SizedBox(
            width: 1,
            height: tick.isMajor ? 24 : 12,
            child: const ColoredBox(color: Color(0xFF000000)),
          );
        },
        builder: (context, details, scale) {
          _ruler = details;
          return Stack(
            children: [
              scale,
              Center(child: Text(details.label)),
            ],
          );
        },
      ),
    ),
  );
}

_RulerState _state(WidgetTester tester) =>
    tester.state<_RulerState>(find.byType(_Ruler));

// A slow drag: no fling, so it settles on the step under the indicator.
Future<void> _slowDrag(WidgetTester tester, Offset by) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.byType(RawRulerPicker)),
  );
  const steps = 10;
  for (var i = 0; i < steps; i++) {
    await gesture.moveBy(by / steps.toDouble());
    await tester.pump(const Duration(milliseconds: 40));
  }
  await tester.pump(const Duration(milliseconds: 300));
  await gesture.up();
  await tester.pumpAndSettle();
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  setUp(_ticks.clear);

  group('RawRulerPicker', () {
    testWidgets('writes a real minus sign without a format', (tester) async {
      await tester.pumpWidget(
        harness(
          SizedBox(
            width: 300,
            height: 80,
            child: RawRulerPicker(
              value: -5,
              min: -10,
              semanticLabel: 'Degrees',
              onChanged: (_) {},
              tickBuilder: (context, tick) => const SizedBox(width: 1),
              builder: (context, details, scale) =>
                  Stack(children: [scale, Text(details.label)]),
            ),
          ),
        ),
      );
      expect(find.text('−5'), findsOneWidget);
    });

    testWidgets('a slow drag moves the scale with the pointer and settles '
        'on a step; the values grow towards the reading end', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(harness(_Ruler(log: log)));
      // 12 px a step: 60 px to the left shows 5 steps more.
      await _slowDrag(tester, const Offset(-60, 0));
      expect(_state(tester).value, 55);
      expect(_ruler!.label, '55 kg');
      expect(log.first, 'start 50');
      expect(log.last, 'end 55');
      expect(log.where((e) => e.startsWith('changed')), hasLength(5));
    });

    testWidgets('right to left the values grow to the left: a drag to the '
        'right raises it', (tester) async {
      await tester.pumpWidget(
        harness(const _Ruler(), textDirection: TextDirection.rtl),
      );
      await _slowDrag(tester, const Offset(60, 0));
      expect(_state(tester).value, 55);
      _ticks.clear();
      tester.element(find.byType(RawRulerPicker)).markNeedsBuild();
      await tester.pump();
      final t56 = _ticks.lastWhere((t) => t.value == 56);
      expect(t56.distance, 12);
      final left = tester.getCenter(find.byType(RawRulerPicker)).dx;
      expect(left, isPositive);
    });

    testWidgets('vertical: the values grow upwards', (tester) async {
      await tester.pumpWidget(harness(const _Ruler(axis: Axis.vertical)));
      await _slowDrag(tester, const Offset(0, 60));
      expect(_state(tester).value, 55);
    });

    testWidgets('a fling coasts on and lands on a step, never past the ends', (
      tester,
    ) async {
      await tester.pumpWidget(harness(const _Ruler()));
      await tester.fling(
        find.byType(RawRulerPicker),
        const Offset(-120, 0),
        1500,
      );
      await tester.pumpAndSettle();
      final v = _state(tester).value;
      expect(v, greaterThan(60));
      expect(v, v.roundToDouble());
      await tester.fling(
        find.byType(RawRulerPicker),
        const Offset(-300, 0),
        8000,
      );
      await tester.pumpAndSettle();
      expect(_state(tester).value, 100);
    });

    testWidgets('a mouse wheel moves it and it settles', (tester) async {
      await tester.pumpWidget(harness(const _Ruler()));
      final at = tester.getCenter(find.byType(RawRulerPicker));
      tester.binding.handlePointerEvent(
        PointerScrollEvent(position: at, scrollDelta: const Offset(0, 36)),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
      expect(_state(tester).value, 53);
    });

    testWidgets('keys: a step, a major step, the ends; the scale glides '
        'there', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(harness(_Ruler(focusNode: node)));
      node.requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_state(tester).value, 51);
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_state(tester).value, 52);
      await _key(tester, LogicalKeyboardKey.pageUp);
      expect(_state(tester).value, 62);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      expect(_state(tester).value, 61);
      await _key(tester, LogicalKeyboardKey.home);
      expect(_state(tester).value, 0);
      await _key(tester, LogicalKeyboardKey.end);
      expect(_state(tester).value, 100);
      expect(_ruler!.label, '100 kg');
      expect(_ruler!.states, contains(WidgetState.focused));
    });

    testWidgets('a slider to a screen reader, its value written', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(harness(const _Ruler()));
      final node = tester.getSemantics(find.byType(RawRulerPicker));
      final data = node.getSemanticsData();
      expect(data.label, 'Weight');
      expect(data.value, '50 kg');
      expect(data.increasedValue, '51 kg');
      expect(data.decreasedValue, '49 kg');
      expect(data.hasAction(SemanticsAction.increase), isTrue);
      semanticsOwner().performAction(node.id, SemanticsAction.increase);
      await tester.pumpAndSettle();
      expect(_state(tester).value, 51);
      handle.dispose();
    });

    testWidgets('without onChanged it is off: no drag, read as disabled', (
      tester,
    ) async {
      await tester.pumpWidget(harness(const _Ruler(enabled: false)));
      await _slowDrag(tester, const Offset(-60, 0));
      expect(_state(tester).value, 50);
      expect(_ruler!.states, contains(WidgetState.disabled));
    });

    testWidgets('inside a field in error: error, and invalid', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        harness(
          RawInputDecorator(
            errorText: 'Too heavy',
            builder: (context, parts) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [parts.control, ?parts.error],
            ),
            child: const _Ruler(),
          ),
        ),
      );
      expect(_ruler!.states, contains(WidgetState.error));
      final data = tester
          .getSemantics(find.byType(RawRulerPicker))
          .getSemanticsData();
      expect(data.validationResult, SemanticsValidationResult.invalid);
      handle.dispose();
    });

    testWidgets('each step crossed plays a haptic', (tester) async {
      var clicks = 0;
      await tester.pumpWidget(
        harness(
          RawHapticsScope(
            haptics: RawHaptics(selectionChanged: () => clicks++),
            child: const _Ruler(),
          ),
        ),
      );
      await _slowDrag(tester, const Offset(-36, 0));
      expect(clicks, 3);
    });

    testWidgets('Reduce Motion: a key\'s glide lands without passing the '
        'value', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        harness(_Ruler(focusNode: node), reduceMotion: true),
      );
      node.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      var overshoot = false;
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        if (_ticks.any((t) => t.value == 100 && t.distance < -0.5)) {
          overshoot = true;
        }
        _ticks.clear();
      }
      expect(overshoot, isFalse);
      expect(_state(tester).value, 100);
    });

    // In a browser a layer with a mask, an opacity or a filter ends where its
    // lowest words are measured to end, a pixel above where they are drawn.
    testWidgets('its scale is drawn as far as its foot', (tester) async {
      await tester.pumpWidget(harness(const _Ruler()));
      final scale = find.descendant(
        of: find.byType(RawRulerPicker),
        matching: find.byType(CustomPaint),
      );
      final box = tester.getSize(scale.first);
      expect(box, const Size(300, 80));
      expect(
        scale.first,
        paints..rect(rect: Rect.fromLTWH(0, box.height - 1, box.width, 1)),
      );
    });

    testWidgets('200% text: the ticks and the label lay out', (tester) async {
      await tester.pumpWidget(harness(const _Ruler(), textScale: 2));
      expect(tester.takeException(), isNull);
      expect(find.text('50 kg'), findsOneWidget);
    });
  });

  group('RawDialPicker', () {
    RawDialDetails? dial;
    Widget host({
      TextDirection direction = TextDirection.ltr,
      ValueChanged<double>? onChanged,
      double value = 20,
    }) => harness(
      Center(
        child: RawDialPicker(
          value: value,
          min: 10,
          max: 30,
          step: 0.5,
          semanticLabel: 'Temperature',
          format: (v, l) => '${l.formatDecimal(v)}°',
          onChanged: onChanged,
          builder: (context, d) {
            dial = d;
            return SizedBox.square(
              dimension: 200,
              child: Center(child: Text(d.label)),
            );
          },
        ),
      ),
      textDirection: direction,
    );

    testWidgets('a press points the value at the pointer\'s angle; past the '
        'arc, the nearer end', (tester) async {
      final values = <double>[];
      await tester.pumpWidget(host(onChanged: values.add));
      final c = tester.getCenter(find.byType(RawDialPicker));
      // Three o'clock: 225° round a 270° arc from the lower left.
      await tester.tapAt(c + const Offset(80, 0));
      await tester.pump();
      expect(values.last, 26.5);
      // Twelve o'clock: the middle.
      await tester.tapAt(c + const Offset(0, -80));
      expect(values.last, 20);
      // Just right of six o'clock: past the end, nearer the top of the scale.
      await tester.tapAt(c + const Offset(10, 80));
      expect(values.last, 30);
      await tester.tapAt(c + const Offset(-10, 80));
      expect(values.last, 10);
    });

    testWidgets('in more room than it takes, a press and a drag point where it '
        'is drawn', (tester) async {
      final values = <double>[];
      await tester.pumpWidget(
        harness(
          Center(
            child: SizedBox(
              width: 400,
              child: RawDialPicker(
                value: 20,
                min: 10,
                max: 30,
                onChanged: values.add,
                builder: (context, dial) =>
                    const SizedBox.square(key: Key('dial'), dimension: 200),
              ),
            ),
          ),
        ),
      );
      final c = tester.getCenter(find.byKey(const Key('dial')));
      await tester.tapAt(c + const Offset(0, 80));
      expect(values.last, anyOf(10, 30));
      final gesture = await tester.startGesture(c + const Offset(-80, 0));
      await tester.pump(const Duration(milliseconds: 200));
      expect(values.last, 13);
      await gesture.moveTo(c + const Offset(-57, -57));
      await gesture.moveTo(c + const Offset(0, -80));
      await gesture.up();
      await tester.pump();
      expect(values.last, 20);
    });

    testWidgets('a drag turns it, a haptic a step', (tester) async {
      var clicks = 0;
      final values = <double>[];
      await tester.pumpWidget(
        RawHapticsScope(
          haptics: RawHaptics(selectionChanged: () => clicks++),
          child: host(onChanged: values.add),
        ),
      );
      final c = tester.getCenter(find.byType(RawDialPicker));
      final gesture = await tester.startGesture(c + const Offset(0, -80));
      for (var a = -90; a <= 0; a += 15) {
        final r = a * math.pi / 180;
        await gesture.moveTo(c + Offset(math.cos(r) * 80, math.sin(r) * 80));
        await tester.pump();
      }
      await gesture.up();
      await tester.pump();
      expect(values.last, 26.5);
      expect(clicks, values.length);
      expect(dial!.states, isNot(contains(WidgetState.dragged)));
    });

    testWidgets('right to left the arc runs the other way', (tester) async {
      final values = <double>[];
      await tester.pumpWidget(
        host(onChanged: values.add, direction: TextDirection.rtl),
      );
      expect(dial!.startAngle, closeTo(math.pi / 4, 1e-9));
      expect(dial!.sweepAngle, closeTo(-3 * math.pi / 2, 1e-9));
      final c = tester.getCenter(find.byType(RawDialPicker));
      await tester.tapAt(c + const Offset(80, 0));
      expect(values.last, 13.5);
    });

    testWidgets('keys and the screen reader: a slider', (tester) async {
      final handle = tester.ensureSemantics();
      final values = <double>[];
      await tester.pumpWidget(host(onChanged: values.add));
      final data = tester
          .getSemantics(find.byType(RawDialPicker))
          .getSemanticsData();
      expect(data.label, 'Temperature');
      expect(data.value, '20°');
      expect(data.increasedValue, '20.5°');
      final node = FocusNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        harness(
          Center(
            child: RawDialPicker(
              value: 20,
              min: 10,
              max: 30,
              step: 0.5,
              focusNode: node,
              onChanged: values.add,
              builder: (context, d) {
                dial = d;
                return const SizedBox.square(dimension: 200);
              },
            ),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(values.last, 20.5);
      expect(dial!.valueAngle, closeTo(dial!.angleOf(dial!.value), 1e-9));
      expect(dial!.ticks.first.label, '10');
      handle.dispose();
    });
  });
}
