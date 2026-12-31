import 'package:flutter/scheduler.dart' show timeDilation;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/joins.dart';

void main() {
  Future<void> open(
    WidgetTester t, {
    Size size = const Size(402, 874),
    Brightness brightness = Brightness.light,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(loadGlass);
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, _) =>
            JoinsPage(brightness: brightness, onClose: () {}),
      ),
    );
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> settle(WidgetTester t) async {
    // The page draws its glass in each frame, and only the last is looked at.
    for (var n = 0; n < 20; n++) {
      await t.pump(const Duration(milliseconds: 48));
    }
  }

  Future<void> press(WidgetTester t, String label) async {
    t.semantics.tap(find.semantics.byLabel(label));
    await settle(t);
  }

  String? keys() => FocusManager.instance.primaryFocus?.debugLabel;

  test('the page shows the three styles, Default first', () {
    expect(joinStyles.keys, ['Default', 'Soap bubble', 'Ice']);
  });

  for (final size in const [Size(402, 874), Size(1440, 900)]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'glass comes out of glass and goes back in every style, ${brightness.name}, at ${size.width}',
        (t) async {
          final reader = t.ensureSemantics();
          await open(t, size: size, brightness: brightness);
          for (final style in joinStyles.keys) {
            t.semantics.tap(find.semantics.byLabel(style));
            await settle(t);
            expect(
              t
                  .widgetList<GlassScope>(find.byType(GlassScope))
                  .map((scope) => scope.style),
              contains(joinStyles[style]),
            );
            expect(find.semantics.byLabel('Like'), findsNothing);
            await press(t, 'More');
            expect(find.semantics.byLabel('Like'), findsOne);
            await press(t, 'Less');
            expect(find.semantics.byLabel('Like'), findsNothing);
            await press(t, 'Remind me');
            expect(find.semantics.byLabel('Reminder set'), findsOne);
            await press(t, 'Take the reminder back');
            expect(find.semantics.byLabel('Reminder set'), findsNothing);
            await press(t, 'New list');
            expect(find.semantics.byLabel('Done'), findsOne);
            await press(t, 'Done');
            expect(find.semantics.byLabel('Done'), findsNothing);
            await press(t, 'Join');
            expect(find.semantics.byLabel('Part'), findsOne);
            await press(t, 'Part');
            expect(find.semantics.byLabel('Join'), findsOne);
          }
          expect(t.takeException(), isNull);
          reader.dispose();
        },
      );
    }
  }

  testWidgets(
    'the button turns into a panel to type in and back, on Done or Escape, and the keys go with it',
    (t) async {
      final reader = t.ensureSemantics();
      await open(t);
      await press(t, 'New list');
      expect(keys(), 'name', reason: 'the field has the keys');
      await t.enterText(find.byType(EditableText), 'Groceries');
      await t.pump();
      expect(
        find.byWidgetPredicate(
          (w) => w is EditableText && w.controller.text == 'Groceries',
        ),
        findsOne,
      );
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(t);
      expect(find.semantics.byLabel('Done'), findsNothing);
      expect(keys(), 'new list', reason: 'the button has them back');
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await settle(t);
      expect(keys(), 'name');
      await press(t, 'Done');
      expect(find.semantics.byLabel('Done'), findsNothing);
      expect(keys(), 'new list');
      reader.dispose();
    },
  );

  testWidgets(
    'Join draws the three as one glass and Part parts them; each keeps its name, its press and its place for the keys',
    (t) async {
      final reader = t.ensureSemantics();
      await open(t);
      Iterable<Object?> unions() => t
          .widgetList<GlassButton>(find.byType(GlassButton))
          .map((b) => b.union)
          .where((u) => u != null);
      expect(unions(), isEmpty);
      await press(t, 'Join');
      expect(unions(), ['format', 'format', 'format']);
      for (final name in ['Bold', 'Italic', 'Underline']) {
        expect(find.semantics.byLabel(name), findsOne);
      }
      final bold = t.widget<Text>(find.text('B'));
      await press(t, 'Bold');
      expect(
        t.widget<Text>(find.text('B')).style!.color,
        isNot(bold.style!.color),
      );
      await press(t, 'Part');
      expect(unions(), isEmpty);
      expect(t.takeException(), isNull);
      reader.dispose();
    },
  );

  testWidgets('half way, everything comes and turns back after 150 ms', (
    t,
  ) async {
    final reader = t.ensureSemantics();
    await open(t);
    t.semantics.tap(find.semantics.byLabel('Turn back'));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.semantics.byLabel('Reminder set'), findsOne);
    expect(find.semantics.byLabel('Like'), findsOne);
    await t.pump(const Duration(milliseconds: 100));
    expect(find.semantics.byLabel('Reminder set'), findsNothing);
    expect(find.semantics.byLabel('Like'), findsNothing);
    await settle(t);
    expect(find.semantics.byLabel('More'), findsOne);
    expect(find.semantics.byLabel('New list'), findsOne);
    expect(t.takeException(), isNull);
    reader.dispose();
  });

  testWidgets(
    'the two that run together make everything slower and faster again, and one that comes by itself while it is slower makes it as fast as life',
    (t) async {
      final reader = t.ensureSemantics();
      await open(t);
      expect(find.semantics.byLabel('Normal speed'), findsNothing);
      await press(t, 'Slower');
      expect(timeDilation, 2);
      expect(find.text('2 times slower'), findsOne);
      expect(find.semantics.byLabel('Normal speed'), findsOne);
      await press(t, 'Faster');
      expect(timeDilation, 1);
      expect(find.text('2 times slower'), findsNothing);
      expect(find.semantics.byLabel('Normal speed'), findsNothing);
      await press(t, 'Slower');
      await press(t, 'Slower');
      expect(timeDilation, 5);
      await press(t, 'Normal speed');
      expect(timeDilation, 1);
      expect(find.semantics.byLabel('Normal speed'), findsNothing);
      reader.dispose();
    },
  );

  testWidgets(
    'Tab reaches the one that comes by itself only while it is there, and Space makes everything as fast as life again',
    (t) async {
      await open(t);
      bool onIt() =>
          Focus.of(t.element(find.text('Normal speed'))).hasPrimaryFocus;
      Future<bool> reached() async {
        for (var n = 0; n < 30; n++) {
          await t.sendKeyEvent(LogicalKeyboardKey.tab);
          await t.pump();
          if (onIt()) return true;
        }
        return false;
      }

      // Keys start from a button on the page, as after a first Tab into it.
      FocusManager.instance.rootScope.descendants
          .firstWhere((node) => node.debugLabel == 'new list')
          .requestFocus();
      await t.pump();
      expect(await reached(), isFalse);
      await press(t, 'Slower');
      expect(await reached(), isTrue);
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await settle(t);
      expect(timeDilation, 1);
      expect(onIt(), isFalse);
      expect(await reached(), isFalse);
    },
  );
}
