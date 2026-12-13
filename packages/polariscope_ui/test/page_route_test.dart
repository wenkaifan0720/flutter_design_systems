import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'support.dart';

void main() {
  // A page slides in on its own stage; nothing on it is ever drawn through a
  // fade (the material would need its translucent program).
  testWidgets('a pushed page slides in on its stage, never fading', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) => PolariscopeButton(
            onPressed: () => Navigator.of(context).push(
              PolariscopePageRoute<void>(
                builder: (_) => const Center(child: Text('Second')),
              ),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    final second = find.text('Second');
    expect(second, findsOneWidget);
    expect(
      find.ancestor(of: second, matching: find.byType(FadeTransition)),
      findsNothing,
    );
    final x = tester.getCenter(second).dx;
    final width = tester.getSize(find.byType(Navigator)).width;
    expect(x, greaterThan(width / 2), reason: 'still on its way in');
    await tester.pumpAndSettle();
    expect(tester.getCenter(second).dx, closeTo(width / 2, 0.5));
    final stage = PolariscopeTheme.of(tester.element(second)).colors.stage;
    expect(
      find.descendant(
        of: find
            .ancestor(of: second, matching: find.byType(SlideTransition))
            .last,
        matching: find.byWidgetPredicate(
          (w) => w is ColoredBox && w.color == stage,
        ),
      ),
      findsOneWidget,
    );
  });
}
