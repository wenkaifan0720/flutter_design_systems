// With a keyboard on an iPad or an iPhone a closed picker opens as on a Mac: Down, Up and a letter, and Alt with Up takes the option.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

const _options = ['Apples', 'Pears', 'Plums', 'Quinces'];

void main() {
  for (final (device, window) in const [
    ('an iPad', Size(834, 1194)),
    ('an iPhone', Size(402, 874)),
  ]) {
    group('on $device', () {
      late String value;
      var chosen = 0;

      Future<void> rest(WidgetTester tester) async {
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
      }

      Future<void> show(WidgetTester tester) async {
        value = 'Pears';
        chosen = 0;
        tester.view
          ..devicePixelRatio = 1
          ..physicalSize = window;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          GlassApp(
            home: Center(
              child: StatefulBuilder(
                builder: (context, set) => GlassMenuPicker<String>(
                  options: _options,
                  value: value,
                  onChanged: (to) => set(() {
                    value = to;
                    chosen++;
                  }),
                ),
              ),
            ),
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await rest(tester);
        expect(find.text('Quinces').hitTestable(), findsNothing);
      }

      final open = find.text('Quinces').hitTestable();

      for (final (name, key) in const [
        ('Down', LogicalKeyboardKey.arrowDown),
        ('Up', LogicalKeyboardKey.arrowUp),
      ]) {
        testWidgets('$name opens it at its value', (tester) async {
          await show(tester);
          await tester.sendKeyEvent(key);
          await rest(tester);
          expect(open, findsOneWidget);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.sendKeyEvent(LogicalKeyboardKey.enter);
          await rest(tester);
          expect((value, chosen), ('Plums', 1));
        }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
      }

      testWidgets('a letter opens it at its option and chooses nothing', (
        tester,
      ) async {
        await show(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyQ, character: 'q');
        // 120 frames a second.
        for (var i = 0; i < 200; i++) {
          await tester.pump(const Duration(microseconds: 8333));
        }
        expect(open, findsOneWidget);
        expect((value, chosen), ('Pears', 0));
        expect(
          FocusManager.instance.primaryFocus?.context
              ?.findAncestorWidgetOfExactType<GlassRow>(),
          isNotNull,
        );
        expect(
          tester
              .getRect(find.text('Quinces'))
              .overlaps(FocusManager.instance.primaryFocus!.rect),
          isTrue,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await rest(tester);
        expect(open, findsNothing);
        expect((value, chosen), ('Pears', 0));
        await tester.sendKeyEvent(LogicalKeyboardKey.keyQ, character: 'q');
        await rest(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await rest(tester);
        expect((value, chosen), ('Quinces', 1));
      }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

      testWidgets('Alt with Up takes the option', (tester) async {
        await show(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await rest(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
        await rest(tester);
        expect(open, findsNothing);
        expect((value, chosen), ('Plums', 1));
      }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
    });
  }
}
