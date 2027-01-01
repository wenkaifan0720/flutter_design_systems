// Toasts stand apart, and make room for one another without a jump.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _gap = 12.0, _height = 40.0;

void main() {
  late RawToasterState toaster;

  Future<void> show(
    WidgetTester tester, {
    double gap = _gap,
    AlignmentGeometry alignment = AlignmentDirectional.bottomCenter,
    bool reduceMotion = false,
  }) => tester.pumpWidget(
    harness(
      const SizedBox.expand(),
      reduceMotion: reduceMotion,
      wrap: (context, navigator) => RawToaster(
        gap: gap,
        alignment: alignment,
        constraints: const BoxConstraints.tightFor(width: 300),
        toastBuilder: (context, details) => SizedBox(
          key: ValueKey(details.toast.message),
          height: _height,
          child: Text(details.toast.message),
        ),
        child: Builder(
          builder: (context) {
            toaster = RawToaster.of(context);
            return navigator!;
          },
        ),
      ),
    ),
  );

  RawToastController add(String name) =>
      toaster.show(RawToast(message: name, duration: null));

  Rect at(WidgetTester tester, String name) =>
      tester.getRect(find.byKey(ValueKey(name)));

  // The tops of the toast [name] in each frame until all is still.
  Future<List<double>> tops(WidgetTester tester, String name) async {
    final tops = [at(tester, name).top];
    for (var i = 0; i < 90; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      tops.add(at(tester, name).top);
    }
    return tops;
  }

  double longestStep(List<double> tops) =>
      [for (var i = 1; i < tops.length; i++) (tops[i] - tops[i - 1]).abs()]
          .reduce((a, b) => a > b ? a : b);

  testWidgets('two toasts stand the gap apart', (tester) async {
    await show(tester);
    add('one');
    await tester.pumpAndSettle();
    final alone = at(tester, 'one');
    add('two');
    await tester.pumpAndSettle();
    expect(at(tester, 'two'), alone);
    expect(at(tester, 'two').top - at(tester, 'one').bottom, _gap);
  });

  testWidgets('without a gap they touch', (tester) async {
    await show(tester, gap: 0);
    add('one');
    add('two');
    await tester.pumpAndSettle();
    expect(at(tester, 'two').top, at(tester, 'one').bottom);
  });

  for (final top in [false, true]) {
    final side = top ? 'top' : 'bottom';
    final alignment = top
        ? AlignmentDirectional.topCenter
        : AlignmentDirectional.bottomCenter;

    testWidgets('one makes room as another opens, at the $side', (
      tester,
    ) async {
      await show(tester, alignment: alignment);
      add('one');
      await tester.pumpAndSettle();
      add('two');
      await tester.pump();
      final first = at(tester, 'two').top;
      final moved = await tops(tester, 'one');
      expect(longestStep(moved), lessThan(_height / 2));
      expect(
        moved.first - moved.last,
        top ? 0 : moreOrLessEquals(_height + _gap, epsilon: 0.01),
      );
      // Only what opens it moves the newer one.
      if (!top) expect(first, at(tester, 'two').top);
    });

    for (final name in ['one', 'two', 'three']) {
      testWidgets('the others close up as $name leaves, at the $side', (
        tester,
      ) async {
        await show(tester, alignment: alignment);
        final toasts = {
          for (final name in ['one', 'two', 'three']) name: add(name),
        };
        await tester.pumpAndSettle();
        final rest = toasts.keys.where((other) => other != name).toList();
        toasts[name]!.dismiss();
        await tester.pump();
        final was = {for (final other in rest) other: at(tester, other).top};
        final steps = <double>[];
        for (var i = 0; i < 90; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          for (final other in rest) {
            final top = at(tester, other).top;
            steps.add((top - was[other]!).abs());
            was[other] = top;
          }
        }
        expect(find.byKey(ValueKey(name)), findsNothing);
        expect(steps.reduce((a, b) => a > b ? a : b), lessThan(_height / 2));
        expect(at(tester, rest.last).top - at(tester, rest.first).bottom, _gap);
      });
    }
  }

  testWidgets('one that is swiped away takes its gap along', (tester) async {
    await show(tester);
    add('one');
    add('two');
    await tester.pumpAndSettle();
    await tester.fling(
      find.byKey(const ValueKey('two')),
      const Offset(300, 0),
      2000,
    );
    await tester.pump();
    final moved = await tops(tester, 'one');
    expect(find.byKey(const ValueKey('two')), findsNothing);
    expect(
      moved.last - moved.first,
      moreOrLessEquals(_height + _gap, epsilon: 0.01),
    );
    expect(longestStep(moved), lessThan(_height / 2));
  });

  testWidgets('with Reduce Motion the others change places at once', (
    tester,
  ) async {
    await show(tester, reduceMotion: true);
    add('one');
    await tester.pumpAndSettle();
    final before = at(tester, 'one').top;
    add('two');
    await tester.pump();
    expect(before - at(tester, 'one').top, _height + _gap);
  });
}
