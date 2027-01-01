// In a wide window a sheet opens as a dialog does: a bar that grows to the whole
// box. At the foot of a narrow one it slides.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

void main() {
  Future<void> open(
    WidgetTester tester,
    Size window, {
    bool actions = false,
  }) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = window;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(const SizedBox.expand()));
    final context = tester.element(find.byType(SizedBox).last);
    final shown = actions
        ? showPixelActionSheet(
            context: context,
            title: const Text('Move to'),
            actions: [
              PixelSheetAction(const Text('Field guide'), onPressed: () {}),
            ],
          )
        : showPixelBottomSheet<void>(
            context: context,
            title: const Text('New task'),
            builder: (context) =>
                const PixelTextField(labelText: 'Name', autofocus: true),
          );
    shown.ignore();
  }

  // It is seen in the steps [expected], and [stands] in its place, never
  // see-through, or moves.
  Future<void> steps(
    WidgetTester tester,
    Type panel,
    Set<int> expected, {
    required bool stands,
  }) async {
    final seen = <int>{};
    final tops = <double>{};
    var clear = true;
    for (var ms = 0; ms < 800; ms += 10) {
      await tester.pump(const Duration(milliseconds: 10));
      if (find.byType(panel, skipOffstage: false).evaluate().isEmpty) continue;
      final at = find.byType(panel, skipOffstage: false);
      tops.add(tester.getTopLeft(at).dy);
      for (final frame in tester.widgetList<PixelUnrollFrame>(
        find.byType(PixelUnrollFrame),
      )) {
        seen.add(frame.frame);
        expect(
          tester.getSize(find.byType(PixelUnrollFrame)),
          tester.getSize(at),
          reason: 'the box is as large as the sheet',
        );
      }
      clear =
          clear &&
          tester
              .widgetList<FadeTransition>(
                find.ancestor(of: at, matching: find.byType(FadeTransition)),
              )
              .every((fade) => fade.opacity.value == 1);
    }
    expect(seen, expected);
    expect(tops.length == 1 && clear, stands);
  }

  testWidgets('a sheet in a wide window', (tester) async {
    await open(tester, const Size(1200, 800));
    await steps(tester, PixelSheet, {0, 1, 2, 3}, stands: true);
    final focus = FocusManager.instance.primaryFocus;
    expect(
      focus?.context?.findAncestorWidgetOfExactType<PixelTextField>(),
      isNotNull,
    );
    await tester.tapAt(const Offset(10, 10));
    await steps(tester, PixelSheet, {0, 1, 2, 3}, stands: true);
    expect(find.byType(PixelSheet), findsNothing);
  });

  testWidgets('a sheet with actions in a wide window', (tester) async {
    await open(tester, const Size(1200, 800), actions: true);
    await steps(tester, PixelActionSheet, {0, 1, 2, 3}, stands: true);
  });

  testWidgets('a sheet at the foot of a narrow one slides', (tester) async {
    await open(tester, const Size(400, 800));
    await steps(tester, PixelSheet, <int>{}, stands: false);
  });
}
