import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

// A row over the keyboard, as iOS 27.2's .keyboard placement on an iPhone 17 Pro (402 by 874, safe area 62 and 34): with the keyboard up
// from 546 the row is 498 to 546, its first button 21 in (its glass 16), 38 by 38 round a symbol of 20, the next 52 on; Done on a circle of
// its own at 343.
void main() {
  setUpAll(loadGlass);

  final first = FocusNode(), second = FocusNode(), elsewhere = FocusNode();
  final a = TextEditingController(),
      b = TextEditingController(),
      c = TextEditingController();
  late EdgeInsets told;

  Future<void> show(
    WidgetTester t, {
    double keyboard = 328,
    TargetPlatform platform = TargetPlatform.iOS,
    TextDirection way = TextDirection.ltr,
    Size size = const Size(402, 874),
    FakeViewPadding padding = const FakeViewPadding(top: 62, bottom: 34),
    VoidCallback? onBold,
  }) async {
    t.view
      ..physicalSize = size * 3
      ..devicePixelRatio = 3
      ..padding = FakeViewPadding(
        left: padding.left * 3,
        top: padding.top * 3,
        right: padding.right * 3,
        bottom: padding.bottom * 3,
      )
      ..viewInsets = FakeViewPadding(bottom: keyboard * 3);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: GlassApp(
          home: Directionality(
            textDirection: way,
            child: Column(
              children: [
                const SizedBox(height: 120),
                GlassTextField(
                  controller: c,
                  focusNode: elsewhere,
                  hintText: 'Elsewhere',
                ),
                Expanded(
                  child: GlassKeyboardToolbar(
                    semanticLabel: 'Formatting',
                    items: [
                      GlassButtonGroup(
                        items: [
                          for (final name in ['Bold', 'Italic', 'List'])
                            GlassBarItem(
                              icon: const SizedBox.square(dimension: 20),
                              semanticLabel: name,
                              onPressed: name == 'Bold' && onBold != null
                                  ? onBold
                                  : () {},
                            ),
                        ],
                      ),
                      const GlassBarSpacer(),
                      GlassButtonGroup(
                        items: [
                          GlassBarItem(
                            icon: const SizedBox.square(dimension: 20),
                            semanticLabel: 'Done',
                            onPressed: () =>
                                FocusManager.instance.primaryFocus?.unfocus(),
                          ),
                        ],
                      ),
                    ],
                    child: Builder(
                      builder: (context) {
                        told = MediaQuery.viewInsetsOf(context);
                        return Column(
                          children: [
                            GlassTextField(
                              controller: a,
                              focusNode: first,
                              hintText: 'Name',
                            ),
                            GlassTextField(
                              controller: b,
                              focusNode: second,
                              hintText: 'Place',
                            ),
                            // One that keeps its words and focus to itself.
                            const GlassTextField(hintText: 'Note'),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Finder done() => find.bySemanticsLabel('Done');

  // Sets the keyboard's height.
  Future<void> keys(WidgetTester t, double keyboard) async {
    t.view.viewInsets = FakeViewPadding(bottom: keyboard * 3);
    await t.pumpAndSettle();
  }

  double row(WidgetTester t) => t.getRect(done()).center.dy;

  testWidgets('a field inside: the row on the keyboard, as Apple\'s', (
    t,
  ) async {
    await show(t);
    expect(done(), findsNothing);
    first.requestFocus();
    await t.pumpAndSettle();
    final bold = t.getRect(find.bySemanticsLabel('Bold')),
        italic = t.getRect(find.bySemanticsLabel('Italic')),
        end = t.getRect(done());
    expect(bold.left, moreOrLessEquals(21, epsilon: .05));
    expect(italic.left - bold.left, moreOrLessEquals(52, epsilon: .05));
    expect(bold.height, moreOrLessEquals(38, epsilon: .05));
    expect(end.right, moreOrLessEquals(402 - 21, epsilon: .05));
    // Its glass from 498 to 546, on the keyboard's top.
    expect(bold.center.dy, moreOrLessEquals(522, epsilon: .05));
  });

  testWidgets('a field that keeps its own words keeps them, and the focus, '
      'as the row comes', (t) async {
    await show(t);
    final note = find.byType(EditableText).last,
        before = t.state<EditableTextState>(note);
    await t.tap(find.text('Note'));
    t.testTextInput.enterText('Hill');
    await t.pumpAndSettle();
    expect(done(), findsOneWidget);
    // The same field, never built anew under the row.
    expect(t.state<EditableTextState>(note), same(before));
    expect(find.text('Hill'), findsOneWidget);
    expect(before.widget.focusNode.hasFocus, isTrue);
  });

  testWidgets('up from the foot with the keyboard, and down and out with it, '
      'as Apple\'s', (t) async {
    await show(t, keyboard: 0);
    first.requestFocus();
    await t.pumpAndSettle();
    // With no keyboard at the foot over the safe area, and never under it while the field is typed in.
    expect(row(t), moreOrLessEquals(874 - 34 - 24, epsilon: .05));
    await keys(t, 10);
    expect(row(t), moreOrLessEquals(874 - 34 - 24, epsilon: .05));
    await keys(t, 200);
    expect(row(t), moreOrLessEquals(874 - 200 - 24, epsilon: .05));
    // Let go, it rides down with the keyboard, past the foot, and out.
    first.unfocus();
    await t.pumpAndSettle();
    await keys(t, 10);
    expect(row(t), moreOrLessEquals(874 - 10 - 24, epsilon: .05));
    await keys(t, 0);
    expect(done(), findsNothing);
  });

  testWidgets('on a phone on its side as low as a bar at the top, 10 from the '
      'safe area, as Apple\'s', (t) async {
    // iOS 27.2 on its side: safe area 62 at the sides and 21 at the foot; the keyboard up from 178, the row 134 to 178, its first button at
    // 76 (its glass at 71.3), 36 by 36, the next 52 on; Done ending at 798.
    await show(
      t,
      size: const Size(874, 402),
      padding: const FakeViewPadding(left: 62, right: 62, bottom: 21),
      keyboard: 224,
    );
    first.requestFocus();
    await t.pumpAndSettle();
    final bold = t.getRect(find.bySemanticsLabel('Bold')),
        italic = t.getRect(find.bySemanticsLabel('Italic'));
    expect(bold.height, moreOrLessEquals(36, epsilon: .05));
    expect(bold.left, moreOrLessEquals(76, epsilon: .05));
    expect(italic.left - bold.left, moreOrLessEquals(52, epsilon: .05));
    expect(t.getRect(done()).right, moreOrLessEquals(798, epsilon: .05));
    expect(bold.center.dy, moreOrLessEquals(156, epsilon: .05));
  });

  // iPadOS 27.2 on an iPad Pro 11-inch: glass 826 to 870 on a keyboard up from 870, 20 from both sides.
  testWidgets('on an iPad 44 high, 20 from the sides', (t) async {
    await show(
      t,
      size: const Size(834, 1210),
      padding: const FakeViewPadding(top: 32, bottom: 20),
      keyboard: 340,
    );
    first.requestFocus();
    await t.pumpAndSettle();
    final groups = find.byType(GlassButtonGroup);
    final left = t.getRect(groups.first), right = t.getRect(groups.last);
    expect((left.left, left.top, left.bottom), (20, 826, 870));
    expect((right.right, right.top, right.bottom), (814, 826, 870));
    expect(told.bottom, 340 + 44);
  });

  testWidgets('larger text leaves its buttons as they are, as Apple\'s', (
    t,
  ) async {
    t.platformDispatcher.textScaleFactorTestValue = 3;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await show(t);
    first.requestFocus();
    await t.pumpAndSettle();
    final bold = t.getRect(find.bySemanticsLabel('Bold'));
    expect(bold.height, moreOrLessEquals(38, epsilon: .05));
    expect(bold.left, moreOrLessEquals(21, epsilon: .05));
    expect(row(t), moreOrLessEquals(522, epsilon: .05));
  });

  testWidgets(
    'from one field to the next it stays in every frame; a field outside has none',
    (t) async {
      await show(t);
      first.requestFocus();
      await t.pumpAndSettle();
      second.requestFocus();
      for (var i = 0; i < 20; i++) {
        await t.pump(const Duration(milliseconds: 16));
        expect(done(), findsOneWidget, reason: 'frame $i');
      }
      elsewhere.requestFocus();
      await t.pumpAndSettle();
      expect(done(), findsNothing);
    },
  );

  testWidgets('the page has the row\'s room as the keyboard\'s', (t) async {
    await show(t);
    expect(told.bottom, 328);
    first.requestFocus();
    await t.pumpAndSettle();
    expect(told.bottom, 328 + 48);
  });

  testWidgets(
    'with a keyboard of keys, none comes up: the row at the foot over the safe area',
    (t) async {
      await show(t, keyboard: 0);
      first.requestFocus();
      await t.pumpAndSettle();
      expect(
        t.getRect(find.bySemanticsLabel('Bold')).center.dy,
        moreOrLessEquals(874 - 34 - 24, epsilon: .05),
      );
      expect(told.bottom, 34 + 48);
    },
  );

  testWidgets('with a Mac\'s sizes there is no row', (t) async {
    await show(t, platform: TargetPlatform.macOS, keyboard: 0);
    first.requestFocus();
    await t.pumpAndSettle();
    expect(done(), findsNothing);
  });

  testWidgets('right to left, Done at the start\'s other end, mirrored', (
    t,
  ) async {
    await show(t, way: TextDirection.rtl);
    first.requestFocus();
    await t.pumpAndSettle();
    expect(
      t.getRect(find.bySemanticsLabel('Bold')).right,
      moreOrLessEquals(402 - 21, epsilon: .05),
    );
    expect(t.getRect(done()).left, moreOrLessEquals(21, epsilon: .05));
  });

  testWidgets(
    'Done lets the field go, and the row goes down with the keyboard',
    (t) async {
      await show(t);
      first.requestFocus();
      await t.pumpAndSettle();
      await t.tap(done());
      await t.pump();
      expect(first.hasFocus, isFalse);
      t.view.viewInsets = FakeViewPadding.zero;
      await t.pumpAndSettle();
      expect(done(), findsNothing);
    },
  );

  testWidgets('the keys go from field to field past the row, which stays', (
    t,
  ) async {
    await show(t);
    first.requestFocus();
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pumpAndSettle();
    expect(second.hasFocus, isTrue);
    expect(done(), findsOneWidget);
    // On from the last field inside: to a field again, never to a button of the row.
    for (var i = 0; i < 2; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<EditableText>(),
        isNotNull,
      );
    }
  });

  testWidgets('a click on a button of the row keeps the field and its row', (
    t,
  ) async {
    var bold = 0;
    await show(t, onBold: () => bold++);
    first.requestFocus();
    await t.pumpAndSettle();
    await t.tap(find.bySemanticsLabel('Bold'), kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
    expect(bold, 1);
    expect(first.hasFocus, isTrue);
    expect(done(), findsOneWidget);
  });

  testWidgets('a screen reader reaches it after the fields', (t) async {
    final handle = t.ensureSemantics();
    await show(t);
    first.requestFocus();
    await t.pumpAndSettle();
    expect(t.getSemantics(done()), isNotNull);
    expect(
      t.getRect(done()).top,
      greaterThan(t.getRect(find.byType(GlassTextField).last).bottom),
    );
    handle.dispose();
  });
}
