import 'dart:math' as math;
import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride, defaultTargetPlatform;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/desk_menu.dart' show ShortcutKeySign;
import 'package:liquid_glass_design_ui/src/faint.dart' show Strength;
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;
import 'package:liquid_glass_design_ui/src/window_active.dart';
import 'package:ui_core/ui_core.dart'
    show RawPalette, RawPlatformScope, rawShortcutKeys, RawTapTargetScope;

import 'scene.dart';

/// A page with an overlay, as an app has, for the menus of what is typed.
Widget page(
  Widget child, {
  Color color = const Color(0xFF808080),
  Brightness brightness = Brightness.light,
  double text = 1,
  TextDirection way = TextDirection.ltr,
}) => stage(
  Overlay.wrap(child: Center(child: child)),
  color: color,
  brightness: brightness,
  text: text,
  way: way,
);

void main() {
  SceneBinding.instance;

  group('text field', () {
    testWidgets(
      "with a Mac's sizes a bordered field rings at a click too, on a phone only after a key",
      (t) async {
        final ring = find.descendant(
          of: find.byType(GlassTextField),
          matching: find.byWidgetPredicate((w) => w is Ring && w.shown),
        );
        for (final desk in [true, false]) {
          await ready(t);
          const field = SizedBox(
            width: 240,
            child: GlassTextField(
              fieldStyle: GlassTextFieldStyle.bordered,
              hintText: 'Name',
            ),
          );
          await t.pumpWidget(
            page(
              desk
                  ? const GlassSizes.desktop(child: field)
                  : const GlassSizes.touch(child: field),
              color: const Color(0xFFFFFFFF),
            ),
          );
          expect(ring, findsNothing);
          await t.tap(
            find.byType(EditableText),
            kind: desk ? PointerDeviceKind.mouse : PointerDeviceKind.touch,
          );
          await t.pumpAndSettle();
          expect(ring, desk ? findsOneWidget : findsNothing);
          expect(t.getSize(find.byType(GlassTextField)).height, desk ? 24 : 34);
          await t.pumpWidget(const SizedBox());
        }
      },
    );

    testWidgets(
      'plain, in a list: no box, its words 20 points in and 15 over and under, 52 high for a line',
      (t) async {
        await ready(t);
        await t.pumpWidget(
          page(
            const SizedBox(
              width: 390,
              child: GlassListSection(
                children: [
                  GlassTextField(
                    fieldStyle: GlassTextFieldStyle.plain,
                    hintText: 'Title',
                    semanticLabel: 'Title',
                  ),
                ],
              ),
            ),
          ),
        );
        final field = t.getRect(find.byType(GlassTextField)),
            hint = t.getRect(find.text('Title'));
        expect(field.height, 52);
        expect(hint.left - field.left, closeTo(20, .01));
        // Nothing drawn round the words: the card shows to the field's corners and ends.
        await t.pumpAndSettle();
        final seen = await see(t);
        for (final p in [
          field.topLeft + const Offset(30, 3),
          field.bottomRight - const Offset(30, 3),
          Offset(field.right - 6, field.center.dy),
        ]) {
          expect(seen.colour(p), [255, 255, 255], reason: 'the card at $p');
        }
      },
    );

    testWidgets(
      'with a Mac\'s sizes a chosen word has no knobs, on an iPad\'s platform too',
      (t) async {
        await t.pumpWidget(
          stage(
            GlassSizes.desktop(
              child: Overlay.wrap(
                child: Center(
                  child: SizedBox(
                    width: 300,
                    child: GlassTextField(
                      controller: TextEditingController(text: 'at the station'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        final word =
            t.getTopLeft(find.byType(EditableText)) + const Offset(30, 8);
        await t.tapAt(word);
        await t.pump(const Duration(milliseconds: 50));
        await t.tapAt(word);
        await t.pumpAndSettle();
        final words = t.widget<EditableText>(find.byType(EditableText));
        expect(words.controller.selection.isCollapsed, isFalse);
        expect(
          find.byWidgetPredicate(
            (w) =>
                w is CustomPaint &&
                w.painter.runtimeType.toString() == '_KnobPainter',
          ),
          findsNothing,
        );
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    for (final (accent, dot, whose) in [
      (null, const Color(0xFF0088FF), 'the system\'s blue'),
      (
        GlassAccent.from(const Color(0xFFFF2D55)),
        const Color(0xFFFF2D55),
        'an app\'s accent',
      ),
    ]) {
      testWidgets(
        'a word chosen on a phone shows Apple\'s knobs: dots 16 across on bars 2 wide, 5.33 past the line, with $whose',
        (t) async {
          final knobs = find.byWidgetPredicate(
            (w) =>
                w is CustomPaint &&
                w.painter.runtimeType.toString() == '_KnobPainter',
          );
          await t.pumpWidget(
            stage(
              Overlay.wrap(
                child: Center(
                  child: SizedBox(
                    width: 300,
                    child: GlassTextField(
                      controller: TextEditingController(
                        text: 'at the station at six',
                      ),
                    ),
                  ),
                ),
              ),
              accent: accent,
            ),
          );
          final word =
              t.getTopLeft(find.byType(EditableText)) + const Offset(60, 10);
          await t.tapAt(word);
          await t.pump(const Duration(milliseconds: 50));
          await t.tapAt(word);
          await t.pumpAndSettle();
          expect(knobs, findsNWidgets(2));
          final start = t.getRect(knobs.first), end = t.getRect(knobs.last);
          expect(start.width, 16);
          expect(end.width, 16);
          // The start's dot above the line, the end's under it, each 5.33 past it: the boxes reach 13.33 past the line.
          expect(
            end.top - start.top,
            moreOrLessEquals(16 / 2 + 16 / 3, epsilon: .01),
          );
          expect(
            end.bottom - start.bottom,
            moreOrLessEquals(16 / 2 + 16 / 3, epsilon: .01),
          );
          expect(
            t.renderObject(knobs.first),
            paints
              ..something((method, args) {
                if (method != #drawRect) return false;
                final r = args[0] as Rect;
                return r.left == 7 &&
                    r.right == 9 &&
                    r.top == 8 &&
                    (r.bottom - start.height).abs() < .01 &&
                    (args[1] as Paint).color.toARGB32() == dot.toARGB32();
              })
              // The dot's shadow lies on the bar too.
              ..circle(x: 8, y: 10, radius: 8, color: const Color(0x4F000000))
              ..circle(x: 8, y: 8, radius: 8, color: dot),
          );
        },
        variant: TargetPlatformVariant.only(TargetPlatform.iOS),
      );
    }

    testWidgets(
      'right to left, the knob with its dot on top stands at the start of the chosen word, its right end, as Apple\'s',
      (t) async {
        final knobs = find.byWidgetPredicate(
          (w) =>
              w is CustomPaint &&
              w.painter.runtimeType.toString() == '_KnobPainter',
        );
        await t.pumpWidget(
          stage(
            Overlay.wrap(
              child: Center(
                child: SizedBox(
                  width: 300,
                  child: GlassTextField(
                    controller: TextEditingController(
                      text: 'في المحطة عند السادسة',
                    ),
                  ),
                ),
              ),
            ),
            way: TextDirection.rtl,
          ),
        );
        final word =
            t.getTopRight(find.byType(EditableText)) + const Offset(-60, 10);
        await t.tapAt(word);
        await t.pump(const Duration(milliseconds: 50));
        await t.tapAt(word);
        await t.pumpAndSettle();
        expect(knobs, findsNWidgets(2));
        final a = t.getRect(knobs.first), b = t.getRect(knobs.last);
        final (top, under) = a.top < b.top ? (a, b) : (b, a);
        expect(
          under.top - top.top,
          moreOrLessEquals(16 / 2 + 16 / 3, epsilon: .01),
        );
        expect(top.center.dx, greaterThan(under.center.dx));
      },
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );

    testWidgets('the system may fill it in with what the app says it is', (
      t,
    ) async {
      await t.pumpWidget(
        page(
          const GlassTextField(
            autofillHints: [AutofillHints.email, AutofillHints.username],
          ),
        ),
      );
      expect(t.widget<EditableText>(find.byType(EditableText)).autofillHints, [
        AutofillHints.email,
        AutofillHints.username,
      ]);
    });

    testWidgets('typed words show, the hint only while it is empty', (t) async {
      final words = TextEditingController();
      addTearDown(words.dispose);
      await t.pumpWidget(
        page(
          SizedBox(
            width: 300,
            child: GlassTextField(controller: words, hintText: 'Name'),
          ),
        ),
      );
      expect(find.text('Name'), findsOneWidget);
      await t.tap(find.byType(GlassTextField));
      await t.enterText(find.byType(EditableText), 'Mira');
      await t.pumpAndSettle();
      expect(words.text, 'Mira');
      // The hint fades: it is there but not seen.
      expect(
        t
            .widget<AnimatedOpacity>(
              find
                  .ancestor(
                    of: find.text('Name'),
                    matching: find.byType(AnimatedOpacity),
                  )
                  .first,
            )
            .opacity,
        0,
      );
    });

    testWidgets(
      'a capsule of 48 on glass, a box of 34 on a page; more lines and larger text make it higher',
      (t) async {
        Future<double> high(Widget field, {double text = 1}) async {
          await t.pumpWidget(
            page(SizedBox(width: 300, child: field), text: text),
          );
          return t.getSize(find.byType(CustomPaint).first).height;
        }

        expect(await high(const GlassTextField()), 48);
        expect(
          await high(
            const GlassTextField(fieldStyle: GlassTextFieldStyle.bordered),
          ),
          34,
        );
        // Apple's three lines at 17 points: 72.7.
        expect(
          await high(
            const GlassTextField(
              fieldStyle: GlassTextFieldStyle.bordered,
              minLines: 3,
              maxLines: 5,
            ),
          ),
          closeTo(72.7, 1),
        );
        expect(await high(const GlassTextField(), text: 2), greaterThan(48));
        // A bordered box grows with its text as Apple's does: 36, 42, 48, 56 and 72 at 23, 28, 33, 40 and 53 points.
        for (final (size, apple) in [
          (23, 36.0),
          (28, 42.0),
          (33, 48.0),
          (40, 56.3),
          (53, 72.0),
        ]) {
          expect(
            await high(
              const GlassTextField(fieldStyle: GlassTextFieldStyle.bordered),
              text: size / 17,
            ),
            closeTo(apple, 1),
            reason: '$size points',
          );
        }
      },
    );

    testWidgets(
      'a screen reader hears a text field with its name and hint; a password is hidden',
      (t) async {
        final heard = t.ensureSemantics();
        await t.pumpWidget(
          page(
            const SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlassTextField(semanticLabel: 'Name', hintText: 'Your name'),
                  GlassTextField(semanticLabel: 'Password', obscureText: true),
                ],
              ),
            ),
          ),
        );
        final name = t
            .getSemantics(find.byType(EditableText).first)
            .getSemanticsData();
        expect(name.flagsCollection.isTextField, isTrue);
        final password = t
            .getSemantics(find.byType(EditableText).last)
            .getSemanticsData();
        expect(password.flagsCollection.isObscured, isTrue);
        heard.dispose();
      },
    );

    testWidgets('a hint has the same grey on glass, as Apple has it', (
      t,
    ) async {
      for (final (dark, strong) in [
        (false, false),
        (true, false),
        (false, true),
      ]) {
        await t.pumpWidget(
          stage(
            Overlay.wrap(
              child: SizedBox(
                width: 300,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final style in [
                      GlassTextFieldStyle.bordered,
                      GlassTextFieldStyle.glass,
                    ])
                      GlassTextField(hintText: 'Name', fieldStyle: style),
                  ],
                ),
              ),
            ),
            brightness: dark ? Brightness.dark : Brightness.light,
            contrast: strong,
          ),
        );
        await t.pumpAndSettle();
        final [plain, glass] = [
          for (final words in t.renderObjectList<RenderParagraph>(
            find.text('Name'),
          ))
            words.text.style!.color!,
        ];
        final grey = dark ? const Color(0x4DEBEBF5) : const Color(0x4D3C3C43);
        if (strong) {
          expect(glass.a, greaterThan(.6));
        } else {
          expect((plain, glass), (grey, grey));
        }
      }
    });

    testWidgets('the ring shows after Tab and not after a tap', (t) async {
      await ready(t);
      await t.pumpWidget(
        page(
          const SizedBox(width: 300, child: GlassTextField(hintText: 'Name')),
          color: const Color(0xFFF2F2F7),
        ),
      );
      await t.pumpAndSettle();
      final rest = await see(t), box = t.getRect(find.byType(GlassTextField));
      await t.tap(find.byType(GlassTextField));
      await t.pumpAndSettle();
      final tapped = await see(t);
      // The caret blinks; the edge stays as it was.
      expect(
        tapped.colour(box.centerLeft + const Offset(1, 0)),
        rest.colour(box.centerLeft + const Offset(1, 0)),
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      final keyed = await see(t),
          edge = keyed.colour(box.centerLeft + const Offset(1, 0));
      expect(
        edge[2],
        greaterThan(edge[0] + 80),
        reason: 'the accent along the edge: $edge',
      );
      // A press that moves the caret keeps the ring the keyboard brought.
      await t.tap(find.byType(GlassTextField));
      await t.pumpAndSettle();
      expect((await see(t)).colour(box.centerLeft + const Offset(1, 0)), edge);
    });

    for (final (where, brightness, ground) in const [
      ('a card', Brightness.dark, Color(0xFF1C1C1E)),
      ('an alert', Brightness.dark, Color(0xFF202020)),
      ('a page', Brightness.light, Color(0xFFF2F2F7)),
      ('an alert', Brightness.light, Color(0xFFE9E9E9)),
    ]) {
      testWidgets(
        'with more contrast the hint of a filled field reads on $where, ${brightness.name}',
        (t) async {
          await ready(t);
          await t.pumpWidget(
            stage(
              Overlay.wrap(
                child: const Center(
                  child: SizedBox(
                    width: 240,
                    child: GlassTextField(
                      fieldStyle: GlassTextFieldStyle.filled,
                      hintText: 'Name',
                    ),
                  ),
                ),
              ),
              color: ground,
              brightness: brightness,
              contrast: true,
            ),
          );
          await t.pumpAndSettle();
          final box = t.getRect(find.byType(GlassTextField));
          final [r, g, b] = (await see(t))
              .colour(box.centerRight - const Offset(30, 0));
          final fill = Color.fromARGB(255, r, g, b);
          expect(fill, isNot(ground), reason: 'the field shows');
          expect(
            RawPalette.contrastRatio(
              Color.alphaBlend(
                t.widget<Text>(find.text('Name')).style!.color!,
                fill,
              ),
              fill,
            ),
            greaterThanOrEqualTo(4.5),
            reason: 'on $fill',
          );
        },
      );
    }

    testWidgets('off, it is faint and takes no words', (t) async {
      await t.pumpWidget(
        page(
          const SizedBox(
            width: 300,
            child: GlassTextField(enabled: false, hintText: 'Name'),
          ),
        ),
      );
      await t.tap(find.byType(GlassTextField), warnIfMissed: false);
      await t.pump();
      expect(t.testTextInput.isVisible, isFalse);
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pump();
      expect(
        t.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
        isFalse,
      );
    });

    testWidgets(
      'filled, it moves what is behind it by Apple\'s steps: 31 darker in the light, 28 lighter in the dark',
      (t) async {
        await ready(t);
        for (final (light, on, behind, inside) in [
          (Brightness.light, true, 200, 169),
          (Brightness.light, true, 120, 89),
          (Brightness.dark, true, 40, 68),
          (Brightness.dark, true, 90, 118),
          // Off, half the step.
          (Brightness.light, false, 200, 184),
          (Brightness.dark, false, 40, 54),
        ]) {
          await t.pumpWidget(
            page(
              SizedBox(
                width: 300,
                child: GlassTextField(hintText: '', enabled: on),
              ),
              brightness: light,
              color: Color.fromARGB(255, behind, behind, behind),
            ),
          );
          await t.pumpAndSettle();
          final box = t.getRect(find.byType(GlassTextField)),
              seen = await see(t);
          expect(seen.colour(box.center + const Offset(60, 0)), [
            inside,
            inside,
            inside,
          ], reason: '$light, on: $on, on $behind');
        }
      },
    );

    testWidgets(
      'bordered and off, it keeps its words and only its paper greys, as Apple\'s',
      (t) async {
        await ready(t);
        final words = TextEditingController(text: 'Mira Okafor');
        addTearDown(words.dispose);
        for (final (light, paper) in [
          (Brightness.light, 250),
          (Brightness.dark, 5),
        ]) {
          await t.pumpWidget(
            stage(
              Center(
                child: SizedBox(
                  width: 300,
                  child: GlassTextField(
                    fieldStyle: GlassTextFieldStyle.bordered,
                    controller: words,
                    enabled: false,
                  ),
                ),
              ),
              brightness: light,
            ),
          );
          await t.pumpAndSettle();
          final box = t.getRect(find.byType(GlassTextField)),
              seen = await see(t);
          expect(seen.colour(box.centerRight - const Offset(20, 0)), [
            paper,
            paper,
            paper,
          ], reason: '$light paper');
          // Its words keep their full ink: black, or white in the dark.
          var ink = light == Brightness.light ? 255.0 : 0.0;
          for (var x = box.left + 10; x < box.left + 90; x++) {
            for (var y = box.center.dy - 6; y < box.center.dy + 6; y++) {
              final v = seen.at(Offset(x, y));
              ink = light == Brightness.light
                  ? math.min(ink, v)
                  : math.max(ink, v);
            }
          }
          expect(
            ink,
            light == Brightness.light ? lessThan(10) : greaterThan(245),
            reason: '$light words',
          );
        }
      },
    );

    testWidgets(
      'right to left, words of a right-to-left script start on the right',
      (t) async {
        await t.pumpWidget(
          page(
            const SizedBox(width: 300, child: GlassTextField(hintText: 'שם')),
            way: TextDirection.rtl,
          ),
        );
        final field = t.getRect(find.byType(GlassTextField)),
            hint = t.getRect(find.text('שם'));
        // Where words typed there begin, the caret past the edge.
        expect(hint.right, closeTo(field.right - 16, 1));
      },
    );

    testWidgets(
      'its hint stands where the same words stand once typed, at the start, in the middle and at the end, on a phone and a Mac, both ways',
      (t) async {
        final words = TextEditingController();
        addTearDown(words.dispose);
        Rect lineOf(RenderObject object, List<TextBox> boxes) => boxes.first
            .toRect()
            .shift((object as RenderBox).localToGlobal(Offset.zero));
        for (final (said, way) in [
          ('River walk', TextDirection.ltr),
          ('River walk', TextDirection.rtl),
          ('שלום לך', TextDirection.rtl),
        ]) {
          for (final align in [
            TextAlign.start,
            TextAlign.center,
            TextAlign.end,
          ]) {
            for (final desk in [false, true]) {
              words.clear();
              await t.pumpWidget(
                page(
                  (desk ? GlassSizes.desktop : GlassSizes.touch)(
                    child: SizedBox(
                      width: 300,
                      child: GlassTextField(
                        controller: words,
                        hintText: said,
                        textAlign: align,
                      ),
                    ),
                  ),
                  way: way,
                ),
              );
              final all = TextSelection(
                baseOffset: 0,
                extentOffset: said.length,
              );
              final hint = t.renderObject<RenderParagraph>(
                    find.descendant(
                      of: find.text(said),
                      matching: find.byType(RichText),
                    ),
                  ),
                  stood = lineOf(hint, hint.getBoxesForSelection(all));
              words.text = said;
              await t.pump();
              final typed = t
                  .state<EditableTextState>(find.byType(EditableText))
                  .renderEditable;
              final stands = lineOf(typed, typed.getBoxesForSelection(all));
              final where = '$said, ${way.name}, ${align.name}, a Mac: $desk';
              expect(stood.left, closeTo(stands.left, .1), reason: where);
              expect(stood.right, closeTo(stands.right, .1), reason: where);
            }
          }
        }
      },
    );

    testWidgets(
      'its words go their own way, as Apple\'s: English starts on the left of a right-to-left page',
      (t) async {
        final words = TextEditingController(text: 'Mira Okafor.');
        addTearDown(words.dispose);
        TextDirection typed() =>
            t.widget<EditableText>(find.byType(EditableText)).textDirection!;
        Widget field({bool dots = false, String? hint}) => page(
          SizedBox(
            width: 300,
            child: GlassTextField(
              controller: words,
              obscureText: dots,
              hintText: hint,
            ),
          ),
          way: TextDirection.rtl,
        );
        await t.pumpWidget(field());
        expect(typed(), TextDirection.ltr);
        // As the words change, so does their way: Hebrew goes right to left, digits alone follow the page.
        for (final (said, way) in [
          ('שלום', TextDirection.rtl),
          ('2026', TextDirection.rtl),
          ('2026 Mira', TextDirection.ltr),
        ]) {
          words.text = said;
          await t.pump();
          expect(typed(), way, reason: said);
        }
        // Empty, it takes its hint's way, and the hint starts on that side.
        words.clear();
        await t.pumpWidget(field(hint: 'Name'));
        expect(typed(), TextDirection.ltr);
        expect(
          t.getRect(find.text('Name')).left,
          closeTo(t.getRect(find.byType(GlassTextField)).left + 16, 1),
        );
        // A password's dots follow the page.
        words.text = 'glass2026';
        await t.pumpWidget(field(dots: true));
        expect(typed(), TextDirection.rtl);
      },
    );
  });

  group('search field', () {
    Widget search({
      required List<String> said,
      VoidCallback? onClose,
      TextEditingController? words,
    }) => SizedBox(
      width: 400,
      child: GlassSearchField(
        controller: words,
        onChanged: said.add,
        onClose: onClose,
      ),
    );

    testWidgets('the clear button comes with words and clears them', (t) async {
      final said = <String>[], words = TextEditingController();
      addTearDown(words.dispose);
      await t.pumpWidget(page(search(said: said, words: words)));
      expect(find.bySemanticsLabel('Clear text'), findsNothing);
      await t.tap(find.byType(EditableText));
      await t.enterText(find.byType(EditableText), 'coast');
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel('Clear text'), findsOneWidget);
      await t.tap(find.bySemanticsLabel('Clear text'));
      await t.pumpAndSettle();
      expect(words.text, isEmpty);
      expect(said.last, '');
    });

    for (final (name, field) in [
      ('a text field', const GlassTextField(hintText: 'Name')),
      (
        'the command palette',
        GlassCommandPalette(
          commands: [GlassCommand(label: 'Copy', onPressed: () {})],
          hintText: 'Name',
        ),
      ),
    ]) {
      testWidgets('the hint of $name is never seen with the first letter', (
        t,
      ) async {
        await t.pumpWidget(page(SizedBox(width: 400, child: field)));
        await t.tap(find.byType(EditableText));
        await t.pumpAndSettle();
        double seen() => t
            .widgetList<FadeTransition>(
              find.ancestor(
                of: find.text('Name'),
                matching: find.byType(FadeTransition),
              ),
            )
            .fold(1, (all, fade) => all * fade.opacity.value);
        expect(seen(), 1);
        await t.enterText(find.byType(EditableText), 'c');
        await t.pump();
        expect(seen(), 0);
        await t.enterText(find.byType(EditableText), '');
        await t.pump();
        expect(seen(), 1);
      });
    }

    testWidgets(
      'the hint is never seen with the first letter, and the clear button fades under a finger, as Apple\'s',
      (t) async {
        final words = TextEditingController();
        addTearDown(words.dispose);
        await t.pumpWidget(page(search(said: [], words: words)));
        await t.tap(find.byType(EditableText));
        await t.pumpAndSettle();
        double seen(Finder part) => t
            .widgetList<Widget>(
              find.ancestor(of: part, matching: find.byType(FadeTransition)),
            )
            .cast<FadeTransition>()
            .fold(1, (all, fade) => all * fade.opacity.value);
        expect(seen(find.text('Search')), 1);
        await t.enterText(find.byType(EditableText), 'c');
        await t.pump();
        expect(seen(find.text('Search')), 0);
        await t.pumpAndSettle();
        final mark = find.bySemanticsLabel('Clear text');
        // Measured on Apple's: its middle lies 23.4 points from the end of the glass.
        final glass = t.getRect(find.byType(Glass).first);
        expect(
          glass.right - t.getCenter(mark).dx,
          moreOrLessEquals(23.4, epsilon: .1),
        );
        double strong() => t
            .widget<Strength>(
              find.descendant(of: mark, matching: find.byType(Strength)).first,
            )
            .strength;
        expect(strong(), 1);
        final finger = await t.startGesture(t.getCenter(mark));
        await t.pump(const Duration(milliseconds: 100));
        await t.pump();
        expect(strong(), .25);
        await finger.cancel();
        await t.pump();
        expect(strong(), 1);
      },
    );

    testWidgets(
      'in use, a round button beside it ends the search: the words go, and the keyboard',
      (t) async {
        var closed = 0;
        final said = <String>[], words = TextEditingController();
        addTearDown(words.dispose);
        await t.pumpWidget(
          page(search(said: said, words: words, onClose: () => closed++)),
        );
        final rest = t.getSize(find.byType(GlassSearchField)).width;
        expect(find.bySemanticsLabel('Close'), findsNothing);
        await t.tap(find.byType(EditableText));
        await t.enterText(find.byType(EditableText), 'coast');
        await t.pumpAndSettle();
        expect(find.bySemanticsLabel('Close'), findsOneWidget);
        expect(
          t.getSize(find.byType(GlassSearchField)).width,
          rest,
          reason: 'the field makes room inside its own width',
        );
        await t.tap(find.bySemanticsLabel('Close'));
        await t.pumpAndSettle();
        expect(closed, 1);
        expect(words.text, isEmpty);
        expect(
          FocusManager.instance.primaryFocus?.context?.widget,
          isNot(isA<EditableText>()),
        );
        expect(find.bySemanticsLabel('Close'), findsNothing);
      },
    );

    testWidgets(
      "the keyboard's search key puts the keyboard away; words and round button stay until the search is ended",
      (t) async {
        final said = <String>[], words = TextEditingController();
        addTearDown(words.dispose);
        await t.pumpWidget(
          page(search(said: said, words: words, onClose: () {})),
        );
        await t.tap(find.byType(EditableText));
        await t.pump();
        // It starts with a capital, as iOS's search.
        expect(
          t.testTextInput.setClientArgs!['textCapitalization'],
          'TextCapitalization.sentences',
        );
        await t.enterText(find.byType(EditableText), 'coast');
        await t.testTextInput.receiveAction(TextInputAction.search);
        await t.pumpAndSettle();
        expect(t.testTextInput.isVisible, isFalse);
        expect(words.text, 'coast');
        expect(find.bySemanticsLabel('Close'), findsOneWidget);
        await t.tap(find.bySemanticsLabel('Close'));
        await t.pumpAndSettle();
        expect(words.text, isEmpty);
        expect(find.bySemanticsLabel('Close'), findsNothing);
        // Left empty, it is out of use without the round button too.
        await t.tap(find.byType(EditableText));
        await t.pumpAndSettle();
        expect(find.bySemanticsLabel('Close'), findsOneWidget);
        await t.testTextInput.receiveAction(TextInputAction.search);
        await t.pumpAndSettle();
        // Asked of the tree: on 3.47 the finder by widgets still finds a node that has left it.
        expect(find.semantics.byLabel('Close'), findsNothing);
      },
    );

    testWidgets(
      "it keeps Apple's height at larger text, and its words grow only to Apple's 20.6 points",
      (t) async {
        Future<(double, double)> sizes(double text) async {
          await t.pumpWidget(
            page(
              const SizedBox(width: 384, child: GlassSearchField()),
              text: text,
            ),
          );
          // The size its words are set at: 17 points by the text scale it passes down.
          return (
            t.getSize(find.byType(GlassSearchField)).height,
            t
                .renderObject<RenderParagraph>(find.text('Search'))
                .textScaler
                .scale(17),
          );
        }

        final (high, line) = await sizes(1);
        expect((high, line), (48, 17));
        // Apple's bar from xxxLarge to accessibility 5: 48 high, words x1.21.
        for (final text in [23 / 17, 33 / 17, 53 / 17]) {
          final (h, l) = await sizes(text);
          expect(h, 48);
          expect(l, closeTo(20.6, .01));
        }
        // Below the cap the words follow the text.
        expect((await sizes(19 / 17)).$2, closeTo(19, .01));
      },
    );

    testWidgets('Escape ends the search', (t) async {
      var closed = 0;
      await t.pumpWidget(page(search(said: [], onClose: () => closed++)));
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(closed, 1);
    });

    testWidgets('going into the search and out of it shows no flash', (
      t,
    ) async {
      await ready(t);
      await t.pumpWidget(
        page(
          search(said: [], onClose: () {}),
          color: const Color(0xFFE0E0E0),
        ),
      );
      await t.pumpAndSettle();
      // The glass's outer edges along the middle row, to a tenth of a point: the field's start, and the end of the field or its button.
      double edge(Seen s, {required bool start}) {
        final bg = s.at(const Offset(2, 240));
        for (var i = 0; i < 1000; i++) {
          final x = start ? 2 + i * .1 : 438 - i * .1;
          if ((s.at(Offset(x, 240)) - bg).abs() > 6) return x;
        }
        return -1;
      }

      final rest = await see(t),
          home = (edge(rest, start: true), edge(rest, start: false));
      await t.tap(find.byType(EditableText));
      final frames = await film(t, 40);
      FocusManager.instance.primaryFocus?.unfocus();
      // The group's spring takes about 50 frames to bring the field home.
      frames.addAll(await film(t, 60));
      // Nothing there for a single frame. (Where glass comes out of glass, the group swells it and lets it spring back, so the box of what
      // changed is no measure of a jump: the edges are.)
      expectSteady(frames, rest, what: 'search', jump: double.infinity);
      // From rest: the field makes room and the button comes out of its end, then the button fades back in as the field takes the room back.
      final starts = [home.$1, for (final f in frames) edge(f, start: true)],
          ends = [home.$2, for (final f in frames) edge(f, start: false)];
      // Its far end stays where it is: the room opens one way only, as on Apple's.
      for (var i = 1; i < starts.length; i++) {
        expect(
          starts[i],
          closeTo(starts.first, .5),
          reason: 'start, frame $i: $starts',
        );
      }
      for (final (name, edges) in [('start', starts), ('end', ends)]) {
        for (var i = 1; i < edges.length; i++) {
          // Apple's pace: the field gives a fifth of its room in the first frame.
          expect(
            (edges[i] - edges[i - 1]).abs(),
            lessThanOrEqualTo(14),
            reason: '$name, frame $i: $edges',
          );
          // No edge goes out and comes back within a frame.
          if (i + 1 < edges.length) {
            final a = edges[i] - edges[i - 1], b = edges[i] - edges[i + 1];
            expect(
              a * b > 0 ? math.min(a.abs(), b.abs()) : 0,
              lessThanOrEqualTo(5),
              reason: '$name, frame $i: $edges',
            );
          }
        }
        expect(
          edges.last,
          closeTo(edges.first, .5),
          reason: '$name comes home',
        );
      }
    });
  });

  group('stepper', () {
    late double guests;
    setUp(() => guests = 2);
    Widget stepper({bool enabled = true, double min = 0, double max = 10}) =>
        StatefulBuilder(
          builder: (context, set) => GlassStepper(
            value: guests,
            min: min,
            max: max,
            semanticLabel: 'Guests',
            onChanged: !enabled ? null : (v) => set(() => guests = v),
          ),
        );

    testWidgets(
      'a tap on the plus raises it, on the minus lowers it; right to left the plus is on the left',
      (t) async {
        await t.pumpWidget(page(stepper()));
        final box = t.getRect(find.byType(GlassStepper));
        expect(
          box.size,
          const Size(93, 40),
          reason: 'a capsule of 93 x 32 with room for a finger',
        );
        await t.tapAt(box.centerRight - const Offset(20, 0));
        expect(guests, 3);
        await t.tapAt(box.centerLeft + const Offset(20, 0));
        await t.tapAt(box.centerLeft + const Offset(20, 0));
        expect(guests, 1);
        await t.pumpWidget(page(stepper(), way: TextDirection.rtl));
        await t.tapAt(box.centerLeft + const Offset(20, 0));
        expect(guests, 2);
      },
    );

    testWidgets('held, it steps again and again, and stops at the end', (
      t,
    ) async {
      await ready(t);
      await t.pumpWidget(page(stepper(), color: const Color(0xFFF2F2F7)));
      final box = t.getRect(find.byType(GlassStepper));
      // Between the edge and the glyph of each half.
      final minus = box.centerLeft + const Offset(10, 0),
          plus = box.centerRight - const Offset(10, 0);
      final g = await t.startGesture(box.centerRight - const Offset(20, 0));
      // Apple's: every half second.
      await t.pump(const Duration(milliseconds: 400));
      expect(guests, 2);
      final held = await see(t);
      expect(
        held.colour(plus)[0],
        lessThan(held.colour(minus)[0] - 12),
        reason: 'the half held down is darker',
      );
      await t.pump(const Duration(milliseconds: 200));
      expect(guests, 3);
      await t.pump(const Duration(milliseconds: 500));
      expect(guests, 4);
      await t.pump(const Duration(seconds: 5));
      expect(guests, 10);
      await g.up();
      final rest = await see(t);
      expect(rest.colour(plus), rest.colour(minus));
    });

    testWidgets(
      'the arrows step it, and a screen reader hears its value and can change it',
      (t) async {
        final heard = t.ensureSemantics();
        await t.pumpWidget(page(stepper()));
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await t.pump();
        expect(guests, 3);
        for (var i = 0; i < 2; i++) {
          await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
          await t.pump();
        }
        expect(guests, 1);
        await t.sendKeyEvent(LogicalKeyboardKey.end);
        await t.pump();
        expect(guests, 10);
        final node = t.getSemantics(find.bySemanticsLabel('Guests'));
        expect(node.value, '10');
        // At the top it can only go down.
        expect(
          node.getSemanticsData().hasAction(SemanticsAction.decrease),
          isTrue,
        );
        expect(
          node.getSemanticsData().hasAction(SemanticsAction.increase),
          isFalse,
        );
        heard.dispose();
      },
    );

    testWidgets('it keeps Apple\'s size at larger text', (t) async {
      await t.pumpWidget(page(stepper()));
      final size = t.getSize(find.byType(GlassStepper));
      for (final text in [33 / 17, 3.0]) {
        await t.pumpWidget(page(stepper(), text: text));
        expect(
          t.getSize(find.byType(GlassStepper)),
          size,
          reason: 'text $text',
        );
      }
    });

    testWidgets(
      'a sign at its end greys to Apple\'s tertiary grey; off, the others keep their ink',
      (t) async {
        await ready(t);
        for (final (value, on) in [(0.0, true), (0.0, false), (2.0, false)]) {
          guests = value;
          await t.pumpWidget(
            page(stepper(enabled: on), color: const Color(0xFFF2F2F7)),
          );
          await t.pumpAndSettle();
          final box = t.getRect(find.byType(GlassStepper)), seen = await see(t);
          double darkest(Offset at) {
            var d = 255.0;
            for (var x = at.dx - 8; x < at.dx + 8; x++) {
              for (var y = at.dy - 8; y < at.dy + 8; y++) {
                d = math.min(d, seen.at(Offset(x, y)));
              }
            }
            return d;
          }

          final minus = darkest(box.center - Offset(box.width / 4, 0)),
              plus = darkest(box.center + Offset(box.width / 4, 0));
          expect(
            plus,
            lessThan(80),
            reason: 'value $value, on $on: plus $plus',
          );
          expect(
            minus,
            value == 0 ? closeTo(178, 12) : lessThan(80),
            reason: 'value $value, on $on: minus $minus',
          );
        }
      },
    );

    testWidgets('it lets the colours of the page through as Apple\'s', (
      t,
    ) async {
      await ready(t);
      const green = Color(0xFF6E823C);
      for (final (brightness, part, own) in [
        (Brightness.light, .914, 5.2),
        (Brightness.dark, .921, 18.5),
      ]) {
        await t.pumpWidget(
          page(stepper(), color: green, brightness: brightness),
        );
        await t.pumpAndSettle();
        final box = t.getRect(find.byType(GlassStepper)),
            seen = (await see(t)).colour(box.centerLeft + const Offset(6, 0));
        for (final (i, c) in [110, 130, 60].indexed) {
          expect(seen[i], closeTo(part * c + own, 1.8), reason: '$brightness');
        }
      }
    });

    testWidgets(
      'off, it looks as it does on, as Apple\'s, and nothing changes it',
      (t) async {
        await t.pumpWidget(page(stepper(enabled: false)));
        expect(
          find.descendant(
            of: find.byType(GlassStepper),
            matching: find.byWidgetPredicate(
              (w) => '${w.runtimeType}' == 'Faint',
            ),
          ),
          findsNothing,
        );
        final box = t.getRect(find.byType(GlassStepper));
        await t.tapAt(box.centerRight - const Offset(20, 0));
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await t.pump();
        expect(guests, 2);
      },
    );
  });

  group('checkbox and radio', () {
    final box = find.byWidgetPredicate(
      (w) =>
          w is CustomPaint && w.painter.runtimeType.toString() == '_BoxPainter',
    );

    Widget mac(Widget child) => GlassSizes.desktop(child: child);

    Widget check(
      bool? value,
      ValueChanged<bool>? onChanged, {
      GlassControlSize size = GlassControlSize.regular,
    }) => GlassCheckbox(
      value: value,
      tristate: true,
      size: size,
      label: const Text('Remind me'),
      onChanged: onChanged,
    );

    testWidgets(
      'a tap on the box or on its words checks and clears it; a mixed one is checked; Space does it from the keyboard',
      (t) async {
        bool? value = false;
        await t.pumpWidget(
          page(
            StatefulBuilder(
              builder: (context, set) =>
                  check(value, (v) => set(() => value = v)),
            ),
          ),
        );
        await t.tap(box);
        await t.pump();
        expect(value, isTrue);
        await t.tap(find.text('Remind me'));
        await t.pump();
        expect(value, isFalse);
        value = null;
        await t.pumpWidget(
          page(
            StatefulBuilder(
              builder: (context, set) =>
                  check(value, (v) => set(() => value = v)),
            ),
          ),
        );
        await t.tap(find.text('Remind me'));
        await t.pump();
        expect(
          value,
          isTrue,
          reason: "a mixed box is checked, as Apple's: the user never makes one mixed",
        );
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.space);
        await t.pump();
        expect(value, isFalse);
      },
    );

    testWidgets(
      "its box at each of a Mac's sizes: 12, 14, 16 and 18 points, the words 9, 11, 13 and 13 that far after it, their line as tall",
      (t) async {
        for (final (size, side, words, gap) in [
          (GlassControlSize.mini, 12.0, 9.0, 1.0),
          (GlassControlSize.small, 14.0, 11.0, 4.0),
          (GlassControlSize.regular, 16.0, 13.0, 5.0),
          (GlassControlSize.large, 18.0, 13.0, 5.0),
        ]) {
          await t.pumpWidget(page(mac(check(false, (_) {}, size: size))));
          expect(t.getSize(box), Size.square(side));
          final label = t.getRect(find.text('Remind me'));
          expect(
            label.left - t.getRect(box).right,
            moreOrLessEquals(gap),
            reason: size.name,
          );
          expect(label.height, moreOrLessEquals(side), reason: size.name);
          expect(
            label.center.dy,
            moreOrLessEquals(t.getRect(box).center.dy),
            reason: size.name,
          );
          expect(
            t
                .widget<RichText>(
                  find.descendant(
                    of: find.text('Remind me'),
                    matching: find.byType(RichText),
                  ),
                )
                .text
                .style!
                .fontSize,
            words,
          );
        }
      },
    );

    testWidgets(
      "clear, 10 % black; checked or mixed, a Mac's blue with a white mark; held, 10 % more; in the dark white instead of black",
      (t) async {
        await t.pumpWidget(page(mac(check(false, (_) {}))));
        expect(box, paints..rrect(color: const Color(0x1A000000)));
        await t.pumpWidget(page(mac(check(true, (_) {}))));
        expect(
          box,
          paints
            ..rrect(color: const Color(0xFF007AFF))
            ..path(color: const Color(0xFFFFFFFF), style: PaintingStyle.stroke),
        );
        final held = await t.startGesture(t.getCenter(box));
        await t.pump();
        expect(
          box,
          paints
            ..rrect(color: const Color(0xFF007AFF))
            ..rrect(color: const Color(0x1A000000))
            ..path(),
        );
        await held.up();
        await t.pumpAndSettle(); // a press stays shown its least time (RawButton's), then goes
        expect(
          box,
          isNot(
            paints
              ..rrect()
              ..rrect(),
          ),
        );
        await t.pumpWidget(
          page(mac(check(null, (_) {})), brightness: Brightness.dark),
        );
        await t.pumpAndSettle();
        expect(
          box,
          paints
            ..rrect(color: const Color(0xFF007AFF))
            ..rrect(color: const Color(0xFFFFFFFF)),
        );
        await t.pumpWidget(
          page(mac(check(false, (_) {})), brightness: Brightness.dark),
        );
        await t.pumpAndSettle();
        expect(box, paints..rrect(color: const Color(0x1AFFFFFF)));
      },
    );

    testWidgets(
      "an app's own accent fills a checked box in place of the Mac's blue",
      (t) async {
        await t.pumpWidget(
          stage(
            Center(child: check(true, (_) {})),
            accent: GlassAccent.from(const Color(0xFFFF2D55)),
          ),
        );
        expect(box, paints..rrect(color: const Color(0xFFFF2D55)));
      },
    );

    testWidgets(
      'off: no tap, the box 5 % (7.5 % checked), the mark and the words 26 %; a screen reader hears it checked, mixed or not',
      (t) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(page(check(true, null)));
        await t.tap(box, warnIfMissed: false);
        expect(
          box,
          paints
            ..rrect(color: const Color(0x13000000))
            ..path(color: const Color(0x42000000)),
        );
        expect(
          t
              .widget<RichText>(
                find.descendant(
                  of: find.text('Remind me'),
                  matching: find.byType(RichText),
                ),
              )
              .text
              .style!
              .color,
          const Color(0x42000000),
        );
        expect(
          t.getSemantics(find.byType(GlassCheckbox)),
          isSemantics(
            label: 'Remind me',
            hasCheckedState: true,
            isChecked: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
        await t.pumpWidget(page(check(null, (_) {})));
        expect(
          t.getSemantics(find.byType(GlassCheckbox)),
          isSemantics(
            hasCheckedState: true,
            isCheckStateMixed: true,
            hasEnabledState: true,
            isEnabled: true,
          ),
        );
        await t.pumpWidget(page(check(false, null)));
        expect(box, paints..rrect(color: const Color(0x0D000000)));
        handle.dispose();
      },
    );

    testWidgets(
      "in a window that is not the key one a checked box greys (14 %) and its check goes dark, as a Mac's does",
      (t) async {
        Widget behind(Widget child) =>
            page(WindowActive(active: false, child: mac(child)));
        await t.pumpWidget(behind(check(true, (_) {})));
        expect(
          box,
          paints
            ..rrect(color: const Color(0x24000000))
            ..path(color: const Color(0xDE000000)),
        );
        await t.pumpWidget(behind(check(false, (_) {})));
        expect(
          box,
          paints..rrect(color: const Color(0x1A000000)),
          reason: 'a clear box keeps its grey',
        );
      },
    );

    testWidgets(
      "at twice the text the box keeps its size in the middle of the words' first line, and long words wrap after it",
      (t) async {
        await t.pumpWidget(
          page(
            mac(
              SizedBox(
                width: 200,
                child: GlassCheckbox(
                  value: true,
                  label: const Text('Remind me the evening before we leave'),
                  onChanged: (_) {},
                ),
              ),
            ),
            text: 2,
          ),
        );
        final words = t.getRect(
              find.text('Remind me the evening before we leave'),
            ),
            mark = t.getRect(box);
        expect(mark.size, const Size.square(16));
        expect(
          words.height,
          greaterThan(64),
          reason: 'two lines or more, each 32 high',
        );
        expect(mark.center.dy - words.top, moreOrLessEquals(16));
        expect(
          words.right,
          lessThanOrEqualTo(t.getRect(find.byType(GlassCheckbox)).right),
        );
      },
    );

    testWidgets(
      'right to left: the box at the start, on the right, its words before it',
      (t) async {
        await t.pumpWidget(page(check(true, (_) {}), way: TextDirection.rtl));
        expect(
          t.getRect(box).left,
          greaterThan(t.getRect(find.text('Remind me')).right),
        );
      },
    );

    Widget sizes(
      int? value,
      ValueChanged<int?>? onChanged, {
      Axis axis = Axis.vertical,
      GlassControlSize size = GlassControlSize.regular,
    }) => GlassRadioGroup<int>(
      groupValue: value,
      onChanged: onChanged,
      label: const Text('Size'),
      axis: axis,
      size: size,
      children: const [
        GlassRadio(value: 0, label: Text('Small')),
        GlassRadio(value: 1, label: Text('Medium')),
        GlassRadio(value: 2, label: Text('Large')),
      ],
    );

    testWidgets(
      'a radio group\'s brightness is that of its question and of its buttons',
      (t) async {
        await t.pumpWidget(
          stage(
            GlassRadioGroup<int>(
              groupValue: 0,
              onChanged: (_) {},
              label: const Text('Size'),
              brightness: Brightness.dark,
              children: const [
                GlassRadio(value: 0, label: Text('Small')),
                GlassRadio(
                  value: 1,
                  brightness: Brightness.light,
                  label: Text('Medium'),
                ),
              ],
            ),
          ),
        );
        double light(String words) =>
            DefaultTextStyle.of(t.element(find.text(words))).style.color!
                .computeLuminance();
        expect(light('Size'), greaterThan(.9));
        expect(light('Small'), greaterThan(.9));
        expect(light('Medium'), lessThan(.1), reason: 'its own');
      },
    );

    testWidgets(
      'a radio group: a tap on a button or its words chooses it, the arrows move the choice, one Tab stop for the group',
      (t) async {
        int? value = 1;
        await t.pumpWidget(
          page(
            StatefulBuilder(
              builder: (context, set) =>
                  sizes(value, (v) => set(() => value = v)),
            ),
          ),
        );
        await t.tap(find.text('Small'));
        await t.pump();
        expect(value, 0);
        await t.tap(box.at(2));
        await t.pump();
        expect(value, 2);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await t.pump();
        expect(value, 1);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await t.pump();
        expect(value, 2);
      },
    );

    testWidgets(
      "its buttons one under another Apple's step apart, or as far as a tap reaches where that is more; side by side 8 apart, the question 8 before them on the first one's line",
      (t) async {
        Widget under(RawTapTargets targets, Widget child) =>
            RawTapTargetScope(targets: targets, child: child);
        for (final (size, step) in [
          (GlassControlSize.mini, 18.0),
          (GlassControlSize.small, 20.25),
          (GlassControlSize.regular, 22.5),
          (GlassControlSize.large, 24.0),
        ]) {
          for (final (targets, least) in [
            (const RawTapTargets(touch: Size.zero, pointer: Size.zero), 0.0),
            (glassTapTargets.copyWith(input: RawInput.pointer), 24.0),
            (glassTapTargets.copyWith(input: RawInput.touch), 28.0),
          ]) {
            await t.pumpWidget(
              page(mac(under(targets, sizes(1, (_) {}, size: size)))),
            );
            expect(
              t.getRect(box.at(1)).top - t.getRect(box.at(0)).top,
              moreOrLessEquals(math.max(step, least)),
              reason: '${size.name}, at least $least',
            );
            expect(t.getRect(box.at(2)).left, t.getRect(box.at(0)).left);
          }
        }
        final question = t.getRect(find.text('Size'));
        expect(t.getRect(box.at(0)).left - question.right, moreOrLessEquals(8));
        expect(
          question.bottom,
          moreOrLessEquals(t.getRect(find.text('Small')).bottom),
        );
        await t.pumpWidget(page(mac(sizes(1, (_) {}, axis: Axis.horizontal))));
        expect(
          t.getRect(box.at(1)).left - t.getRect(find.text('Small')).right,
          moreOrLessEquals(8),
        );
        expect(t.getRect(box.at(1)).top, t.getRect(box.at(0)).top);
      },
    );

    testWidgets(
      'in a GlassHost, boxes and buttons one under another stand 24 apart on a Mac and 34 on a phone',
      (t) async {
        for (final (platform, step) in [
          (TargetPlatform.macOS, 24.0),
          (TargetPlatform.iOS, 34.0),
        ]) {
          // A fresh tree for each platform: the platform is the device's, never one that changes under a built tree.
          debugDefaultTargetPlatformOverride = platform;
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(
            WidgetsApp(
              color: const Color(0xFF0088FF),
              builder: (context, _) => GlassHost(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      check(true, (_) {}),
                      check(false, (_) {}),
                      sizes(1, (_) {}),
                    ],
                  ),
                ),
              ),
            ),
          );
          expect(
            t.getRect(box.at(1)).top - t.getRect(box.at(0)).top,
            moreOrLessEquals(step),
            reason: '$platform: checkboxes',
          );
          expect(
            t.getRect(box.at(3)).top - t.getRect(box.at(2)).top,
            moreOrLessEquals(step),
            reason: '$platform: radio buttons',
          );
          expect(
            t.getRect(box.at(4)).top - t.getRect(box.at(3)).top,
            moreOrLessEquals(step),
            reason: '$platform: radio buttons',
          );
        }
        debugDefaultTargetPlatformOverride = null;
      },
    );

    testWidgets(
      "a chosen button: the Mac's blue with a white dot of 5 (4 at the mini size); a screen reader hears one of a group",
      (t) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(page(mac(sizes(1, (_) {}))));
        expect(
          box.at(1),
          paints
            ..rrect(color: const Color(0xFF007AFF))
            ..circle(color: const Color(0xFFFFFFFF), radius: 2.5),
        );
        expect(box.at(0), paints..rrect(color: const Color(0x1A000000)));
        expect(
          t.getSemantics(find.byType(GlassRadio<int>).at(1)),
          isSemantics(
            label: 'Medium',
            hasCheckedState: true,
            isChecked: true,
            isInMutuallyExclusiveGroup: true,
            hasEnabledState: true,
            isEnabled: true,
          ),
        );
        await t.pumpWidget(
          page(mac(sizes(1, (_) {}, size: GlassControlSize.mini))),
        );
        expect(
          box.at(1),
          paints
            ..rrect()
            ..circle(radius: 2),
        );
        handle.dispose();
      },
    );

    testWidgets(
      "a group that is off: no tap, its buttons grey, its question keeps its ink, as Apple's",
      (t) async {
        await t.pumpWidget(page(mac(sizes(1, null))));
        await t.tap(find.text('Small'), warnIfMissed: false);
        await t.pump();
        expect(
          box.at(1),
          paints
            ..rrect(color: const Color(0x13000000))
            ..circle(color: const Color(0x42000000)),
        );
        expect(box.at(0), paints..rrect(color: const Color(0x0D000000)));
        final style = (String words) => t
            .widget<RichText>(
              find.descendant(
                of: find.text(words),
                matching: find.byType(RichText),
              ),
            )
            .text
            .style!
            .color;
        expect(style('Small'), const Color(0x42000000));
        expect(style('Size'), const Color(0xD9000000));
      },
    );

    TextStyle set(WidgetTester t, String words) => t
        .widget<RichText>(
          find.descendant(
            of: find.text(words),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style!;

    testWidgets(
      "with a phone's sizes its words are an iPhone's 17, as those round it, and the box is as high as their line",
      (t) async {
        for (final (size, side, words, gap) in [
          (GlassControlSize.mini, 18.0, 13.0, 6.0),
          (GlassControlSize.small, 20.0, 15.0, 7.0),
          (GlassControlSize.regular, 22.0, 17.0, 8.0),
          (GlassControlSize.large, 25.0, 17.0, 8.0),
        ]) {
          await t.pumpWidget(page(check(true, (_) {}, size: size)));
          expect(t.getSize(box), Size.square(side));
          final label = t.getRect(find.text('Remind me'));
          expect(label.left - t.getRect(box).right, moreOrLessEquals(gap));
          expect(label.height, moreOrLessEquals(side), reason: size.name);
          expect(
            label.center.dy,
            moreOrLessEquals(t.getRect(box).center.dy),
            reason: size.name,
          );
          expect(set(t, 'Remind me').fontSize, words);
        }
      },
    );

    testWidgets(
      "with a phone's sizes a second line begins under the first, the box stays on the first one's middle, and a press goes to one row alone",
      (t) async {
        final pressed = <int>[];
        const long = 'Remind everybody the evening before';
        await t.pumpWidget(
          page(
            RawTapTargetScope(
              targets: glassTapTargets.copyWith(input: RawInput.touch),
              child: SizedBox(
                width: 340,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (i, words) in ['Pack', long, 'Tickets'].indexed)
                      GlassCheckbox(
                        value: true,
                        label: Text(words),
                        onChanged: (_) => pressed.add(i),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
        final words = t.getRect(find.text(long)), mark = t.getRect(box.at(1));
        expect(words.height, greaterThanOrEqualTo(44));
        expect(words.left, moreOrLessEquals(mark.right + 8));
        expect(mark.center.dy, moreOrLessEquals(words.top + 11));
        final rows = [
          for (var i = 0; i < 3; i++)
            t.getRect(find.byType(GlassCheckbox).at(i)),
        ];
        for (var i = 0; i < 2; i++) {
          expect(rows[i].bottom, lessThanOrEqualTo(rows[i + 1].top + .01));
          expect(rows[i].height, greaterThanOrEqualTo(34));
          final edge = rows[i].bottom;
          await t.tapAt(Offset(mark.center.dx, edge - 1));
          await t.tapAt(Offset(mark.center.dx, edge + 1));
        }
        expect(pressed, [0, 1, 1, 2]);
      },
    );

    testWidgets(
      "with a phone's sizes a radio button's words and its group's question are 17 too, the buttons side by side 16 apart",
      (t) async {
        await t.pumpWidget(page(sizes(1, (_) {})));
        for (final words in ['Size', 'Small', 'Medium', 'Large']) {
          expect(set(t, words).fontSize, 17, reason: words);
        }
        expect(t.getSize(box.at(0)), const Size.square(22));
        expect(
          t.getRect(find.text('Size')).bottom,
          moreOrLessEquals(t.getRect(find.text('Small')).bottom),
        );
        await t.pumpWidget(page(sizes(1, (_) {}, axis: Axis.horizontal)));
        expect(
          t.getRect(box.at(1)).left - t.getRect(find.text('Small')).right,
          moreOrLessEquals(16),
        );
      },
    );

    testWidgets(
      "with a phone's sizes a checked box has the accent of the other controls, not a Mac's blue",
      (t) async {
        for (final brightness in Brightness.values) {
          await t.pumpWidget(
            page(
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  check(true, (_) {}),
                  GlassCheckCircle(value: true, onChanged: (_) {}),
                ],
              ),
              brightness: brightness,
            ),
          );
          await t.pumpAndSettle();
          final accent = brightness == Brightness.light
              ? const Color(0xFF0088FF)
              : const Color(0xFF0091FF);
          expect(box, paints..rrect(color: accent), reason: brightness.name);
        }
      },
    );

    testWidgets(
      'buttons that have no room beside the question go under it, and side by side they go on in another line',
      (t) async {
        for (final way in TextDirection.values) {
          await t.pumpWidget(
            page(SizedBox(width: 180, child: sizes(1, (_) {})), way: way),
          );
          expect(t.takeException(), isNull);
          final question = t.getRect(find.text('Size'));
          expect(
            t.getRect(box.at(0)).top,
            greaterThanOrEqualTo(question.bottom),
          );
          expect(
            way == TextDirection.ltr
                ? t.getRect(box.at(0)).left - question.left
                : question.right - t.getRect(box.at(0)).right,
            moreOrLessEquals(0),
          );
          await t.pumpWidget(
            page(
              SizedBox(
                width: 300,
                child: sizes(1, (_) {}, axis: Axis.horizontal),
              ),
              way: way,
            ),
          );
          expect(t.takeException(), isNull);
          expect(
            t.getRect(box.at(2)).top,
            greaterThan(t.getRect(box.at(0)).bottom),
          );
        }
      },
    );
  });

  group('search in a bar', () {
    const lens = Key('lens');
    Widget searched({
      bool enabled = true,
      List<bool>? opened,
      GlobalKey<GlassBarSearchState>? key,
      ScrollController? scroll,
      TextEditingController? words,
      void Function(VoidCallback? open)? gave,
    }) => SizedBox(
      width: 440,
      height: 480,
      child: GlassBarSearch(
        key: key,
        enabled: enabled,
        controller: words,
        onOpenChanged: opened?.add,
        barBuilder: (context, open) {
          gave?.call(open);
          return GlassNavigationBar(
            title: const Text('Places'),
            trailing: [
              GlassButtonGroup(
                items: [
                  GlassBarItem(
                    icon: const SizedBox.square(key: lens, dimension: 24),
                    semanticLabel: 'Search',
                    onPressed: open,
                  ),
                ],
              ),
            ],
          );
        },
        resultsBuilder: (context, words) => ListView(
          padding: const EdgeInsets.only(top: 60),
          children: [
            for (final place in ['Porto', 'Positano', 'Lisbon'])
              if (place.toLowerCase().startsWith(words.toLowerCase()))
                SizedBox(height: 44, child: Text('Result $place')),
          ],
        ),
        child: ListView(
          controller: scroll,
          padding: const EdgeInsets.only(top: 60),
          children: [
            for (var i = 0; i < 40; i++)
              SizedBox(height: 44, child: Text('Row $i')),
          ],
        ),
      ),
    );
    Finder close() => find.descendant(
      of: find.byType(GlassSearchField),
      matching: find.byType(GlassButton),
    );
    // The root of the semantics tree, from any widget's node.
    SemanticsNode rootOf(WidgetTester t) {
      var root = t.getSemantics(find.byType(GlassSearchField).first);
      while (root.parent != null) {
        root = root.parent!;
      }
      return root;
    }

    bool typing(WidgetTester t) =>
        t.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus;

    testWidgets(
      'the search button gives way to the field across the bar, with the keyboard; the results take the page\'s place; the round button brings both back',
      (t) async {
        await ready(t);
        final opened = <bool>[], words = TextEditingController();
        addTearDown(words.dispose);
        await t.pumpWidget(page(searched(opened: opened, words: words)));
        expect(find.byType(GlassSearchField), findsNothing);
        expect(find.text('Row 0').hitTestable(), findsOneWidget);
        await t.tap(find.byKey(lens));
        await t.pumpAndSettle();
        // On the bar's row, 20 in from its sides: 48 high on a row of 44.
        expect(
          t.getRect(find.byType(GlassSearchField)),
          const Rect.fromLTWH(20, -2, 400, 48),
        );
        expect(typing(t), isTrue);
        expect(find.text('Result Porto').hitTestable(), findsOneWidget);
        expect(find.text('Row 0').hitTestable(), findsNothing);
        expect(find.byKey(lens).hitTestable(), findsNothing);
        await t.enterText(find.byType(EditableText), 'po');
        await t.pump();
        expect(find.text('Result Porto'), findsOneWidget);
        expect(find.text('Result Positano'), findsOneWidget);
        expect(find.text('Result Lisbon'), findsNothing);
        await t.tap(close());
        await t.pumpAndSettle();
        expect(find.byType(GlassSearchField), findsNothing);
        expect(words.text, isEmpty);
        expect(find.text('Row 0').hitTestable(), findsOneWidget);
        expect(opened, [true, false]);
      },
    );

    testWidgets(
      'open, its field is a text field of its own for a screen reader, apart from what is round it, and takes what it is given',
      (t) async {
        final h = t.ensureSemantics();
        final key = GlobalKey<GlassBarSearchState>();
        await t.pumpWidget(
          page(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Before'),
                searched(key: key),
                const Text('After'),
              ],
            ),
          ),
        );
        key.currentState!.open();
        await t.pumpAndSettle();
        final nodes = <SemanticsNode>[];
        void walk(SemanticsNode n) {
          nodes.add(n);
          n.visitChildren((c) {
            walk(c);
            return true;
          });
        }

        walk(rootOf(t));
        final fields = [
          for (final n in nodes)
            if (n.getSemanticsData().flagsCollection.isTextField) n,
        ];
        expect(fields, hasLength(1));
        final field = fields.single, data = field.getSemanticsData();
        expect(data.label, 'Search', reason: 'not merged with Before or After');
        expect(data.flagsCollection.isFocused, Tristate.isTrue);
        expect(
          field.childrenCount,
          0,
          reason: 'the results and the close button are not inside it',
        );
        // Its node lies where the field is drawn, not over the whole search.
        expect(field.rect.height, lessThan(60));
        expect(field.rect.width, lessThan(400));
        expect([
          for (final n in nodes) n.getSemanticsData().label,
        ], containsAll(['Before', 'After']));
        // A screen reader's text reaches it, and the results follow.
        field.owner!.performAction(field.id, SemanticsAction.setText, 'Lis');
        await t.pumpAndSettle();
        expect(find.text('Result Lisbon'), findsOneWidget);
        expect(find.text('Result Porto'), findsNothing);
        h.dispose();
      },
    );

    testWidgets(
      'a text field and a search field are text fields of their own, also with nothing round them to set them apart',
      (t) async {
        final h = t.ensureSemantics();
        await t.pumpWidget(
          page(
            const SizedBox(
              width: 400,
              height: 200,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: GlassTextField(hintText: 'Name'),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 80,
                    child: GlassSearchField(),
                  ),
                  Positioned(left: 0, bottom: 0, child: Text('Below')),
                ],
              ),
            ),
          ),
        );
        final labels = <String>[];
        final fields = <String>[];
        void walk(SemanticsNode n) {
          final d = n.getSemanticsData();
          labels.add(d.label);
          if (d.flagsCollection.isTextField) fields.add(d.label);
          // What is merged into it is no element of its own.
          if (n.mergeAllDescendantsIntoThisNode) return;
          n.visitChildren((c) {
            walk(c);
            return true;
          });
        }

        walk(rootOf(t));
        expect(fields, ['Name', 'Search']);
        expect(labels, contains('Below'));
        h.dispose();
      },
    );

    testWidgets(
      'Escape ends it, and the keyboard goes back to the search button',
      (t) async {
        await ready(t);
        await t.pumpWidget(page(searched()));
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        final button = FocusManager.instance.primaryFocus;
        expect(
          button?.context?.findAncestorWidgetOfExactType<GlassButtonGroup>(),
          isNotNull,
        );
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(typing(t), isTrue);
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(find.byType(GlassSearchField), findsNothing);
        expect(FocusManager.instance.primaryFocus, same(button));
      },
    );

    testWidgets('off, the bar\'s search button is faint and starts nothing', (
      t,
    ) async {
      await ready(t);
      VoidCallback? open = () {};
      final key = GlobalKey<GlassBarSearchState>();
      await t.pumpWidget(
        page(searched(enabled: false, key: key, gave: (o) => open = o)),
      );
      expect(open, isNull);
      await t.tap(find.byKey(lens), warnIfMissed: false);
      key.currentState!.open();
      await t.pumpAndSettle();
      expect(find.byType(GlassSearchField), findsNothing);
      expect(key.currentState!.isOpen, isFalse);
    });

    testWidgets(
      'the page stays built under the results and is where it was scrolled to when the search ends',
      (t) async {
        await ready(t);
        final scroll = ScrollController(),
            key = GlobalKey<GlassBarSearchState>();
        addTearDown(scroll.dispose);
        await t.pumpWidget(page(searched(scroll: scroll, key: key)));
        scroll.jumpTo(300);
        await t.pump();
        key.currentState!.open();
        await t.pumpAndSettle();
        expect(key.currentState!.isOpen, isTrue);
        expect(find.text('Row 7', skipOffstage: false), findsOneWidget);
        key.currentState!.close();
        await t.pumpAndSettle();
        expect(scroll.offset, 300);
      },
    );

    testWidgets(
      'the bar and the field cross-fade over a quarter of a second, both ways',
      (t) async {
        await ready(t);
        await t.pumpWidget(page(searched()));
        double faded(Finder of) => t
            .widget<FadeTransition>(
              find
                  .ancestor(of: of, matching: find.byType(FadeTransition))
                  .first,
            )
            .opacity
            .value;
        await t.tap(find.byKey(lens));
        await t.pump();
        await t.pump(const Duration(milliseconds: 125));
        expect(
          faded(find.byType(GlassSearchField)),
          moreOrLessEquals(.5, epsilon: .05),
        );
        expect(
          faded(find.byType(GlassNavigationBar)),
          moreOrLessEquals(.5, epsilon: .05),
        );
        await t.pump(const Duration(milliseconds: 130));
        expect(faded(find.byType(GlassSearchField)), 1);
        expect(faded(find.byType(GlassNavigationBar)), 0);
        await t.tap(close());
        await t.pump();
        await t.pump(const Duration(milliseconds: 125));
        expect(
          faded(find.byType(GlassSearchField)),
          moreOrLessEquals(.5, epsilon: .05),
        );
        await t.pumpAndSettle();
        expect(find.byType(GlassSearchField), findsNothing);
      },
    );

    for (final (way, text, brightness) in [
      (TextDirection.rtl, 1.0, Brightness.light),
      (TextDirection.ltr, 53 / 17, Brightness.dark),
    ]) {
      testWidgets(
        '${way.name}, text x${text.toStringAsFixed(2)}, ${brightness.name}: the field keeps the bar\'s row and its 48 points; a screen reader hears only what shows',
        (t) async {
          await ready(t);
          final semantics = t.ensureSemantics();
          await t.pumpWidget(
            page(searched(), way: way, text: text, brightness: brightness),
          );
          await t.tap(find.byKey(lens));
          await t.pumpAndSettle();
          expect(
            t.getRect(find.byType(GlassSearchField)),
            const Rect.fromLTWH(20, -2, 400, 48),
          );
          expect(t.takeException(), isNull);
          var root = t.getSemantics(find.byType(GlassBarSearch));
          while (root.parent != null) {
            root = root.parent!;
          }
          List<String> heard(SemanticsNode node) {
            final all = [if (node.label.isNotEmpty) node.label];
            node.visitChildren((child) {
              all.addAll(heard(child));
              return true;
            });
            return all;
          }

          expect(heard(root), containsAll(['Result Porto', 'Close']));
          expect(
            heard(root),
            isNot(anyOf(contains('Row 0'), contains('Search places'))),
          );
          semantics.dispose();
        },
      );
    }
  });

  group('command palette', () {
    final ran = <String>[];
    setUp(ran.clear);
    List<GlassCommand> commands() => [
      GlassCommand(
        label: 'New Album',
        shortcut: const SingleActivator(
          LogicalKeyboardKey.keyN,
          meta: true,
          shift: true,
        ),
        onPressed: () => ran.add('new'),
      ),
      GlassCommand(
        label: 'Share Photograph',
        shortcut: const SingleActivator(LogicalKeyboardKey.keyS, meta: true),
        onPressed: () => ran.add('share'),
      ),
      GlassCommand(
        label: 'Show on Map',
        keywords: const ['place', 'where'],
        shortcut: const SingleActivator(LogicalKeyboardKey.keyM, meta: true),
        onPressed: () => ran.add('map'),
      ),
      const GlassCommand(label: 'Print', onPressed: null),
      GlassCommand(
        label: 'Delete Photograph',
        isDestructiveAction: true,
        shortcut: const SingleActivator(
          LogicalKeyboardKey.backspace,
          meta: true,
        ),
        onPressed: () => ran.add('delete'),
      ),
    ];
    Widget routed({
      Size size = const Size(440, 480),
      Brightness brightness = Brightness.light,
      double text = 1,
      TextDirection way = TextDirection.ltr,
      bool calm = false,
      List<GlassCommand>? offered,
      FocusNode? opener,
    }) => stage(
      Builder(
        builder: (context) => RawMotionScope(
          mode: calm ? RawMotionMode.reduced : RawMotionMode.full,
          child: MediaQuery(
            data: MediaQuery.of(context).copyWith(size: size),
            child: SizedBox.fromSize(
              size: size,
              child: Navigator(
                onGenerateRoute: (_) => PageRouteBuilder<void>(
                  pageBuilder: (context, _, _) => Center(
                    child: Focus(
                      focusNode: opener,
                      child: GestureDetector(
                        onTap: () => showGlassCommandPalette(
                          context,
                          commands: offered ?? commands(),
                        ),
                        child: const SizedBox(
                          width: 80,
                          height: 40,
                          child: Text('Open'),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      brightness: brightness,
      text: text,
      way: way,
    );
    Future<void> open(WidgetTester t) async {
      await t.tap(find.text('Open'));
      await t.pumpAndSettle();
    }

    Finder marked() => find.byWidgetPredicate(
      (w) =>
          w is CustomPaint &&
          w.painter?.runtimeType.toString() == '_MarkBehind',
    );
    String? markedOn(WidgetTester t) {
      final on = marked();
      if (on.evaluate().isEmpty) return null;
      return t
          .widget<Text>(
            find.descendant(of: on, matching: find.byType(Text)).first,
          )
          .data;
    }

    Future<void> type(WidgetTester t, String words) async {
      await t.enterText(find.byType(EditableText), words);
      await t.pump();
    }

    testWidgets(
      'it lies under the bar\'s row with the keyboard in its field; what is typed finds commands, the first marked; the arrows move the mark; Enter runs it as the palette goes',
      (t) async {
        await ready(t);
        await t.pumpWidget(routed());
        await open(t);
        // The screen less 16 on each side, 12 under a bar row of 44.
        expect(
          t.getRect(find.byType(GlassCommandPalette)).topLeft,
          const Offset(16, 56),
        );
        expect(t.getSize(find.byType(GlassCommandPalette)).width, 408);
        expect(
          t.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
          isTrue,
        );
        // Each key on its own; the signs drawn, as no face can be counted on to have them.
        expect(
          t
              .widgetList<ShortcutKeySign>(find.byType(ShortcutKeySign))
              .map((k) => k.name)
              .join(),
          allOf(contains('⇧⌘N'), contains('⌘⌫')),
        );
        for (final sign in ['⇧', '⌘', '⌫']) {
          expect(
            find.textContaining(sign),
            findsNothing,
            reason: '$sign is drawn',
          );
        }
        expect(markedOn(t), 'New Album');
        await type(t, 'sh');
        expect(find.text('New Album'), findsNothing);
        expect(find.text('Share Photograph'), findsOneWidget);
        expect(find.text('Show on Map'), findsOneWidget);
        expect(markedOn(t), 'Share Photograph');
        await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await t.pump();
        expect(markedOn(t), 'Show on Map');
        expect(
          t.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
          isTrue,
        );
        await t.testTextInput.receiveAction(TextInputAction.go);
        await t.pumpAndSettle();
        expect(ran, ['map']);
        expect(find.byType(GlassCommandPalette), findsNothing);
      },
      // With Apple's signs for the keys.
      variant: TargetPlatformVariant.only(.iOS),
    );

    testWidgets(
      'a command is found by each word in its label or keywords; labels that start with what was typed come first',
      (t) async {
        await ready(t);
        await t.pumpWidget(routed());
        await open(t);
        List<String?> shown() => [
          for (final e
              in find
                  .descendant(
                    of: find.byType(SingleChildScrollView),
                    matching: find.byType(Text),
                  )
                  .evaluate())
            if ((e.widget as Text).data case final words?
                when words.contains(RegExp('[a-z]')))
              words,
        ];
        await type(t, 'where');
        expect(shown(), ['Show on Map']);
        await type(t, 'photo share');
        expect(shown(), ['Share Photograph']);
        await type(t, 'p');
        expect(shown(), [
          'Print',
          'Share Photograph',
          'Show on Map',
          'Delete Photograph',
        ]);
        // Print can't be chosen: the mark passes over it.
        expect(markedOn(t), 'Share Photograph');
        final full = t.getSize(find.byType(GlassCommandPalette)).height;
        await type(t, 'zzz');
        expect(find.text('No commands'), findsOneWidget);
        // With nothing found it shrinks to its content: field, line and the one line saying so, 10 in on each side.
        final empty = t.getSize(find.byType(GlassCommandPalette)).height;
        expect(empty, lessThan(full));
        final line =
            1 /
            MediaQuery.devicePixelRatioOf(
              t.element(find.byType(GlassCommandPalette)),
            );
        expect(empty, moreOrLessEquals(10 + 48 + line + 48 + 10, epsilon: .01));
        expect(marked(), findsNothing);
        await t.testTextInput.receiveAction(TextInputAction.go);
        await t.pumpAndSettle();
        expect(ran, isEmpty);
        expect(find.byType(GlassCommandPalette), findsOneWidget);
      },
      variant: TargetPlatformVariant.only(.iOS),
    );

    testWidgets(
      'the arrows go round the ends and pass over what can\'t be chosen; a tap on it does nothing',
      (t) async {
        await ready(t);
        await t.pumpWidget(routed());
        await open(t);
        final seen = <String?>[];
        for (var i = 0; i < 4; i++) {
          await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await t.pump();
          seen.add(markedOn(t));
        }
        expect(seen, [
          'Share Photograph',
          'Show on Map',
          'Delete Photograph',
          'New Album',
        ]);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await t.pump();
        expect(markedOn(t), 'Delete Photograph');
        await t.tap(find.text('Print'));
        await t.pumpAndSettle();
        expect(ran, isEmpty);
        expect(find.byType(GlassCommandPalette), findsOneWidget);
        await t.tap(find.text('Share Photograph'));
        await t.pumpAndSettle();
        expect(ran, ['share']);
      },
    );

    // A command palette's rows: on an iPad only a press lights one, as in a menu.
    testWidgets('on a desktop a pointer moves the mark; on an iPad it stays', (
      t,
    ) async {
      await ready(t);
      for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
        final desk = platform == TargetPlatform.macOS;
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          RawPlatformScope(
            platform: platform,
            child: routed(size: const Size(744, 600)),
          ),
        );
        await open(t);
        final first = markedOn(t),
            mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        await mouse.moveTo(t.getCenter(find.text('Show on Map')));
        await t.pump();
        expect(markedOn(t), desk ? 'Show on Map' : first, reason: '$platform');
        await mouse.moveTo(t.getCenter(find.text('Print')));
        await t.pump();
        expect(markedOn(t), desk ? 'Show on Map' : first, reason: '$platform');
        await mouse.removePointer();
      }
    });

    testWidgets(
      'Escape and a tap on the page close it with nothing run; the keyboard goes back to where it was',
      (t) async {
        await ready(t);
        final opener = FocusNode();
        addTearDown(opener.dispose);
        await t.pumpWidget(routed(opener: opener));
        opener.requestFocus();
        await t.pump();
        await open(t);
        expect(opener.hasFocus, isFalse);
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        expect(find.byType(GlassCommandPalette), findsNothing);
        expect(opener.hasFocus, isTrue);
        await open(t);
        await t.tapAt(const Offset(220, 470));
        await t.pumpAndSettle();
        expect(find.byType(GlassCommandPalette), findsNothing);
        expect(ran, isEmpty);
      },
    );

    testWidgets(
      'a screen reader hears a dialog of buttons, each with its keys, the marked one selected',
      (t) async {
        await ready(t);
        final semantics = t.ensureSemantics();
        await t.pumpWidget(routed());
        await open(t);
        expect(find.bySemanticsLabel('Commands'), findsOneWidget);
        expect(
          t.getSemantics(find.text('New Album')),
          isSemantics(
            label: 'New Album',
            hint: 'Shift Command N',
            isButton: true,
            isSelected: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
        expect(
          t.getSemantics(find.text('Share Photograph')),
          isSemantics(
            label: 'Share Photograph',
            hint: 'Command S',
            isSelected: false,
            isEnabled: true,
          ),
        );
        expect(
          t.getSemantics(find.text('Print')),
          isSemantics(
            label: 'Print',
            isButton: true,
            isEnabled: false,
            hasTapAction: false,
          ),
        );
        expect(
          t.getSemantics(find.text('Delete Photograph')),
          isSemantics(label: 'Delete Photograph', hint: 'Command Delete'),
        );
        semantics.dispose();
      },
      variant: TargetPlatformVariant.only(.iOS),
    );

    testWidgets(
      'on Windows and Linux its keys are in the words on those keyboards, seen and heard',
      (t) async {
        await ready(t);
        const album = SingleActivator(
          LogicalKeyboardKey.keyN,
          control: true,
          shift: true,
        );
        final semantics = t.ensureSemantics();
        await t.pumpWidget(
          routed(
            offered: [
              GlassCommand(
                label: 'New Album',
                shortcut: album,
                onPressed: () {},
              ),
              GlassCommand(
                label: 'Delete Photograph',
                shortcut: const SingleActivator(
                  LogicalKeyboardKey.delete,
                  alt: true,
                ),
                onPressed: () {},
              ),
            ],
          ),
        );
        await open(t);
        final keys = find.byType(ShortcutKeySign);
        // The system's order, which ui_core knows.
        final order = rawShortcutKeys(t.element(keys.first), album);
        expect(order, unorderedEquals(['Ctrl', 'Shift', 'N']));
        expect(t.widgetList<ShortcutKeySign>(keys).map((k) => k.name), [
          ...order,
          'Alt',
          'Del',
        ]);
        for (final word in ['Ctrl', 'Shift', 'Alt', 'Del']) {
          expect(find.text(word), findsOneWidget, reason: '$word is written');
        }
        expect(
          t.getRect(keys.at(1)).left - t.getRect(keys.at(0)).right,
          closeTo(3, .01),
        );
        expect(
          t.getSemantics(find.text('New Album')),
          isSemantics(label: 'New Album', hint: order.join(' ')),
        );
        expect(
          t.getSemantics(find.text('Delete Photograph')),
          isSemantics(label: 'Delete Photograph', hint: 'Alt Del'),
        );
        semantics.dispose();
      },
      variant: const TargetPlatformVariant({.windows, .linux}),
    );

    testWidgets(
      'past the room it has, its commands scroll, and the marked one stays in sight',
      (t) async {
        await ready(t);
        await t.pumpWidget(
          routed(
            offered: [
              for (var i = 0; i < 30; i++)
                GlassCommand(
                  label: 'Command $i',
                  onPressed: () => ran.add('$i'),
                ),
            ],
          ),
        );
        await open(t);
        final box = t.getRect(find.byType(GlassCommandPalette));
        // 16 above the foot of the screen.
        expect(box.bottom, 464);
        await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await t.pumpAndSettle();
        expect(markedOn(t), 'Command 29');
        final last = t.getRect(find.text('Command 29'));
        expect(last.bottom, lessThanOrEqualTo(box.bottom));
        expect(last.top, greaterThan(box.top));
      },
    );

    testWidgets(
      'on a wide screen it is 520 wide, under a bar row of 64, on glass rounded by 28; on a phone by 34',
      (t) async {
        await ready(t, size: const Size(1024, 768));
        await t.pumpWidget(routed(size: const Size(1024, 768)));
        await open(t);
        expect(
          t.getRect(find.byType(GlassCommandPalette)).topLeft,
          const Offset(252, 72),
        );
        expect(t.getSize(find.byType(GlassCommandPalette)).width, 520);
        GlassShape shape() => t
            .widget<Glass>(
              find
                  .descendant(
                    of: find.byType(GlassCommandPalette),
                    matching: find.byType(Glass),
                  )
                  .first,
            )
            .shape;
        expect(shape().toString(), const GlassShape.rounded(28).toString());
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        await t.pumpAndSettle();
        await ready(t);
        await t.pumpWidget(routed());
        await open(t);
        expect(shape().toString(), const GlassShape.rounded(34).toString());
      },
    );

    testWidgets(
      'on an iPad and a Mac it is no higher than 480 however long the window is, more with larger text, and stays as high while one types; on a phone it takes the room there is and goes with what is found',
      (t) async {
        final many = [
          for (var i = 0; i < 40; i++)
            GlassCommand(label: 'Command $i', onPressed: () {}),
        ];
        double high() => t.getSize(find.byType(GlassCommandPalette)).height;
        Future<void> shut() async {
          await t.sendKeyEvent(LogicalKeyboardKey.escape);
          await t.pumpAndSettle();
        }

        for (final desk in [false, true]) {
          const size = Size(834, 1112);
          await ready(t, size: size);
          Widget wide({double text = 1, List<GlassCommand>? offered}) =>
              (desk ? GlassSizes.desktop : GlassSizes.touch)(
                child: routed(size: size, text: text, offered: offered ?? many),
              );
          await t.pumpWidget(wide());
          await open(t);
          expect(high(), 480);
          for (final (typed, found) in [
            ('command 1', findsNWidgets(13)),
            ('command 39', findsOneWidget),
            ('zzz', findsNothing),
            ('', findsWidgets),
          ]) {
            await type(t, typed);
            expect(high(), 480, reason: typed);
            expect(
              find.descendant(
                of: find.byType(SingleChildScrollView),
                matching: find.textContaining('Command '),
              ),
              found,
              reason: typed,
            );
          }
          await shut();
          // A few are as high as they need, and stay so.
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(wide(offered: commands()));
          await open(t);
          final few = high();
          expect(few, lessThan(300));
          await type(t, 'zzz');
          expect(high(), few);
          await shut();
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(wide(text: 1.5));
          await open(t);
          expect(high(), greaterThan(600));
          await shut();
        }
        const phone = Size(402, 874);
        await ready(t, size: phone);
        await t.pumpWidget(routed(size: phone, offered: many));
        await open(t);
        expect(high(), 874 - 56 - 16);
        await type(t, 'command 39');
        expect(high(), lessThan(200));
      },
    );

    testWidgets(
      'commands with a section stand together under its name, those without one first; what is typed brings the section with the best answer up; a screen reader hears the names as headings',
      (t) async {
        final handle = t.ensureSemantics();
        await ready(t);
        GlassCommand command(String label, [String? section]) => GlassCommand(
          label: label,
          section: section,
          onPressed: () => ran.add(label),
        );
        await t.pumpWidget(
          routed(
            offered: [
              command('Print the plan', 'File'),
              command('Go to Plans', 'Go'),
              command('Help'),
              command('Save', 'File'),
              command('Plan a week', 'Go'),
            ],
          ),
        );
        await open(t);
        List<String> shown() => [
          for (final text in t.widgetList<Text>(
            find.descendant(
              of: find.byType(SingleChildScrollView),
              matching: find.byType(Text),
            ),
          ))
            text.data!,
        ];
        expect(shown(), [
          'Help',
          'File',
          'Print the plan',
          'Save',
          'Go',
          'Go to Plans',
          'Plan a week',
        ]);
        for (final name in ['File', 'Go']) {
          expect(
            t.getSemantics(find.text(name)),
            isSemantics(label: name, isHeader: true),
          );
        }
        expect(
          t.getSemantics(find.text('Save')),
          isSemantics(label: 'Save', isButton: true),
        );
        // The arrows go from command to command, over the headings.
        expect(markedOn(t), 'Help');
        for (final next in ['Print the plan', 'Save', 'Go to Plans']) {
          await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await t.pump();
          expect(markedOn(t), next);
        }
        await type(t, 'plan');
        expect(shown(), [
          'Go',
          'Plan a week',
          'Go to Plans',
          'File',
          'Print the plan',
        ]);
        expect(markedOn(t), 'Plan a week');
        await t.testTextInput.receiveAction(TextInputAction.go);
        await t.pumpAndSettle();
        expect(ran, ['Plan a week']);
        handle.dispose();
      },
    );

    testWidgets(
      'on the way up a section\'s first command brings its name into sight with it',
      (t) async {
        await ready(t);
        await t.pumpWidget(
          routed(
            offered: [
              for (final section in ['One', 'Two', 'Three'])
                for (var i = 0; i < 9; i++)
                  GlassCommand(
                    label: '$section $i',
                    section: section,
                    onPressed: () {},
                  ),
            ],
          ),
        );
        await open(t);
        final box = t.getRect(find.byType(SingleChildScrollView));
        await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await t.pumpAndSettle();
        expect(markedOn(t), 'Three 8');
        while (markedOn(t) != 'Two 0') {
          await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
          await t.pumpAndSettle();
        }
        expect(t.getRect(find.text('Two')).top, greaterThanOrEqualTo(box.top));
        while (markedOn(t) != 'One 0') {
          await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
          await t.pumpAndSettle();
        }
        expect(t.getRect(find.text('One')).top, greaterThanOrEqualTo(box.top));
      },
    );

    testWidgets(
      'it comes larger and settles from its top, the page dimming; with less motion it only fades',
      (t) async {
        for (final calm in [false, true]) {
          await ready(t);
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(routed(calm: calm));
          await t.tap(find.text('Open'));
          await t.pump();
          await t.pump(const Duration(milliseconds: 34));
          final grown = t
              .widget<Transform>(
                find
                    .ancestor(
                      of: find.byType(GlassCommandPalette),
                      matching: find.byType(Transform),
                    )
                    .first,
              )
              .transform
              .getMaxScaleOnAxis();
          if (calm) {
            expect(grown, 1);
          } else {
            expect(grown, greaterThan(1.02));
            expect(
              t.getRect(find.byType(GlassCommandPalette)).top,
              moreOrLessEquals(56, epsilon: .01),
            );
          }
          await t.pumpAndSettle();
          expect(t.getSize(find.byType(GlassCommandPalette)).width, 408);
          await t.sendKeyEvent(LogicalKeyboardKey.escape);
          await t.pumpAndSettle();
        }
      },
    );

    for (final (way, text, brightness) in [
      (TextDirection.rtl, 1.0, Brightness.dark),
      (TextDirection.ltr, 53 / 17, Brightness.light),
    ]) {
      testWidgets(
        '${way.name}, text x${text.toStringAsFixed(2)}, ${brightness.name}: the lens leads the field, keys at the far end, nothing overflows',
        (t) async {
          await ready(t);
          await t.pumpWidget(
            routed(way: way, text: text, brightness: brightness),
          );
          await open(t);
          expect(t.takeException(), isNull);
          final field = t.getRect(find.byType(EditableText)),
              keys = t.getRect(
                find
                    .ancestor(
                      of: find.byWidgetPredicate(
                        (w) => w is ShortcutKeySign && w.name == 'N',
                      ),
                      matching: find.byType(Wrap),
                    )
                    .first,
              ),
              words = t.getRect(find.text('New Album'));
          final palette = t.getRect(find.byType(GlassCommandPalette));
          if (way == TextDirection.rtl) {
            expect(keys.right, lessThan(words.left));
            expect(field.right, lessThan(palette.right - 40));
          } else {
            // In words they would leave it no room, and go under it.
            defaultTargetPlatform == TargetPlatform.iOS
                ? expect(keys.left, greaterThan(words.right))
                : expect(keys.top, greaterThanOrEqualTo(words.bottom));
            expect(field.left, greaterThan(palette.left + 40));
          }
        },
        variant: const TargetPlatformVariant({.iOS, .android}),
      );
    }
  });

  // Flutter's field takes a browser for a desktop's, and marks all its words as it gets the keyboard. Apple's on an iPhone and an iPad leave the
  // cursor where it was, or put it after the words (iOS 27.2).
  testWidgets(
    'with the keyboard back a field marks its words in a desktop app alone',
    (t) async {
      for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
        final fields =
            <String, Widget Function(TextEditingController, FocusNode)>{
              'text': (c, f) => GlassTextField(controller: c, focusNode: f),
              'search': (c, f) => GlassSearchField(controller: c, focusNode: f),
              'password': (c, f) =>
                  GlassPasswordField(controller: c, focusNode: f),
            };
        for (final MapEntry(key: name, value: field) in fields.entries) {
          final words = TextEditingController(text: 'Birch'),
              focus = FocusNode();
          await t.pumpWidget(
            GlassApp(
              key: UniqueKey(),
              home: RawPlatformScope(
                platform: platform,
                child: Center(child: field(words, focus)),
              ),
            ),
          );
          focus.requestFocus();
          await t.pumpAndSettle();
          final desk = platform == TargetPlatform.macOS;
          expect(
            words.selection.textInside(words.text),
            desk ? 'Birch' : '',
            reason: '$name, ${platform.name}',
          );
          if (!desk) {
            expect(words.selection.extentOffset, 5);
            words.selection = const TextSelection.collapsed(offset: 2);
            await t.pump();
            focus.unfocus();
            await t.pumpAndSettle();
            focus.requestFocus();
            await t.pumpAndSettle();
            expect(
              words.selection,
              const TextSelection.collapsed(offset: 2),
              reason: '$name, ${platform.name}',
            );
          }
          await t.pumpWidget(const SizedBox());
          words.dispose();
          focus.dispose();
        }
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );
}
