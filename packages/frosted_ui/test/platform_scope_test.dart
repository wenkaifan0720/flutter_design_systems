// FrostedHost(platform:) and FrostedApp(platform:) put ui_core's
// RawPlatformScope round the app: Frosted's parts behave as that platform's
// do, whatever device the app runs on (a preview drawing an iPhone on a Mac, a
// test). Without one they follow the device, and since 5.0 a Material theme's
// platform moves only Material's widgets.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, ThemeData;
import 'package:ui_core/ui_core.dart'
    show RawPlatformScope, RawTapTargetScope, RawTapTargets;

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      FrostedTextField(labelText: 'Folder', value: 'Inbox', onChanged: (_) {}),
      FrostedButton(
        onPressed: () => Navigator.of(context).push(
          FrostedPageRoute<void>(
            builder: (_) => const Center(child: Text('Second')),
          ),
        ),
        child: const Text('Open'),
      ),
    ],
  );
}

TextSelectionControls? _controls(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).selectionControls;

/// Whether a field at [context] shows Frosted's lens while a drag selects.
bool _lens(BuildContext context) {
  final info = ValueNotifier(MagnifierInfo.empty);
  addTearDown(info.dispose);
  return FrostedTextMagnifier.configuration.magnifierBuilder(
        context,
        MagnifierController(),
        info,
      ) !=
      null;
}

void main() {
  final android = TargetPlatformVariant.only(TargetPlatform.android);

  testWidgets('given iOS on an Android device, the parts behave as on iOS', (
    tester,
  ) async {
    await tester.pumpWidget(
      const FrostedApp(platform: TargetPlatform.iOS, home: _Home()),
    );
    final list = tester.element(find.byType(Scrollable).first);
    expect(RawPlatformScope.of(list), TargetPlatform.iOS);
    expect(_controls(tester), same(FrostedTextSelectionControls.touch));
    expect(_lens(list), isTrue);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
    // iOS's swipe back from the screen's leading edge.
    await tester.dragFrom(const Offset(4, 300), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsNothing);
  }, variant: android);

  testWidgets('given macOS on a phone, the controls and the targets are a '
      "pointer's and there is no lens", (tester) async {
    // An app's targets that tell a finger from a pointer (Frosted's own are
    // 40 for both).
    const targets = RawTapTargets.material;
    await tester.pumpWidget(
      const FrostedApp(
        platform: TargetPlatform.macOS,
        home: RawTapTargetScope(targets: targets, child: _Home()),
      ),
    );
    final list = tester.element(find.byType(Scrollable).first);
    expect(RawPlatformScope.of(list), TargetPlatform.macOS);
    expect(FrostedBreakpoints.hitTargetOf(list), 24);
    expect(_controls(tester), same(FrostedTextSelectionControls.desktop));
    expect(_lens(list), isFalse);
    await tester.pumpWidget(
      const FrostedApp(
        home: RawTapTargetScope(targets: targets, child: _Home()),
      ),
    );
    expect(
      FrostedBreakpoints.hitTargetOf(
        tester.element(find.byType(Scrollable).first),
      ),
      48,
    );
  }, variant: android);

  testWidgets('given none, they follow the device', (tester) async {
    await tester.pumpWidget(const FrostedApp(home: _Home()));
    final list = tester.element(find.byType(Scrollable).first);
    expect(RawPlatformScope.maybeOf(list), isNull);
    expect(_controls(tester), same(FrostedTextSelectionControls.touch));
    expect(_lens(list), isTrue);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(4, 300), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
  }, variant: android);

  testWidgets("a MaterialApp's ThemeData.platform no longer moves them", (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.macOS),
        builder: (context, page) => FrostedHost(child: page!),
        home: const _Home(),
      ),
    );
    final list = tester.element(find.byType(Scrollable).first);
    expect(RawPlatformScope.maybeOf(list), isNull);
    expect(_controls(tester), same(FrostedTextSelectionControls.touch));
  }, variant: android);
}
