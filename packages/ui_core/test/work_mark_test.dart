// A mark for work: six states that pass into each other, said in words.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// The part in a bare app, moving or with Reduce Motion.
Widget _host(Widget child, {bool still = false, TextDirection? direction}) =>
    MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Directionality(
        textDirection: direction ?? TextDirection.ltr,
        child: DefaultTextStyle(
          style: const TextStyle(fontSize: 10, height: 1),
          child: Center(child: child),
        ),
      ),
    );

void main() {
  late RawWorkMarkDetails details;
  Widget mark(RawWorkState state, {bool still = false, String? label}) => _host(
    still: still,
    RawWorkMark(
      state: state,
      semanticLabel: label,
      motion: const RawMotion.timed(
        duration: Duration(milliseconds: 200),
        curve: Curves.linear,
      ),
      builder: (context, d) {
        details = d;
        return const SizedBox.square(dimension: 20);
      },
    ),
  );
  double all() => RawWorkState.values.fold(0, (n, s) => n + details.shareOf(s));

  testWidgets('a change passes from the old state to the new', (tester) async {
    await tester.pumpWidget(mark(RawWorkState.waiting));
    expect(details.shareOf(RawWorkState.waiting), 1);
    await tester.pumpWidget(mark(RawWorkState.done));
    expect(details.shareOf(RawWorkState.waiting), 1, reason: 'no jump');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(details.shareOf(RawWorkState.done), closeTo(.5, .02));
    final half = details.shareOf(RawWorkState.done);
    await tester.pumpWidget(mark(RawWorkState.failed));
    expect(details.shareOf(RawWorkState.done), closeTo(half, .02));
    expect(all(), closeTo(1, .001));
    await tester.pumpAndSettle();
    expect(details.shareOf(RawWorkState.failed), 1);
    expect(all(), 1);
  });

  testWidgets('it turns only while work is under way', (tester) async {
    await tester.pumpWidget(mark(RawWorkState.waiting));
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(mark(RawWorkState.working));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 400));
    expect(details.turn, greaterThan(0));
    await tester.pumpWidget(mark(RawWorkState.paused));
    await tester.pumpAndSettle();
    final held = details.turn;
    expect(held, greaterThan(0), reason: 'held where it is');
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(mark(RawWorkState.done));
    await tester.pumpAndSettle();
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('in a browser a small one takes 30 frames a second, a large one '
      'all, one out of sight none', (tester) async {
    RawLoop.onWeb = true;
    addTearDown(() => RawLoop.onWeb = kIsWeb);
    Future<int> frames() async {
      var asked = 0;
      for (var i = 0; i < 60; i++) {
        await tester.binding.delayed(const Duration(microseconds: 16667));
        if (!tester.binding.hasScheduledFrame) continue;
        asked++;
        await tester.pump();
      }
      return asked;
    }

    final off = ValueNotifier(false), across = ValueNotifier(20.0);
    addTearDown(off.dispose);
    addTearDown(across.dispose);
    await tester.pumpWidget(
      _host(
        ValueListenableBuilder(
          valueListenable: off,
          builder: (context, off, child) =>
              Offstage(offstage: off, child: child),
          child: RawWorkMark(
            state: RawWorkState.working,
            builder: (context, details) => ValueListenableBuilder(
              valueListenable: across,
              builder: (context, across, _) => CustomPaint(
                size: Size.square(across),
                painter: _Turned(details),
              ),
            ),
          ),
        ),
      ),
    );
    await frames();
    expect(await frames(), inInclusiveRange(29, 30));
    across.value = 80;
    await frames();
    expect(await frames(), 60);
    across.value = 20;
    await frames();
    expect(await frames(), inInclusiveRange(29, 30));
    off.value = true;
    await frames();
    expect(await frames(), 0);
    off.value = false;
    await tester.pump();
    expect(await frames(), inInclusiveRange(28, 31));
  });

  testWidgets('Reduce Motion: nothing turns', (tester) async {
    await tester.pumpWidget(mark(RawWorkState.working, still: true));
    await tester.pump(const Duration(milliseconds: 300));
    expect(details.turn, 0);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pumpWidget(mark(RawWorkState.done, still: true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 160));
    expect(details.shareOf(RawWorkState.done), 1);
  });

  testWidgets('it says its state, or what it is told, or nothing', (
    tester,
  ) async {
    const words = DefaultRawWidgetsLocalizations();
    final handle = tester.ensureSemantics();
    for (final state in RawWorkState.values) {
      await tester.pumpWidget(mark(state));
      expect(find.bySemanticsLabel(words.workStateLabel(state)), findsOne);
    }
    await tester.pumpWidget(mark(RawWorkState.done, label: 'Sent'));
    expect(find.bySemanticsLabel('Sent'), findsOne);
    await tester.pumpWidget(mark(RawWorkState.done, label: ''));
    expect(find.bySemanticsLabel(RegExp('.')), findsNothing);
    handle.dispose();
  });
}

class _Turned extends CustomPainter {
  _Turned(this.details) : super(repaint: details.repaint);

  final RawWorkMarkDetails details;

  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawArc(Offset.zero & size, details.turn * 6.28, 1, true, Paint());

  @override
  bool shouldRepaint(_Turned old) => old.details != details;
}
