import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/scrolling_host.dart';

void main() {
  testWidgets('two months stacked in a narrow column still step forward', (
    tester,
  ) async {
    await tester.pumpWidget(
      scrollingHost(
        SizedBox(
          width: 340,
          child: MinimalCalendar(
            firstDate: DateTime(2026),
            lastDate: DateTime(2026, 12, 31),
            value: DateTime(2026, 8, 12),
            onChanged: (_) {},
            months: 2,
          ),
        ),
      ),
    );
    // Stacked, both chevrons stand on the first month's header.
    final next = find.byWidgetPredicate(
      (w) => switch (w) {
        MinimalIconButton(icon: MinimalGlyph(role: RawGlyph.chevronEnd)) =>
          true,
        _ => false,
      },
    );
    expect(next, findsOneWidget);
    expect(tester.widget<MinimalIconButton>(next).onPressed, isNotNull);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.textContaining('August'), findsNothing);
  });

  testWidgets('a month too long for its line at large text takes a second, '
      'over the weekdays', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      scrollingHost(
        SizedBox(
          width: 340,
          child: MinimalCalendar(
            firstDate: DateTime(2026),
            lastDate: DateTime(2026, 12, 31),
            value: DateTime(2026, 9, 12),
            onChanged: (_) {},
          ),
        ),
      ),
    );
    final month = find.text('September 2026');
    expect(
      tester.renderObject<RenderParagraph>(month).didExceedMaxLines,
      isFalse,
    );
    expect(
      tester.getRect(month).bottom,
      lessThanOrEqualTo(tester.getRect(find.text('12')).top),
    );
    expect(tester.takeException(), isNull);
  });
}
