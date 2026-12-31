// How an action sheet in a wide window and a command palette on a phone fade.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    Size window,
    void Function(BuildContext context) open,
  ) async {
    tester.view
      ..physicalSize = window
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      WeApp(
        home: Center(
          child: Builder(
            builder: (context) => WeButton(
              onPressed: () => open(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  // How bright the page is at its lower edge, from 0 to 255.
  Future<int> brightness(WidgetTester tester) async =>
      (await tester.runAsync(() async {
        final layer =
            tester.binding.renderViews.single.debugLayer! as OffsetLayer;
        final image = await layer.toImage(const Rect.fromLTWH(20, 780, 1, 1));
        final bytes = await image.toByteData();
        image.dispose();
        return Uint8List.sublistView(bytes!)[0];
      }))!;

  testWidgets('with Reduce Motion an action sheet fades out as it came', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await show(
      tester,
      const Size(1200, 900),
      (context) => showWeActionSheet(
        context: context,
        actions: [WeSheetAction('Pin', onPressed: () {})],
      ),
    );
    Future<int> frames({required bool there}) async {
      var n = 0;
      do {
        await tester.pump(const Duration(milliseconds: 16));
        n++;
      } while (find.text('Pin').evaluate().isNotEmpty != there && n < 60);
      return n;
    }

    await tester.tap(find.text('Open'));
    await frames(there: true);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(await frames(there: false), greaterThan(3));
  });

  testWidgets('a command palette on a phone darkens nothing', (tester) async {
    await show(
      tester,
      const Size(400, 800),
      (context) => showWeCommandPalette(
        context,
        commands: [WeCommand(label: 'New task', onPressed: () {})],
      ),
    );
    final page = await brightness(tester);
    Future<void> film() async {
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(await brightness(tester), greaterThanOrEqualTo(page - 1));
      }
    }

    await tester.tap(find.text('Open'));
    await film();
    expect(find.text('New task'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await film();
    expect(find.text('New task'), findsNothing);
  });
}
