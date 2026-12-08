// Fluent2Host(platform:) and Fluent2App(platform:) put ui_core's
// RawPlatformScope round the app: Fluent 2's parts behave as that platform's
// do, whatever device the app runs on (a preview drawing an iPhone on a Mac, a
// test). Without one they follow the device, and since 5.0 a Material theme's
// platform moves only Material's widgets.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, ThemeData;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) => ListView(
    children: [
      Fluent2TextField(
        value: 'Inbox',
        semanticLabel: 'Folder',
        onChanged: (_) {},
      ),
      Fluent2Button(
        onPressed: () => Navigator.of(context).push(
          Fluent2PageRoute<void>(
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

void main() {
  final android = TargetPlatformVariant.only(TargetPlatform.android);

  testWidgets('given iOS on an Android device, the parts behave as on iOS', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Fluent2App(platform: TargetPlatform.iOS, home: _Home()),
    );
    final list = tester.element(find.byType(Scrollable).first);
    expect(RawPlatformScope.of(list), TargetPlatform.iOS);
    expect(Fluent2Layout.padded(list), isTrue);
    expect(
      ScrollConfiguration.of(list).getScrollPhysics(list),
      isA<BouncingScrollPhysics>(),
    );
    expect(
      _controls(tester),
      same(Fluent2TextSelectionControls.forPlatform(TargetPlatform.iOS)),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
    // iOS's swipe back from the screen's leading edge.
    await tester.dragFrom(const Offset(4, 300), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsNothing);
  }, variant: android);

  testWidgets('given macOS on a phone, the controls are a pointer\'s and the '
      'list shows its bar', (tester) async {
    await tester.pumpWidget(
      const Fluent2App(platform: TargetPlatform.macOS, home: _Home()),
    );
    final list = tester.element(find.byType(Scrollable).first);
    expect(RawPlatformScope.of(list), TargetPlatform.macOS);
    expect(Fluent2Layout.padded(list), isFalse);
    expect(
      _controls(tester),
      same(Fluent2TextSelectionControls.forPlatform(TargetPlatform.macOS)),
    );
    expect(find.byType(RawScrollbar), findsWidgets);
  }, variant: android);

  testWidgets('given none, they follow the device', (tester) async {
    await tester.pumpWidget(const Fluent2App(home: _Home()));
    final list = tester.element(find.byType(Scrollable).first);
    expect(RawPlatformScope.maybeOf(list), isNull);
    expect(Fluent2Layout.padded(list), isTrue);
    expect(
      ScrollConfiguration.of(list).getScrollPhysics(list),
      isNot(isA<BouncingScrollPhysics>()),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(4, 300), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
  }, variant: android);

  testWidgets('a MaterialApp\'s ThemeData.platform no longer moves them', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.iOS),
        builder: (context, page) => Fluent2Host(child: page!),
        home: const _Home(),
      ),
    );
    final list = tester.element(find.byType(Scrollable).first);
    expect(RawPlatformScope.maybeOf(list), isNull);
    expect(
      _controls(tester),
      same(Fluent2TextSelectionControls.forPlatform(TargetPlatform.android)),
    );
  }, variant: android);
}
