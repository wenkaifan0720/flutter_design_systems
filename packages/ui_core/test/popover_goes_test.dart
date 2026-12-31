// A popover that closes goes once nothing more can be seen of it, and doesn't stand still until its spring has ended.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

const _key = ValueKey('surface');

Widget _app({
  required Widget Function(RawPopoverInfo info, Widget child) moved,
  RawMotion? motion,
  RawMotionMode mode = RawMotionMode.full,
}) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: RawMotionScope(
    mode: mode,
    child: Align(
      alignment: Alignment.topCenter,
      child: RawPopover(
        motion: motion,
        placement: const RawPopoverPlacement(matchAnchorWidth: false),
        anchorBuilder: (context, anchor) => RawButton(
          onPressed: anchor.toggle,
          builder: (context, states, _) => const Text('More'),
        ),
        overlayBuilder: (context, info) => moved(
          info,
          const SizedBox(
            key: _key,
            width: 200,
            height: 300,
            child: Text('Rename'),
          ),
        ),
      ),
    ),
  ),
);

Widget _shifts(RawPopoverInfo info, Widget child, double by) => AnimatedBuilder(
  animation: info.animation,
  builder: (context, child) => Transform.translate(
    offset: Offset(0, -by * (1 - info.animation.value)),
    child: child,
  ),
  child: child,
);

// Opens it, closes it, and says how each frame drew it until it went.
Future<List<double>> _closes(
  WidgetTester tester,
  double Function() read,
) async {
  await tester.tap(find.text('More'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('More'));
  final seen = <double>[];
  for (var i = 0; i < 100; i++) {
    await tester.pump(const Duration(milliseconds: 8));
    if (find.byKey(_key).evaluate().isEmpty) return seen;
    seen.add(read());
  }
  return seen;
}

void main() {
  double top(WidgetTester tester) => tester.getTopLeft(find.byKey(_key)).dy;

  for (final (name, by) in [('a short way', 6.0), ('a long way', 300.0)]) {
    testWidgets('$name: it goes with at most half a pixel left', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(moved: (info, child) => _shifts(info, child, by)),
      );
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      final open = top(tester);
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      final seen = await _closes(tester, () => top(tester));
      expect(open - by - seen.last, inInclusiveRange(-0.5, 0.5));
      // Over a long way it is seen for as long as before.
      final still = seen.where((y) => (y - (open - by)).abs() < 0.12).length;
      expect(
        still,
        lessThanOrEqualTo(2),
        reason: 'It stood there for $still frames of 8 ms.',
      );
    });
  }

  testWidgets('a fade goes once 2 % of it is left', (tester) async {
    late RawPopoverInfo at;
    await tester.pumpWidget(
      _app(
        moved: (info, child) {
          at = info;
          return FadeTransition(opacity: info.animation, child: child);
        },
      ),
    );
    final seen = await _closes(tester, () => at.animation.value);
    expect(seen.last, lessThanOrEqualTo(0.02));
    expect(
      seen.where((opacity) => opacity <= 0.02),
      hasLength(lessThanOrEqualTo(2)),
    );
  });

  testWidgets('a spring that swings back is seen to its end', (tester) async {
    late RawPopoverInfo at;
    await tester.pumpWidget(
      _app(
        motion: const RawMotion.spring(dampingRatio: 0.4, stiffness: 600),
        moved: (info, child) {
          at = info;
          return _shifts(info, child, 6);
        },
      ),
    );
    final seen = await _closes(tester, () => at.animation.value);
    expect(seen.reduce((a, b) => a < b ? a : b), lessThan(-0.2));
    expect(seen.last.abs(), lessThanOrEqualTo(0.02));
  });

  testWidgets('with less motion it goes sooner still', (tester) async {
    await tester.pumpWidget(
      _app(
        mode: RawMotionMode.reduced,
        moved: (info, child) => _shifts(info, child, 6),
      ),
    );
    expect(await _closes(tester, () => 0), hasLength(lessThanOrEqualTo(10)));
  });

  testWidgets('opened again as it closes, it stays', (tester) async {
    await tester.pumpWidget(
      _app(moved: (info, child) => _shifts(info, child, 6)),
    );
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('More'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.byKey(_key), findsOneWidget);
    expect(find.text('Rename').hitTestable(), findsOneWidget);
  });
}
