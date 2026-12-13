import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

// A box's place on the screen, its transforms applied.
Rect onScreen(WidgetTester tester, Finder finder) {
  final box = tester.renderObject(finder) as RenderBox;
  return MatrixUtils.transformRect(
    box.getTransformTo(null),
    Offset.zero & box.size,
  );
}

Future<TextEditingController> field(
  WidgetTester tester, {
  EditableTextContextMenuBuilder? menu = HologramTextContextMenu.editable,
}) async {
  final controller = TextEditingController(text: 'Studio map notes');
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    HologramApp(
      home: Center(
        child: SizedBox(
          width: 300,
          child: HologramTextField(
            controller: controller,
            contextMenuBuilder: menu,
          ),
        ),
      ),
    ),
  );
  return controller;
}

// A point on the field's first word.
Offset _firstWord(WidgetTester tester) {
  final box = tester.getRect(find.byType(EditableText));
  return Offset(box.left + 16, box.center.dy);
}

void main() {
  setUpAll(loadSora);

  testWidgets('on a desktop the menu is a column at the pointer', (
    tester,
  ) async {
    final controller = await field(tester);
    await tester.tapAt(_firstWord(tester), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect(find.byType(HologramPanel), findsOneWidget);
    final rows = [
      for (final label
          in find
              .descendant(
                of: find.byType(HologramPanel),
                matching: find.byType(Text),
              )
              .evaluate())
        onScreen(tester, find.byWidget(label.widget)),
    ];
    expect(rows.length, greaterThanOrEqualTo(2));
    // One under another, their words lined up.
    expect(rows.last.top, greaterThan(rows.first.bottom - 1));
    expect(rows.last.left, rows.first.left);
    // A press runs the entry and closes the menu.
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(controller.selection.isValid, isTrue);
    expect(find.byType(HologramPanel), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a phone shows the menu as one row over the selection', (
    tester,
  ) async {
    await field(tester);
    await tester.longPressAt(_firstWord(tester));
    await tester.pumpAndSettle();
    expect(find.byType(HologramPanel), findsOneWidget);
    final rows = [
      for (final label
          in find
              .descendant(
                of: find.byType(HologramPanel),
                matching: find.byType(Text),
              )
              .evaluate())
        onScreen(tester, find.byWidget(label.widget)),
    ];
    expect(rows.length, greaterThanOrEqualTo(2));
    expect((rows.last.center.dy - rows.first.center.dy).abs(), lessThan(1));
    // A bar a key high, not a column the screen tall.
    expect(onScreen(tester, find.byType(HologramPanel)).height, lessThan(60));
    expect(
      rows.first.bottom,
      lessThan(onScreen(tester, find.byType(EditableText)).top + 1),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('no menu when the field asks for none', (tester) async {
    await field(tester, menu: null);
    await tester.longPressAt(_firstWord(tester));
    await tester.pumpAndSettle();
    expect(find.byType(HologramPanel), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
