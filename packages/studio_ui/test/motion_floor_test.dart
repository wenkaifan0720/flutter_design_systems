// The family's motion floors (motion/UX study): the springs under a press, a
// hover, a toggle, a tab's lit bar and a chosen row settle within about
// 150 ms, with no overshoot; a plain toast stays at least 4 s and one with an
// action at least 10 s. The MOTION and TOAST lines are the READY's numbers.
import 'package:flutter/physics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

// The last moment a spring from 0 to 1 stands more than 1% from rest, and
// how far past 1 it ever goes.
({double ms, double overshoot}) _settle(double stiffness, double ratio) {
  final sim = SpringSimulation(
    SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: stiffness,
      ratio: ratio,
    ),
    0,
    1,
    0,
  );
  var last = 0.0;
  var peak = 0.0;
  for (var t = 0.0; t < 2; t += 0.0002) {
    final x = sim.x(t);
    if ((x - 1).abs() > 0.01) last = t;
    if (x - 1 > peak) peak = x - 1;
  }
  return (ms: last * 1000, overshoot: peak);
}

void main() {
  test('frequent controls\' springs settle within about 150 ms', () {
    final springs = {
      'press': (StudioMotion.pressStiffness, StudioMotion.dampingRatio, true),
      'throw': (StudioMotion.throwStiffness, StudioMotion.dampingRatio, true),
      'move': (StudioMotion.moveStiffness, StudioMotion.dampingRatio, true),
      'lamp': (StudioMotion.lampStiffness, StudioMotion.dampingRatio, true),
      'detent': (
        StudioMotion.detentStiffness,
        StudioMotion.detentDampingRatio,
        false,
      ),
      'overlay': (
        StudioMotion.overlayStiffness,
        StudioMotion.dampingRatio,
        false,
      ),
    };
    for (final MapEntry(key: name, value: (k, zeta, frequent))
        in springs.entries) {
      final s = _settle(k, zeta);
      // ignore: avoid_print
      print(
        'MOTION|$name|k ${k.round()}|zeta $zeta|'
        '${s.ms.toStringAsFixed(1)} ms|overshoot '
        '${(s.overshoot * 100).toStringAsFixed(1)}%',
      );
      if (frequent) {
        expect(s.ms, lessThanOrEqualTo(150), reason: name);
        expect(s.overshoot, 0, reason: name);
      }
    }
  });

  Future<BuildContext> pumpApp(WidgetTester tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      StudioApp(
        home: Builder(
          builder: (c) {
            context = c;
            return const StudioScreen(body: SizedBox());
          },
        ),
      ),
    );
    return context;
  }

  // How long [message] stands from the show, in steps of 100 ms.
  Future<int> shownFor(WidgetTester tester, String message) async {
    await tester.pump();
    var ms = 0;
    while (find.text(message).evaluate().isNotEmpty && ms < 30000) {
      await tester.pump(const Duration(milliseconds: 100));
      ms += 100;
    }
    return ms;
  }

  testWidgets('a plain toast stays at least 4 s, a shorter time lengthened', (
    tester,
  ) async {
    final context = await pumpApp(tester);
    showStudioToast(context, 'Saved');
    final plain = await shownFor(tester, 'Saved');
    showStudioToast(context, 'Copied', duration: const Duration(seconds: 1));
    final short = await shownFor(tester, 'Copied');
    // ignore: avoid_print
    print('TOAST|plain|$plain ms on screen|asked 1 s: $short ms');
    expect(plain, greaterThanOrEqualTo(4000));
    expect(short, greaterThanOrEqualTo(4000));
    await tester.pumpAndSettle();
  });

  testWidgets('a toast with an action stays at least 10 s', (tester) async {
    final context = await pumpApp(tester);
    showStudioToast(
      context,
      'Marker added',
      actionLabel: 'Undo',
      onAction: () {},
    );
    final action = await shownFor(tester, 'Marker added');
    showStudioToast(
      context,
      'Take deleted',
      actionLabel: 'Undo',
      onAction: () {},
      duration: const Duration(seconds: 12),
    );
    final longer = await shownFor(tester, 'Take deleted');
    // ignore: avoid_print
    print('TOAST|action|$action ms on screen|asked 12 s: $longer ms');
    expect(action, greaterThanOrEqualTo(10000));
    expect(longer, greaterThanOrEqualTo(12000));
    await tester.pumpAndSettle();
  });

  testWidgets('a toast asked to stay stays until dismissed', (tester) async {
    final context = await pumpApp(tester);
    final handle = showStudioToast(context, 'Recording', duration: null);
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));
    expect(find.text('Recording'), findsOneWidget);
    handle.dismiss();
    await tester.pumpAndSettle();
    expect(find.text('Recording'), findsNothing);
  });
}
