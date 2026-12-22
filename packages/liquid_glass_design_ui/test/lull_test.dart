import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/lull.dart';

void main() {
  Future<bool> Function(int ms) watch(WidgetTester tester, Lull lull) {
    var come = false;
    lull.next().then((_) => come = true);
    return (ms) async {
      for (var t = 0; t < ms; t += 10) {
        await tester.pump(const Duration(milliseconds: 10));
      }
      return come;
    };
  }

  Future<Lull> start(
    WidgetTester tester, [
    Widget child = const SizedBox.expand(),
  ]) async {
    await tester.pumpWidget(
      Directionality(textDirection: TextDirection.ltr, child: child),
    );
    final lull = Lull();
    addTearDown(lull.dispose);
    return lull;
  }

  testWidgets(
    'comes at once while nobody does anything, also under a moving mouse',
    (tester) async {
      final after = watch(tester, await start(tester)),
          mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(10, 10));
      await mouse.moveTo(const Offset(60, 10));
      expect(await after(60), true);
    },
  );

  testWidgets('waits as long as something is pressed, and a moment longer', (
    tester,
  ) async {
    final after = watch(tester, await start(tester)),
        finger = await tester.startGesture(const Offset(50, 50));
    expect(await after(5000), false);
    await finger.up();
    expect(await after(300), false);
    expect(await after(200), true);
  });

  testWidgets('waits until a thrown list has come to rest', (tester) async {
    final lull = await start(
      tester,
      ListView(
        children: [for (var i = 0; i < 400; i++) const SizedBox(height: 60)],
      ),
    );
    await tester.fling(find.byType(ListView), const Offset(0, -300), 3000);
    final after = watch(tester, lull);
    expect(await after(900), false);
    expect(tester.binding.hasScheduledFrame, true);
    await tester.pumpAndSettle();
    expect(await after(500), true);
  });

  testWidgets('waits while somebody types or turns the wheel', (tester) async {
    final after = watch(tester, await start(tester)),
        mouse = TestPointer(7, PointerDeviceKind.mouse)
          ..hover(const Offset(50, 50));
    for (var i = 0; i < 6; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      expect(await after(200), false);
      await tester.sendEventToBinding(mouse.scroll(const Offset(0, 20)));
      expect(await after(200), false);
    }
    expect(await after(300), true);
  });

  testWidgets('a spinner does not hold it up for ever', (tester) async {
    final after = watch(tester, await start(tester, const _Spinner()));
    expect(await after(1000), false);
    expect(await after(2000), true);
  });
}

class _Spinner extends StatefulWidget {
  const _Spinner();

  @override
  State<_Spinner> createState() => _SpinnerState();
}

class _SpinnerState extends State<_Spinner>
    with SingleTickerProviderStateMixin {
  late final _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..repeat();

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      RotationTransition(turns: _turn, child: const SizedBox.expand());
}
