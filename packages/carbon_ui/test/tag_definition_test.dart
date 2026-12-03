// A read-only tag whose words don't fit shows them whole as Carbon's
// definition tooltip does (Carbon React wraps a truncated tag's label in a
// DefinitionTooltip): its words become a tab stop, keyboard focus or a press
// opens a high-contrast note under them (background-inverse, at most 176
// wide, its caret's tip 4 under the words), Escape or a second press closes
// it; a hover alone opens nothing. A tag whose words fit stays out of the
// tab order and opens nothing.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';

const _long = 'Tag content with a long text description';

void main() {
  Future<void> pumpTags(WidgetTester tester) => pumpCarbon(
    tester,
    const Wrap(
      spacing: 8,
      children: [
        CarbonTag(label: Text(_long), type: CarbonTagType.red),
        CarbonTag(label: Text('Short'), type: CarbonTagType.blue),
      ],
    ),
    width: 800,
  );

  Finder notes() => find.text(_long);

  testWidgets('keyboard focus opens the note, Escape closes it', (
    tester,
  ) async {
    await pumpTags(tester);
    expect(notes(), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(notes(), findsNWidgets(2));
    final words = tester.getRect(notes().first);
    final note = tester.getRect(notes().last);
    expect(note.top, greaterThan(words.bottom));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(notes(), findsOneWidget);
  });

  testWidgets('the note: under the words, background-inverse, 176 at most', (
    tester,
  ) async {
    await pumpTags(tester);
    await tester.tap(find.byType(CarbonTag).first);
    await tester.pumpAndSettle();
    expect(notes(), findsNWidgets(2));
    final tag = tester.getRect(find.byType(CarbonTag).first);
    final plane = find
        .ancestor(of: notes().last, matching: find.byType(DecoratedBox))
        .first;
    final box = tester.getRect(plane);
    expect(box.width, lessThanOrEqualTo(176));
    // Caret 6 under a 4 gap under the words' line (4 down a 24 tag, 16 high).
    expect(box.top, moreOrLessEquals(tag.top + 4 + 16 + 4 + 6, epsilon: 1));
    expect(box.center.dx, moreOrLessEquals(tag.center.dx, epsilon: 1));
    final c = CarbonTheme.of(tester.element(find.byType(CarbonTag).first))
        .colors;
    final fill =
        (tester.widget<DecoratedBox>(plane).decoration as BoxDecoration).color;
    expect(fill, c.backgroundInverse);
    // A second press closes it.
    await tester.tap(find.byType(CarbonTag).first);
    await tester.pumpAndSettle();
    expect(notes(), findsOneWidget);
  });

  testWidgets('a hover alone opens nothing', (tester) async {
    await pumpTags(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.byType(CarbonTag).first));
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(notes(), findsOneWidget);
  });

  testWidgets('a tag whose words fit is no tab stop and opens nothing', (
    tester,
  ) async {
    await pumpCarbon(
      tester,
      const CarbonTag(label: Text('Short'), type: CarbonTagType.blue),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final focus = FocusManager.instance.primaryFocus?.context;
    expect(
      focus == null ||
          find
              .descendant(
                of: find.byType(CarbonTag),
                matching: find.byWidget(focus.widget),
              )
              .evaluate()
              .isEmpty,
      isTrue,
    );
    await tester.tap(find.byType(CarbonTag));
    await tester.pumpAndSettle();
    expect(find.text('Short'), findsOneWidget);
  });
}
