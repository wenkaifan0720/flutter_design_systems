// RawSwitchDrag: a finger or a mouse pushes the thumb of a switch.
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _key = ValueKey('switch');

class _Switch extends StatefulWidget {
  const _Switch({this.enabled = true, required this.log});

  final bool enabled;
  final List<Object?> log;

  @override
  State<_Switch> createState() => _SwitchState();
}

class _SwitchState extends State<_Switch> {
  bool _on = false;

  void _turn(bool value) {
    widget.log.add(value);
    setState(() => _on = value);
  }

  @override
  Widget build(BuildContext context) => RawSwitchDrag(
    value: _on,
    onChanged: widget.enabled ? _turn : null,
    builder: (context, thumb) => RawButton(
      key: _key,
      role: RawButtonRole.toggleSwitch,
      checked: _on,
      onPressed: widget.enabled ? () => _turn(!_on) : null,
      builder: (context, _, _) => SizedBox(
        width: 44,
        height: 24,
        child: Text(thumb.isHeld ? thumb.position.toStringAsFixed(2) : 'rest'),
      ),
    ),
  );
}

// Pushes slowly by [dx], after the first pixels that a pointer needs to begin.
Future<TestGesture> _push(
  WidgetTester tester,
  double dx, {
  PointerDeviceKind kind = PointerDeviceKind.touch,
}) async {
  final pointer = await tester.startGesture(
    tester.getCenter(find.byKey(_key)),
    kind: kind,
  );
  await pointer.moveBy(Offset(20 * dx.sign, 0));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    await pointer.moveBy(Offset(dx / 4, 0));
  }
  await tester.pump(const Duration(milliseconds: 200));
  return pointer;
}

Future<void> _show(
  WidgetTester tester,
  _Switch it, {
  TextDirection direction = TextDirection.ltr,
}) => tester.pumpWidget(harness(Center(child: it), textDirection: direction));

void main() {
  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    testWidgets('${kind.name}: past the middle turns it, a shorter push goes '
        'back', (tester) async {
      final log = <Object?>[];
      await _show(tester, _Switch(log: log));
      final short = await _push(tester, 8, kind: kind);
      expect(find.text('0.40'), findsOneWidget);
      await short.up();
      await tester.pump();
      expect(find.text('rest'), findsOneWidget);
      expect(log, isEmpty);
      final far = await _push(tester, 60, kind: kind);
      expect(find.text('1.00'), findsOneWidget);
      expect(log, isEmpty, reason: 'It turns when the pointer lets go.');
      await far.up();
      await tester.pump();
      expect(log, [true]);
      final back = await _push(tester, -12, kind: kind);
      await back.up();
      await tester.pump();
      expect(log, [true, false]);
    });
  }

  testWidgets('a throw turns it before the middle', (tester) async {
    final log = <Object?>[];
    await _show(tester, _Switch(log: log));
    await tester.timedDrag(
      find.byKey(_key),
      const Offset(24, 0),
      const Duration(milliseconds: 40),
    );
    await tester.pump();
    expect(log, [true]);
    await tester.timedDrag(
      find.byKey(_key),
      const Offset(24, 0),
      const Duration(milliseconds: 40),
    );
    await tester.pump();
    expect(log, [true]);
  });

  testWidgets('right to left it turns on to the left', (tester) async {
    final log = <Object?>[];
    await _show(tester, _Switch(log: log), direction: TextDirection.rtl);
    await (await _push(tester, 15)).up();
    expect(log, isEmpty);
    await (await _push(tester, -15)).up();
    expect(log, [true]);
  });

  testWidgets('a tap turns it once, and a disabled one does nothing', (
    tester,
  ) async {
    final log = <Object?>[];
    await _show(tester, _Switch(log: log));
    await tester.tap(find.byKey(_key));
    expect(log, [true]);
    log.clear();
    await _show(tester, _Switch(enabled: false, log: log));
    final push = await _push(tester, 60);
    expect(find.text('rest'), findsOneWidget);
    await push.up();
    expect(log, isEmpty);
  });

  testWidgets('a push may begin where the track draws nothing', (tester) async {
    final log = <bool>[];
    await tester.pumpWidget(
      harness(
        Center(
          child: RawSwitchDrag(
            key: _key,
            value: false,
            onChanged: log.add,
            builder: (context, thumb) => const SizedBox(width: 44, height: 24),
          ),
        ),
      ),
    );
    await (await _push(tester, 15)).up();
    expect(log, [true]);
  });

  testWidgets('in a list a pull down scrolls, and the switch stays', (
    tester,
  ) async {
    final log = <Object?>[];
    final list = ScrollController();
    addTearDown(list.dispose);
    await tester.pumpWidget(
      harness(
        ListView(
          controller: list,
          children: [
            const SizedBox(height: 200),
            Align(child: _Switch(log: log)),
            const SizedBox(height: 2000),
          ],
        ),
      ),
    );
    await tester.drag(find.byKey(_key), const Offset(10, -120));
    await tester.pump();
    expect(list.offset, greaterThan(50));
    expect(log, isEmpty);
  });
}
