import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show SemanticsAction;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/tones.dart'
    show AccentTones, macBlue;

import 'scene.dart';

// Values as tags in a field that suggests more.
void main() {
  late List<String> chosen;
  const places = ['Lisbon', 'Lagos', 'Porto', 'Mira'];

  Future<void> show(
    WidgetTester t, {
    List<String> values = const ['Lisbon', 'Photos'],
    bool desk = false,
    bool on = true,
    Brightness brightness = Brightness.light,
    TextDirection way = TextDirection.ltr,
    double width = 360,
    GlassTextFieldStyle? fieldStyle,
  }) async {
    await ready(t, size: const Size(800, 600));
    chosen = [...values];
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
                      width: width,
                      child: StatefulBuilder(
                        builder: (context, set) => GlassTagInput<String>(
                          values: chosen,
                          onChanged: on
                              ? (next) => set(() => chosen = next)
                              : null,
                          options: places,
                          onCreate: (text) =>
                              text.trim().isEmpty ? null : text.trim(),
                          hintText: 'Places',
                          fieldStyle: fieldStyle,
                          semanticLabel: 'Places',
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
        size: const Size(800, 600),
      ),
    );
  }

  Finder tag(String name) => find
      .ancestor(of: find.text(name), matching: find.byType(DecoratedBox))
      .first;

  Future<void> type(WidgetTester t, String text) async {
    await t.enterText(find.byType(EditableText), text);
    await t.pump();
  }

  testWidgets(
    "with a Mac's sizes the field is AppKit's box, 24 high; on a phone a grey capsule",
    (t) async {
      GlassTextFieldStyle style() =>
          t.widget<GlassTextField>(find.byType(GlassTextField)).fieldStyle;
      await show(t, desk: true);
      expect(style(), GlassTextFieldStyle.bordered);
      expect(t.getSize(find.byType(GlassTextField)).height, 24);
      await show(t);
      expect(style(), GlassTextFieldStyle.filled);
    },
  );

  testWidgets(
    'tags stand in the field before its words, the hint only with none',
    (t) async {
      await show(t);
      final field = t.getRect(find.byType(GlassTextField)),
          lisbon = t.getRect(tag('Lisbon')),
          photos = t.getRect(tag('Photos')),
          words = t.getRect(find.byType(EditableText));
      expect(field.contains(lisbon.center), isTrue);
      expect(photos.left - lisbon.right, 4);
      expect(words.left, greaterThan(photos.right));
      expect(find.text('Places'), findsNothing);
      await show(t, values: const []);
      expect(find.text('Places'), findsOneWidget);
    },
  );

  testWidgets(
    "a phone's tag is grey and 24 high, a Mac's tinted: 16 in AppKit's box, 18 in a grey capsule",
    (t) async {
      await show(t);
      expect(t.getSize(tag('Lisbon')).height, 24);
      await show(t, desk: true);
      expect(t.getSize(tag('Lisbon')).height, 16);
      await show(t, desk: true, fieldStyle: GlassTextFieldStyle.filled);
      expect(t.getSize(tag('Lisbon')).height, 18);
    },
  );

  testWidgets(
    "a phone's tag is Apple's grey, a Mac's marked one a chosen row's accent, their words white or the page's ink",
    (t) async {
      for (final desk in [false, true]) {
        for (final brightness in Brightness.values) {
          await show(t, desk: desk, brightness: brightness);
          await t.tap(find.text('Photos'));
          await t.pump();
          for (final name in ['Lisbon', 'Photos']) {
            final box =
                    t.widget<DecoratedBox>(tag(name)).decoration
                        as ShapeDecoration,
                words = t.widget<Text>(find.text(name)).style!.color!,
                why = '$name, desk $desk, $brightness',
                dark = brightness == Brightness.dark;
            if (name == 'Lisbon' && !desk) {
              expect(
                box.color,
                dark ? const Color(0xFF9E9EA3) : const Color(0xFF8C8C91),
                reason: why,
              );
              expect(words, const Color(0xFFFFFFFF), reason: why);
            }
            if (name == 'Photos' && desk) {
              final row = macBlue.chosenRow;
              expect(box.color, dark ? row.dark : row.light, reason: why);
              expect(words, const Color(0xFFFFFFFF), reason: why);
            }
          }
        }
      }
    },
  );

  testWidgets('the field taking the keyboard opens no list: typing does', (
    t,
  ) async {
    await show(t, values: const []);
    await t.tap(find.byType(EditableText));
    await t.pumpAndSettle();
    expect(find.text('Lagos'), findsNothing);
    await type(t, 'go');
    await t.pumpAndSettle();
    expect(find.text('Lagos'), findsOneWidget);
  });

  testWidgets('tags slid off the start fade there', (t) async {
    await show(t, values: [for (var i = 0; i < 12; i++) 'Place $i']);
    await t.pump();
    expect(find.byType(ShaderMask), findsOneWidget);
    await show(t);
    expect(find.byType(ShaderMask), findsNothing);
  });

  testWidgets('typing suggests what contains it, and Enter takes the first', (
    t,
  ) async {
    await show(t, values: const []);
    await t.tap(find.byType(EditableText));
    await type(t, 'L');
    await t.pumpAndSettle();
    expect(find.text('Lagos'), findsOneWidget);
    expect(find.text('Porto'), findsNothing);
    final field = t.getRect(find.byType(GlassTextField));
    expect(t.getRect(find.text('Lagos')).top, greaterThan(field.bottom));
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(chosen, ['Lisbon']);
    expect(
      t.widget<EditableText>(find.byType(EditableText)).controller.text,
      '',
    );
  });

  testWidgets(
    'a tap on a suggestion takes it; words no suggestion is make a tag',
    (t) async {
      await show(t);
      await t.tap(find.byType(EditableText));
      await type(t, 'ag');
      await t.pumpAndSettle();
      await t.tap(find.text('Lagos'));
      await t.pumpAndSettle();
      expect(chosen, ['Lisbon', 'Photos', 'Lagos']);
      await type(t, 'Sea');
      await t.testTextInput.receiveAction(TextInputAction.done);
      await t.pumpAndSettle();
      expect(chosen.last, 'Sea');
    },
  );

  testWidgets('with a Mac\'s sizes one Backspace removes the last tag', (
    t,
  ) async {
    await show(t, desk: true);
    await t.tap(find.byType(EditableText));
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.backspace);
    await t.pump();
    expect(chosen, ['Lisbon']);
    await t.sendKeyEvent(LogicalKeyboardKey.backspace);
    await t.pump();
    expect(chosen, isEmpty);
  });

  testWidgets('on touch Backspace marks the last tag, and again removes it', (
    t,
  ) async {
    await show(t);
    await t.tap(find.byType(EditableText));
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.backspace);
    await t.pump();
    expect(chosen, ['Lisbon', 'Photos']);
    final marked =
            t.widget<DecoratedBox>(tag('Photos')).decoration as ShapeDecoration,
        plain =
            t.widget<DecoratedBox>(tag('Lisbon')).decoration as ShapeDecoration;
    expect(marked.color, isNot(plain.color));
    await t.sendKeyEvent(LogicalKeyboardKey.backspace);
    await t.pump();
    expect(chosen, ['Lisbon']);
  });

  testWidgets(
    'with touch a tap marks a tag, a cross shows, and a second tap removes it',
    (t) async {
      await show(t);
      final before =
          (t.widget<DecoratedBox>(tag('Lisbon')).decoration as ShapeDecoration)
              .color;
      final wide = t.getSize(tag('Lisbon')).width;
      await t.tap(find.text('Lisbon'));
      await t.pump();
      expect(
        (t.widget<DecoratedBox>(tag('Lisbon')).decoration as ShapeDecoration)
            .color,
        isNot(before),
      );
      expect(
        t.getSize(tag('Lisbon')).width,
        greaterThan(wide),
        reason: 'the cross',
      );
      expect(chosen, ['Lisbon', 'Photos']);
      await t.tap(find.text('Lisbon'));
      await t.pump();
      expect(chosen, ['Photos']);
    },
  );

  testWidgets(
    'with a pointer a click marks a tag and shows no cross; Delete removes it',
    (t) async {
      await show(t, desk: true);
      final wide = t.getSize(tag('Lisbon')).width;
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: t.getCenter(find.text('Lisbon')));
      await mouse.down(t.getCenter(find.text('Lisbon')));
      await mouse.up();
      await t.pump();
      expect(t.getSize(tag('Lisbon')).width, wide);
      expect(chosen, ['Lisbon', 'Photos']);
      await t.sendKeyEvent(LogicalKeyboardKey.delete);
      await t.pump();
      expect(chosen, ['Photos']);
      await mouse.removePointer();
    },
  );

  testWidgets('a tag the keyboard marks comes into sight, and the page stays', (
    t,
  ) async {
    await ready(t, size: const Size(800, 600));
    var values = [for (var i = 0; i < 12; i++) 'Place $i'];
    final page = ScrollController(initialScrollOffset: 300);
    addTearDown(page.dispose);
    await t.pumpWidget(
      stage(
        GlassSizes.desktop(
          child: Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (context) => ListView(
                  controller: page,
                  children: [
                    const SizedBox(height: 500),
                    Center(
                      child: SizedBox(
                        width: 360,
                        child: StatefulBuilder(
                          builder: (context, set) => GlassTagInput<String>(
                            values: values,
                            onChanged: (next) => set(() => values = next),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 900),
                  ],
                ),
              ),
            ],
          ),
        ),
        size: const Size(800, 600),
      ),
    );
    await t.pump();
    await t.tap(find.byType(EditableText));
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.pumpAndSettle();
    expect(page.offset, 300);
    for (var i = 0; i < 11; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.pumpAndSettle();
    }
    final field = t.getRect(find.byType(GlassTextField)),
        first = t.getRect(tag('Place 0'));
    expect(first.left, greaterThanOrEqualTo(field.left));
    expect(page.offset, 300);
  });

  testWidgets('many tags slide sideways and leave room to type', (t) async {
    await show(
      t,
      values: [for (var i = 0; i < 12; i++) 'Place $i'],
      desk: true,
    );
    final field = t.getRect(find.byType(GlassTextField)),
        words = t.getRect(find.byType(EditableText));
    expect(t.takeException(), isNull);
    expect(words.width, greaterThanOrEqualTo(48));
    expect(words.right, lessThanOrEqualTo(field.right));
    expect(t.getRect(tag('Place 11')).right, lessThan(words.left));
  });

  testWidgets('right to left the tags stand at the right', (t) async {
    await show(t, way: TextDirection.rtl);
    expect(
      t.getRect(tag('Lisbon')).left,
      greaterThan(t.getRect(tag('Photos')).left),
    );
    expect(
      t.getRect(find.byType(EditableText)).right,
      lessThan(t.getRect(tag('Photos')).left),
    );
  });

  testWidgets('off, it is faint and takes nothing', (t) async {
    await show(t, on: false);
    await t.tap(find.text('Lisbon'));
    await t.pump();
    await t.tap(find.text('Lisbon'));
    await t.pump();
    expect(chosen, ['Lisbon', 'Photos']);
  });

  testWidgets('a screen reader hears each tag with an action that removes it', (
    t,
  ) async {
    final sem = t.ensureSemantics();
    await show(t);
    final node = t.getSemantics(find.text('Lisbon'));
    expect(node.label, contains('Lisbon'));
    expect(
      node.getSemanticsData().hasAction(SemanticsAction.customAction),
      isTrue,
    );
    sem.dispose();
  });

  testWidgets(
    'with a Mac\'s sizes the keyboard stays as the first tag comes and '
    'the last one goes',
    (t) async {
      await show(t, values: const [], desk: true);
      final words = find.byType(EditableText);
      await t.tap(words);
      await t.pumpAndSettle();
      final field = t.state(words);
      Future<void> still(List<String> values) async {
        await t.pumpAndSettle();
        expect(chosen, values);
        // The same field all along: one that is built anew has the keyboard's focus, and no keyboard.
        expect(t.state(words), field);
        expect(t.testTextInput.isVisible, true);
      }

      await t.enterText(words, 'Mira');
      await t.pumpAndSettle();
      await t.testTextInput.receiveAction(TextInputAction.done);
      await still(['Mira']);
      await t.sendKeyEvent(LogicalKeyboardKey.backspace);
      await still([]);
    },
  );
}
