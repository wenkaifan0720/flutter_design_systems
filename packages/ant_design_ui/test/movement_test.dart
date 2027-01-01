// What opens and closes keeps to the original's times and curves.
import 'dart:math' as math;

import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _outQuint = Cubic(0.23, 1, 0.32, 1),
    _inQuint = Cubic(0.755, 0.05, 0.855, 0.06);
const _outCirc = Cubic(0.08, 0.82, 0.17, 1),
    _inOutCirc = Cubic(0.78, 0.14, 0.15, 0.86);
const _inOut = Cubic(0.645, 0.045, 0.355, 1);

Duration _ms(int time) => Duration(milliseconds: time);

void main() {
  late BuildContext page;

  Future<void> open(WidgetTester tester, [Widget? child]) async {
    await tester.pumpWidget(
      AntApp(
        home: Builder(
          builder: (context) {
            page = context;
            return Center(child: child);
          },
        ),
      ),
    );
  }

  double shown(WidgetTester tester, String words) => tester
      .widget<Opacity>(
        find
            .ancestor(of: find.text(words).last, matching: find.byType(Opacity))
            .first,
      )
      .opacity;

  // Holds what is seen each fifth of [time] against [curve].
  Future<void> follows(
    WidgetTester tester,
    int time,
    double Function(double t) curve,
    double Function() seen,
  ) async {
    await tester.pump();
    for (var i = 1; i < 5; i++) {
      await tester.pump(_ms(time ~/ 5));
      expect(seen(), moreOrLessEquals(curve(i / 5), epsilon: 0.01));
    }
  }

  testWidgets('a list', (tester) async {
    await open(
      tester,
      AntDropdown(
        items: [AntDropdownItem(label: 'Archive', onPressed: () {})],
        builder: (context, list) =>
            AntButton(onPressed: list.toggle, child: const Text('More')),
      ),
    );
    await tester.tap(find.text('More'));
    await follows(
      tester,
      200,
      _outQuint.transform,
      () => shown(tester, 'Archive'),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await follows(
      tester,
      200,
      (t) => 1 - _inQuint.transform(t),
      () => shown(tester, 'Archive'),
    );
    await tester.pump(_ms(60));
    await tester.pump();
    expect(find.text('Archive'), findsNothing);
  });

  testWidgets('a dialog', (tester) async {
    await open(tester);
    showAntModal<void>(
      context: page,
      builder: (_) => const AntModal(title: Text('Share'), child: Text('All')),
    ).ignore();
    await follows(
      tester,
      300,
      _outCirc.transform,
      () => shown(tester, 'Share'),
    );
    await tester.pumpAndSettle();
    Navigator.of(page).pop();
    await follows(
      tester,
      200,
      (t) => 1 - _inOutCirc.transform(t),
      () => shown(tester, 'Share'),
    );
    await tester.pump(_ms(60));
    await tester.pump();
    expect(find.text('Share'), findsNothing);
  });

  testWidgets('a message', (tester) async {
    await open(tester);
    showAntMessage(page, const Text('Saved'));
    await follows(tester, 200, _inOut.transform, () => shown(tester, 'Saved'));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('a drawer', (tester) async {
    await open(tester);
    showAntDrawer<void>(
      context: page,
      builder: (_) => const Text('Harbour film'),
    ).ignore();
    double way() => (800 - tester.getTopLeft(find.byType(AntDrawer)).dx) / 378;
    await follows(tester, 300, Curves.ease.transform, way);
    await tester.pumpAndSettle();
    Navigator.of(page).pop();
    // In the last part of its way it goes further, until its shadow is out of the
    // window too.
    double closes(double t) {
      final left = 1 - Curves.ease.transform(t);
      final end = math.max(0, 1 - left / 0.15);
      return left - 56 * end * end / 378;
    }

    await follows(tester, 300, closes, way);
    await tester.pump(_ms(80));
    await tester.pump();
    expect(find.byType(AntDrawer), findsNothing);
  });
}
