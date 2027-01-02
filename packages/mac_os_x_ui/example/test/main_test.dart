import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_x_ui/mac_os_x_ui.dart';
import 'package:mac_os_x_ui_example/main.dart';

void main() {
  testWidgets('a change can be saved with Return', (tester) async {
    await tester.pumpWidget(const Example());
    MacOsXButton save() =>
        tester.widget<MacOsXButton>(find.widgetWithText(MacOsXButton, 'Save'));
    expect(save().onPressed, isNull);
    await tester.tap(find.text('Place'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lisbon'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Osaka').last);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
    expect(save().onPressed, isNotNull);
    await tester.tap(find.byType(EditableText).first);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 200));
    expect(save().onPressed, isNull);
  });

  testWidgets('a sound can be found in the menu bar and sorted', (
    tester,
  ) async {
    await tester.pumpWidget(const Example());
    await tester.tap(find.text('Show'));
    await tester.pump();
    await tester.pump();
    await tester.tap(find.text('Sound').first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    double top(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(top('Bell'), lessThan(top('Drum')));
    await tester.tap(find.text('Length'));
    await tester.pumpAndSettle();
    expect(top('Drum'), lessThan(top('Bell')));
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('a reset asks first, in a sheet', (tester) async {
    await tester.pumpWidget(const Example());
    final box = find.byType(MacOsXCheckbox).first;
    bool shown() => tester.widget<MacOsXCheckbox>(box).value!;
    await tester.tap(box);
    await tester.pump();
    for (final (key, after) in [
      (LogicalKeyboardKey.escape, false),
      (LogicalKeyboardKey.enter, true),
    ]) {
      await tester.tap(find.widgetWithText(MacOsXButton, 'Reset…'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Do you want to reset the clock?'), findsOneWidget);
      await tester.sendKeyEvent(key);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Do you want to reset the clock?'), findsNothing);
      expect(shown(), after);
    }
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('it fits a phone', (tester) async {
    tester.view
      ..physicalSize = const Size(375, 700)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const Example());
    for (final page in const ['Place', 'Sound', 'Clock']) {
      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(page).last);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: page);
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
