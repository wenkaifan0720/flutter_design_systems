import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A field with a list of options to choose from or to narrow by typing.
void main() {
  SceneBinding.instance;
  String? chosen;
  const cities = ['Lisbon', 'Lagos', 'Leiria', 'Porto'];
  const phone = Size(402, 800), pad = Size(1024, 768);

  Future<void> show(
    WidgetTester t, {
    String? value = 'Lisbon',
    bool desk = false,
    Size size = phone,
    bool on = true,
    Brightness brightness = Brightness.light,
    TextDirection way = TextDirection.ltr,
    double text = 1,
  }) async {
    await ready(t, size: size);
    chosen = value;
    Widget sized(Widget child) => desk
        ? GlassSizes.desktop(child: child)
        : GlassSizes.touch(child: child);
    await t.pumpWidget(
      stage(
        sized(
          Overlay(
            key: UniqueKey(),
            initialEntries: [
              OverlayEntry(
                builder: (context) => Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: SizedBox(
                      width: 300,
                      child: StatefulBuilder(
                        builder: (context, set) => GlassComboBox<String>(
                          options: cities,
                          value: chosen,
                          onSelected: on
                              ? (next) => set(() => chosen = next)
                              : null,
                          hintText: 'City',
                          semanticLabel: 'City',
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        brightness: brightness,
        way: way,
        text: text,
        size: size,
      ),
    );
  }

  // An option's words in the list (the field's own words are no Text).
  Finder words(String name) =>
      find.byWidgetPredicate((w) => w is Text && w.data == name);
  Finder row(String name) =>
      find.ancestor(of: words(name), matching: find.byType(MouseRegion)).first;
  Finder chevron() =>
      find.byWidgetPredicate((w) => w.runtimeType.toString() == '_Chevron');
  double ratio(Color a, Color b) {
    final x = a.computeLuminance(), y = b.computeLuminance();
    return ((x > y ? x : y) + .05) / ((x > y ? y : x) + .05);
  }

  Future<void> open(WidgetTester t) async {
    await t.tap(find.byType(EditableText));
    await t.pumpAndSettle();
  }

  testWidgets(
    'on a phone every option shows in the accent at 4.5:1, in rows of 52 between hairlines',
    (t) async {
      for (final brightness in Brightness.values) {
        await show(t, brightness: brightness);
        await open(t);
        for (final name in cities) {
          expect(words(name), findsOneWidget);
          expect(t.getSize(row(name)).height, 52);
          final ink = t.widget<Text>(words(name)).style!.color!;
          final under = brightness == Brightness.dark
              ? const Color(0xFF1C1C1E)
              : const Color(0xFFFFFFFF);
          expect(ratio(ink, under), greaterThanOrEqualTo(4.5));
          expect(ink.b, greaterThan(ink.r), reason: 'the accent');
        }
        final hairlines = find.byWidgetPredicate(
          (w) => w is SizedBox && w.height == .5,
        );
        expect(hairlines, findsNWidgets(cities.length - 1));
      }
    },
  );

  testWidgets(
    'on a phone a list a finger opened marks no row, and the keys mark one',
    (t) async {
      bool marked(String name) => t
          .widgetList<DecoratedBox>(
            find.descendant(of: row(name), matching: find.byType(DecoratedBox)),
          )
          .any((b) => (b.decoration as BoxDecoration?)?.color != null);
      await show(t);
      await open(t);
      expect(cities.where(marked), isEmpty);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pumpAndSettle();
      expect(cities.where(marked), hasLength(1));
    },
  );

  testWidgets(
    "with a Mac's sizes the field is AppKit's box, 26 high; on a phone a grey capsule",
    (t) async {
      GlassTextFieldStyle style() =>
          t.widget<GlassTextField>(find.byType(GlassTextField)).fieldStyle;
      await show(t, desk: true, size: pad);
      expect(style(), GlassTextFieldStyle.bordered);
      expect(t.getSize(find.byType(GlassTextField)).height, 26);
      await show(t);
      expect(style(), GlassTextFieldStyle.filled);
    },
  );

  testWidgets('on an iPad the rows are 38 high in the page\'s ink', (t) async {
    await show(t, size: pad);
    await open(t);
    expect(t.getSize(row('Lagos')).height, 38);
    expect(
      t.widget<Text>(words('Lagos')).style!.color,
      const Color(0xFF000000),
    );
  });

  testWidgets(
    'with a Mac\'s sizes rows of 18; the one the keys are on is the accent, its words white at 4.5:1',
    (t) async {
      for (final brightness in Brightness.values) {
        await show(t, desk: true, size: pad, brightness: brightness);
        await open(t);
        expect(t.getSize(row('Lagos')).height, 18);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await t.pump();
        final marked = find
            .descendant(of: row('Lagos'), matching: find.byType(DecoratedBox))
            .first;
        final fill =
            (t.widget<DecoratedBox>(marked).decoration as ShapeDecoration)
                .color!;
        final ink = t.widget<Text>(words('Lagos')).style!.color!;
        expect(ink, const Color(0xFFFFFFFF));
        expect(ratio(fill, ink), greaterThanOrEqualTo(4.5));
      }
    },
  );

  testWidgets('typing narrows the list, and Enter takes the first', (t) async {
    await show(t, value: null);
    await open(t);
    await t.enterText(find.byType(EditableText), 'ei');
    await t.pumpAndSettle();
    expect(words('Leiria'), findsOneWidget);
    expect(words('Lagos'), findsNothing);
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(chosen, 'Leiria');
  });

  testWidgets('a tap on an option takes it and closes the list', (t) async {
    await show(t);
    await open(t);
    await t.tap(words('Porto'));
    await t.pumpAndSettle();
    expect(chosen, 'Porto');
    expect(words('Lagos'), findsNothing);
  });

  testWidgets('the chevron opens the list and closes it, under the hand', (
    t,
  ) async {
    for (final desk in [false, true]) {
      await show(t, desk: desk, size: pad);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(t.getCenter(chevron()));
      await t.pumpAndSettle();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.click,
      );
      await mouse.removePointer();
      await t.tap(chevron());
      await t.pumpAndSettle();
      expect(words('Lagos'), findsOneWidget);
      await t.tap(chevron());
      await t.pumpAndSettle();
      expect(words('Lagos'), findsNothing);
    }
  });

  testWidgets('Escape closes the list and Down opens it again', (t) async {
    await show(t, desk: true, size: pad);
    await open(t);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pumpAndSettle();
    expect(words('Lagos'), findsNothing);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.pumpAndSettle();
    expect(words('Lagos'), findsOneWidget);
  });

  testWidgets('off, it opens nothing', (t) async {
    await show(t, on: false);
    await t.tap(find.byType(EditableText), warnIfMissed: false);
    await t.tap(chevron(), warnIfMissed: false);
    await t.pumpAndSettle();
    expect(words('Lagos'), findsNothing);
  });

  testWidgets('right to left the chevron stands at the start', (t) async {
    await show(t, way: TextDirection.rtl);
    final field = t.getRect(find.byType(GlassTextField));
    expect(t.getCenter(chevron()).dx, lessThan(field.center.dx));
    await open(t);
    expect(
      t.getRect(words('Lagos')).right,
      greaterThan(t.getRect(row('Lagos')).center.dx),
    );
  });

  testWidgets('a screen reader hears whether the list is open', (t) async {
    final handle = t.ensureSemantics();
    await show(t);
    expect(
      t.getSemantics(find.byType(EditableText)),
      isSemantics(isTextField: true, hasExpandedState: true, isExpanded: false),
    );
    await open(t);
    expect(
      t.getSemantics(find.byType(EditableText)),
      isSemantics(isTextField: true, isExpanded: true),
    );
    handle.dispose();
  });

  testWidgets('at twice the text the rows grow with their words', (t) async {
    await show(t, text: 2);
    await open(t);
    expect(t.getSize(row('Lagos')).height, greaterThan(52));
  });
}
