import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/tone.dart' show GlassStepFill;

// The numbers are Apple's, measured on its alert and confirmation dialog on the iOS 27.2 simulator.
void main() {
  late List<String> ran;
  setUp(() => ran = []);

  GlassAlertAction act(
    String label, {
    bool destructive = false,
    bool cancel = false,
    bool preferred = false,
    bool on = true,
  }) => GlassAlertAction(
    label: label,
    isDestructiveAction: destructive,
    cancel: cancel,
    isDefaultAction: preferred,
    onPressed: on ? () => ran.add(label) : null,
  );

  void onPhone(WidgetTester t) {
    t.view
      ..physicalSize = const Size(440, 956)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  // An iPhone 17 Pro Max: 62 points over the page, 34 under it. A tap on the page's button runs [ask].
  Widget app(
    void Function(BuildContext context) ask, {
    TextDirection way = TextDirection.ltr,
    bool calm = false,
    double text = 1,
    Brightness light = Brightness.light,
  }) => WidgetsApp(
    color: const Color(0xFF0088FF),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    builder: (context, child) => RawMotionScope(
      mode: calm ? RawMotionMode.reduced : RawMotionMode.full,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          // A keyboard covers the home indicator.
          padding: EdgeInsets.only(
            top: 62,
            bottom: math.max(34 - MediaQuery.viewInsetsOf(context).bottom, 0),
          ),
          viewPadding: const EdgeInsets.only(top: 62, bottom: 34),
          textScaler: TextScaler.linear(text),
          platformBrightness: light,
        ),
        child: Directionality(
          textDirection: way,
          child: GlassScope(child: child!),
        ),
      ),
    ),
    home: Builder(
      builder: (context) => Align(
        alignment: const Alignment(0, .9),
        child: GestureDetector(
          key: const Key('source'),
          behavior: HitTestBehavior.opaque,
          onTap: () => ask(context),
          child: const SizedBox.square(dimension: 44),
        ),
      ),
    ),
  );

  Future<void> open(
    WidgetTester t,
    void Function(BuildContext context) ask, {
    TextDirection way = TextDirection.ltr,
    bool calm = false,
    double text = 1,
  }) async {
    onPhone(t);
    await t.pumpWidget(app(ask, way: way, calm: calm, text: text));
    await t.tap(find.byKey(const Key('source')));
    await t.pumpAndSettle();
  }

  Finder answer(String label) => find
      .ancestor(of: find.text(label), matching: find.byType(GlassStepFill))
      .first;
  // What fills it: a step from the glass so many levels of 255 strong, as a grey, or a colour of its own.
  void Function(Canvas) fill(WidgetTester t, String label) =>
      (canvas) => t
          .widget<GlassStepFill>(answer(label))
          .painter
          .paint(canvas, const Size(120, 48));
  PaintPattern step(int levels) =>
      paints..path(color: Color.fromARGB(255, levels, levels, levels));
  Rect panel(WidgetTester t) => t.getRect(find.byType(Glass).last);

  group('alert', () {
    void delete(BuildContext context) => showGlassAlert(
      context,
      title: 'Delete this photograph?',
      message: 'It is removed from every album on all your devices.',
      actions: [act('Cancel', cancel: true), act('Delete', destructive: true)],
    );

    testWidgets(
      'is 320 wide in the middle of the room the screen leaves, two answers side by side',
      (t) async {
        await open(t, delete);
        final p = panel(t),
            cancel = t.getRect(answer('Cancel')),
            delete2 = t.getRect(answer('Delete'));
        expect(p.width, 320);
        expect(p.left, 60);
        // In the middle between the notch's 62 and the home indicator's 922 (Apple: 60,406 320x172).
        expect(p.center.dy, moreOrLessEquals(492, epsilon: .5));
        expect(
          cancel.size,
          within<Size>(distance: .01, from: const Size(140, 48)),
        );
        expect(
          delete2.size,
          within<Size>(distance: .01, from: const Size(140, 48)),
        );
        expect(cancel.left - p.left, moreOrLessEquals(16));
        expect(delete2.left - cancel.right, moreOrLessEquals(8));
        expect(p.bottom - cancel.bottom, moreOrLessEquals(16));
        // Its line 22 high, the words 25 from the top as Apple's are.
        expect(
          t.getRect(find.text('Delete this photograph?')).top - p.top,
          moreOrLessEquals(21.2, epsilon: .1),
        );
        expect(
          t.getRect(find.text('Delete this photograph?')).left - p.left,
          moreOrLessEquals(30),
        );
      },
    );

    testWidgets(
      'hands back the value of the answer chosen, and of the one that cancels where Escape puts it away',
      (t) async {
        for (final (close, value) in [
          (() => t.tap(find.text('Delete')), 'gone'),
          (() => t.tap(find.text('Cancel')), 'kept'),
          (() => t.sendKeyEvent(LogicalKeyboardKey.escape), 'kept'),
        ]) {
          Object? told;
          await open(
            t,
            (context) async => told = await showGlassAlert(
              context,
              title: 'Delete this photograph?',
              actions: [
                GlassAlertAction(
                  label: 'Cancel',
                  cancel: true,
                  value: 'kept',
                  onPressed: () {},
                ),
                GlassAlertAction(
                  label: 'Delete',
                  value: 'gone',
                  onPressed: () {},
                ),
              ],
            ),
          );
          await close();
          await t.pumpAndSettle();
          expect(told, value);
        }
      },
    );

    testWidgets(
      'Cancel stands at the start, to the right in a right-to-left language',
      (t) async {
        await open(t, delete, way: TextDirection.rtl);
        expect(
          t.getRect(answer('Cancel')).left,
          greaterThan(t.getRect(answer('Delete')).left),
        );
        expect(
          t.getRect(find.text('Delete this photograph?')).right,
          moreOrLessEquals(panel(t).right - 30),
        );
      },
    );

    testWidgets('stacks three answers or more, Cancel at the foot', (t) async {
      await open(
        t,
        (context) => showGlassAlert(
          context,
          title: 'Keep the changes?',
          message: 'You changed the light and the crop.',
          actions: [
            act('Save'),
            act("Don't Save", destructive: true),
            act('Cancel', cancel: true),
          ],
        ),
      );
      final p = panel(t),
          save = t.getRect(answer('Save')),
          dont = t.getRect(answer("Don't Save")),
          cancel = t.getRect(answer('Cancel'));
      expect(save.size, within<Size>(distance: .01, from: const Size(288, 48)));
      expect(dont.top - save.top, moreOrLessEquals(56));
      expect(cancel.top - dont.top, moreOrLessEquals(56));
      expect(p.bottom - cancel.bottom, moreOrLessEquals(16));
    });

    testWidgets('a title alone is in the middle, the alert still 320 wide', (
      t,
    ) async {
      await open(
        t,
        (context) =>
            showGlassAlert(context, title: 'Saved', actions: [act('OK')]),
      );
      final p = panel(t);
      expect(p.width, 320);
      expect(
        t.getRect(find.text('Saved')).center.dx,
        moreOrLessEquals(p.center.dx, epsilon: .5),
      );
      // Apple's is regular there, and semibold over a message.
      expect(
        t.widget<Text>(find.text('Saved')).style!.fontWeight,
        FontWeight.w400,
      );
      expect(
        t.getRect(answer('OK')).size,
        within<Size>(distance: .01, from: const Size(288, 48)),
      );
    });

    testWidgets('an answer puts it away and runs once', (t) async {
      await open(t, delete);
      await t.tap(find.text('Delete'));
      await t.pumpAndSettle();
      expect(ran, ['Delete']);
      expect(find.byType(GlassAlert), findsNothing);
    });

    testWidgets('a tap beside it does nothing; Escape cancels', (t) async {
      await open(t, delete);
      await t.tapAt(const Offset(220, 150));
      await t.pumpAndSettle();
      expect(find.byType(GlassAlert), findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(find.byType(GlassAlert), findsNothing);
      expect(ran, ['Cancel']);
    });

    for (final (many, answers) in [
      ('one answer', ['OK']),
      ('two', ['Clear', 'Keep']),
    ]) {
      testWidgets(
        '$many and no Cancel: Escape and Command-Period do nothing, as on a Mac; Android\'s back closes it',
        (t) async {
          Object? answer = 'none yet';
          await open(
            t,
            (context) async => answer = await showGlassAlert(
              context,
              title: 'The list is long',
              actions: [for (final label in answers) act(label)],
            ),
          );
          await t.sendKeyEvent(LogicalKeyboardKey.escape);
          await t.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
          await t.sendKeyEvent(LogicalKeyboardKey.period);
          await t.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
          await t.pumpAndSettle();
          expect(find.byType(GlassAlert), findsOneWidget);
          await t.binding.handlePopRoute();
          await t.pumpAndSettle();
          expect(find.byType(GlassAlert), findsNothing);
          expect(answer, isNull);
          expect(ran, isEmpty);
        },
      );
    }

    testWidgets(
      'focus starts on no answer, as on an iPhone; Tab reaches Cancel first',
      (t) async {
        await open(t, delete);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(ran, isEmpty);
        expect(find.byType(GlassAlert), findsOneWidget);
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pumpAndSettle();
        expect(ran, ['Cancel']);
      },
    );

    // The page between the notch and the home indicator is 860 high, its middle 492 from the top.
    void keyboard(WidgetTester t, double high) =>
        t.view.viewInsets = FakeViewPadding(bottom: high);
    // As iOS moves one, a frame at a time, and how high it is at each.
    Future<void> move(
      WidgetTester t,
      double from,
      double to,
      void Function(double high) each,
    ) async {
      for (var i = 1; i <= 30; i++) {
        final s = i / 60 * 24, high = to + (from - to) * (1 + s) * math.exp(-s);
        keyboard(t, high);
        await t.pump(const Duration(microseconds: 16667));
        each(high);
      }
      keyboard(t, to);
      await t.pumpAndSettle();
    }

    testWidgets(
      'over a page with the keyboard it is in the middle of the window all the time, as the keyboard goes and comes back',
      (t) async {
        onPhone(t);
        keyboard(t, 348);
        await t.pumpWidget(app(delete));
        await t.tap(find.byKey(const Key('source')));
        await t.pump();
        await move(
          t,
          348,
          0,
          (_) => expect(panel(t).center.dy, closeTo(492, .5)),
        );
        await t.tap(answer('Cancel'));
        var there = true;
        await move(t, 0, 348, (_) {
          there = there && find.byType(Glass).evaluate().isNotEmpty;
          if (there) expect(panel(t).center.dy, closeTo(492, .5));
        });
        expect(find.text('Cancel'), findsNothing);
      },
    );

    testWidgets(
      'a field of its own takes it up with the keyboard, and it goes from there',
      (t) async {
        final field = FocusNode(), words = TextEditingController();
        addTearDown(field.dispose);
        addTearDown(words.dispose);
        void ask(BuildContext context) => showGlassAlert(
          context,
          title: 'New name',
          content: GlassTextField(
            controller: words,
            focusNode: field,
            autofocus: true,
          ),
          actions: [act('Cancel', cancel: true), act('Save')],
        );
        double middle(double keys) => 62 + (956 - math.max(34, keys) - 62) / 2;

        onPhone(t);
        await t.pumpWidget(app(ask));
        await t.tap(find.byKey(const Key('source')));
        await t.pump();
        expect(panel(t).center.dy, closeTo(492, .5));
        await move(
          t,
          0,
          348,
          (high) => expect(panel(t).center.dy, closeTo(middle(high), .5)),
        );
        await t.tap(answer('Save'));
        var there = true;
        await move(t, 348, 0, (_) {
          there = there && find.byType(Glass).evaluate().isNotEmpty;
          if (there) expect(panel(t).center.dy, closeTo(middle(348), .5));
        });
        expect(find.text('Save'), findsNothing);

        // Where the page has the keyboard already, the field takes it over.
        keyboard(t, 348);
        await t.pumpAndSettle();
        await t.tap(find.byKey(const Key('source')));
        await t.pumpAndSettle();
        expect(panel(t).center.dy, closeTo(middle(348), .5));
      },
    );

    testWidgets('a field it holds has focus as it opens', (t) async {
      final field = FocusNode(), words = TextEditingController();
      addTearDown(field.dispose);
      addTearDown(words.dispose);
      await open(
        t,
        (context) => showGlassAlert(
          context,
          title: 'Name the album',
          message: 'Give the new album a name.',
          content: EditableText(
            controller: words,
            focusNode: field,
            autofocus: true,
            style: const TextStyle(fontSize: 17),
            cursorColor: const Color(0xFF0088FF),
            backgroundCursorColor: const Color(0xFF888888),
          ),
          actions: [act('Cancel', cancel: true), act('Create')],
        ),
      );
      expect(field.hasPrimaryFocus, isTrue);
    });

    testWidgets(
      'a screen reader hears an alert called by its title, and buttons',
      (t) async {
        final s = t.ensureSemantics();
        await open(t, delete);
        expect(find.bySemanticsLabel('Delete this photograph?'), findsWidgets);
        expect(
          t.getSemantics(find.text('Delete').first),
          matchesSemantics(
            label: 'Delete',
            isButton: true,
            hasTapAction: true,
            hasFocusAction: true,
            isFocusable: true,
            hasEnabledState: true,
            isEnabled: true,
          ),
        );
        s.dispose();
      },
    );

    testWidgets('an answer that is off says so and does nothing', (t) async {
      await open(
        t,
        (context) => showGlassAlert(
          context,
          title: 'Saved',
          actions: [act('Cancel', cancel: true), act('Open', on: false)],
        ),
      );
      await t.tap(find.text('Open'));
      await t.pumpAndSettle();
      expect(ran, isEmpty);
      expect(find.byType(GlassAlert), findsOneWidget);
    });

    testWidgets('held, an answer grows lighter within 70 ms', (t) async {
      await open(t, delete);
      expect(fill(t, 'Cancel'), step(31));
      final g = await t.startGesture(t.getCenter(answer('Cancel')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 70));
      expect(fill(t, 'Cancel'), step(10));
      await g.up();
      await t.pumpAndSettle();
    });

    // Apple's, with a preferred answer and without one, light and dark.
    testWidgets(
      'the answer it suggests is filled with the accent, its words white, in light and dark mode',
      (t) async {
        for (final (light, accent) in [
          (Brightness.light, const Color(0xFF0088FF)),
          (Brightness.dark, const Color(0xFF0091FF)),
        ]) {
          onPhone(t);
          await t.pumpWidget(
            app(
              (context) => showGlassAlert(
                context,
                title: 'Rename',
                actions: [
                  act('Cancel', cancel: true),
                  act('Save', preferred: true),
                ],
              ),
              light: light,
            ),
          );
          await t.tap(find.byKey(const Key('source')));
          await t.pumpAndSettle();
          expect(
            fill(t, 'Save'),
            paints..path(color: accent),
            reason: '$light',
          );
          expect(
            t.widget<Text>(find.text('Save')).style!.color,
            const Color(0xFFFFFFFF),
            reason: '$light',
          );
          expect(
            fill(t, 'Cancel'),
            step(light == Brightness.light ? 31 : 28),
            reason: '$light',
          );
          await t.pumpWidget(const SizedBox());
        }
      },
    );

    testWidgets(
      'Return chooses the answer it suggests, from a field it holds or with the keyboard on no answer',
      (t) async {
        final field = FocusNode(), words = TextEditingController();
        addTearDown(field.dispose);
        addTearDown(words.dispose);
        for (final withField in [true, false]) {
          ran.clear();
          await open(
            t,
            (context) => showGlassAlert(
              context,
              title: 'Name the album',
              content: withField
                  ? EditableText(
                      controller: words,
                      focusNode: field,
                      autofocus: true,
                      style: const TextStyle(fontSize: 17),
                      cursorColor: const Color(0xFF0088FF),
                      backgroundCursorColor: const Color(0xFF888888),
                    )
                  : null,
              actions: [
                act('Cancel', cancel: true),
                act('Save', preferred: true),
              ],
            ),
          );
          expect(field.hasPrimaryFocus, withField);
          await t.sendKeyEvent(LogicalKeyboardKey.enter);
          await t.pumpAndSettle();
          expect(ran, [
            'Save',
          ], reason: withField ? 'from the field' : 'on no answer');
          expect(find.byType(GlassAlert), findsNothing);
          await t.pumpWidget(const SizedBox());
        }
      },
    );

    testWidgets(
      'comes as Apple\'s does: the page dims, the panel comes larger and settles',
      (t) async {
        onPhone(t);
        await t.pumpWidget(app(delete));
        await t.tap(find.byKey(const Key('source')));
        await t.pump();
        double dim() =>
            t
                .widget<ColoredBox>(
                  find.byWidgetPredicate(
                    (w) =>
                        w is ColoredBox &&
                        w.color.r == 0 &&
                        w.color.a > 0 &&
                        w.color.a <= .2,
                  ),
                )
                .color
                .a /
            .2;
        // Apple's, from the frame the dim starts: the share of the dim still to come, and the panel's width.
        var at = 0;
        for (final (int ms, double? toCome, double? width) in [
          (34, .69, 362.0),
          (67, .43, 346.0),
          (84, null, 340.0),
          (117, null, 330.0),
          (150, .11, 325.0),
          (217, null, 320.0),
        ]) {
          await t.pump(Duration(milliseconds: ms - at));
          at = ms;
          if (toCome != null) {
            expect(
              1 - dim(),
              moreOrLessEquals(toCome, epsilon: .1),
              reason: '$ms ms',
            );
          }
          if (width != null) {
            expect(
              panel(t).width,
              moreOrLessEquals(width, epsilon: 3),
              reason: '$ms ms',
            );
          }
        }
        await t.pumpAndSettle();
        expect(panel(t).width, 320);
      },
    );

    testWidgets('goes as Apple\'s does: it fades where it is', (t) async {
      await open(t, delete);
      final rest = panel(t);
      await t.tap(find.text('Cancel'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 50));
      expect(panel(t).width, moreOrLessEquals(rest.width, epsilon: 4));
      double shown() => t
          .widget<Opacity>(
            find
                .ancestor(
                  of: find.byType(GlassAlert),
                  matching: find.byType(Opacity),
                )
                .first,
          )
          .opacity;
      // Two thirds there at 50 ms, a quarter at 117.
      expect(shown(), moreOrLessEquals(.67, epsilon: .12));
      await t.pump(const Duration(milliseconds: 67));
      expect(shown(), moreOrLessEquals(.23, epsilon: .12));
      await t.pumpAndSettle();
    });

    testWidgets('with less motion it only fades', (t) async {
      onPhone(t);
      await t.pumpWidget(app(delete, calm: true));
      await t.tap(find.byKey(const Key('source')));
      await t.pump();
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 25));
        if (find.byType(Glass).evaluate().isNotEmpty) {
          expect(panel(t).width, 320);
        }
      }
      await t.pumpAndSettle();
    });

    testWidgets(
      'with text at an accessibility size it widens to 402, 19 from the sides',
      (t) async {
        await open(t, delete, text: 33 / 17);
        expect(panel(t).width, 402);
        expect(panel(t).left, 19);
      },
    );

    testWidgets(
      'at accessibility size 5 it leaves room above the title, and gives it up before it scrolls',
      (t) async {
        await open(
          t,
          (context) =>
              showGlassAlert(context, title: 'Saved', actions: [act('OK')]),
          text: 53 / 17,
        );
        // Apple's at the largest text: the title's words 190 under the glass's top.
        expect(
          t.getRect(find.text('Saved')).top - panel(t).top,
          moreOrLessEquals(21.2 + 5.3 * (53 - 23.2), epsilon: .1),
        );
        // 80 high, as the text has grown (125 with Apple's font).
        expect(t.getRect(answer('OK')).height, greaterThan(100));
      },
    );

    // The test's font is square: at size 5 seven letters of the message to a line of 342, so each 'Yes yes' is a line of 55.3.
    Future<({double room, double apart})> spaces(
      WidgetTester t,
      int lines,
    ) async {
      final message = List.filled(lines, 'Yes yes').join(' ');
      await open(
        t,
        (context) => showGlassAlert(
          context,
          title: 'Keep',
          message: message,
          actions: [act('A'), act('B', cancel: true)],
        ),
        text: 53 / 17,
      );
      final title = t.getRect(find.text('Keep'));
      return (
        room: title.top - panel(t).top - 21.2,
        apart: t.getRect(find.text(message)).top - title.bottom - 5.75,
      );
    }

    const room = 5.3 * (53 - 23.2), apart = .64 * room;

    testWidgets(
      'at accessibility size 5, where all fits, it keeps the room above the title and the space under it',
      (t) async {
        final s = await spaces(t, 2);
        expect(s.room, moreOrLessEquals(room, epsilon: .1));
        expect(s.apart, moreOrLessEquals(apart, epsilon: .1));
      },
    );

    testWidgets(
      'once it fills the screen it gives up the space between the title and the message first',
      (t) async {
        final s = await spaces(t, 7);
        expect(panel(t).height, moreOrLessEquals(956 - 62 - 34, epsilon: .5));
        expect(s.room, moreOrLessEquals(room, epsilon: .1));
        expect(s.apart, inExclusiveRange(1, apart - 1));
      },
    );

    testWidgets('then the room above the title, before the words scroll', (
      t,
    ) async {
      final s = await spaces(t, 10);
      expect(panel(t).height, moreOrLessEquals(956 - 62 - 34, epsilon: .5));
      expect(s.apart, moreOrLessEquals(0, epsilon: .1));
      expect(s.room, inExclusiveRange(1, room - 1));
    });

    testWidgets('with neither space left, the words scroll', (t) async {
      final s = await spaces(t, 20);
      expect(s.room, moreOrLessEquals(0, epsilon: .1));
      expect(s.apart, moreOrLessEquals(0, epsilon: .1));
    });

    testWidgets('at accessibility size 5 five answers scroll with the words', (
      t,
    ) async {
      await open(
        t,
        (context) => showGlassAlert(
          context,
          title: 'Move',
          message: 'Yes yes Yes yes Yes yes',
          actions: [
            act('Holidays'),
            act('Family'),
            act('Work'),
            act('New'),
            act('Cancel', cancel: true),
          ],
        ),
        text: 53 / 17,
      );
      final glass = panel(t), title = t.getRect(find.text('Move'));
      expect(title.top - glass.top, moreOrLessEquals(21.2, epsilon: .1));
      expect(t.getRect(answer('Cancel')).bottom, greaterThan(glass.bottom));
      await t.drag(find.text('Move'), const Offset(0, -600));
      await t.pumpAndSettle();
      expect(t.getRect(find.text('Move')).top, lessThan(title.top - 100));
      expect(
        t.getRect(answer('Cancel')).bottom,
        lessThanOrEqualTo(glass.bottom),
      );
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(ran, ['Cancel']);
    });

    testWidgets('two answers stay put under the words while those scroll', (
      t,
    ) async {
      final message = List.filled(16, 'Yes yes').join(' ');
      await open(
        t,
        (context) => showGlassAlert(
          context,
          title: 'Keep',
          message: message,
          actions: [act('A'), act('B', cancel: true)],
        ),
        text: 53 / 17,
      );
      final a = t.getRect(answer('A'));
      expect(a.bottom, lessThanOrEqualTo(panel(t).bottom));
      await t.drag(find.text('Keep'), const Offset(0, -300));
      await t.pumpAndSettle();
      expect(t.getRect(answer('A')), a);
    });

    testWidgets('words too long for a line break; the text never shrinks', (
      t,
    ) async {
      await open(
        t,
        (context) => showGlassAlert(
          context,
          title: 'Photographstakenneartheseaside',
          actions: [act('OK')],
        ),
        text: 53 / 17,
      );
      final words = t.renderObject<RenderParagraph>(
        find.text('Photographstakenneartheseaside'),
      );
      expect(words.textScaler, const TextScaler.linear(53 / 17));
      expect(
        t.getRect(find.text('Photographstakenneartheseaside')).width,
        lessThanOrEqualTo(402 - 60),
      );
      expect(find.byType(FittedBox), findsNothing);
    });

    testWidgets('long words and large text stay inside, and it scrolls', (
      t,
    ) async {
      await open(
        t,
        (context) => showGlassAlert(
          context,
          title: 'Move 3 photographs',
          message: 'Choose where they go.',
          actions: [
            act('Holidays'),
            act('Family'),
            act('Work'),
            act('New Album'),
            act('Cancel', cancel: true),
          ],
        ),
        text: 3,
      );
      expect(t.takeException(), isNull);
      expect(panel(t).height, lessThanOrEqualTo(956 - 62 - 34));
    });
  });

  group('confirmation dialog', () {
    Widget dialog({
      required bool open,
      ValueChanged<bool>? onOpenChanged,
      String? title = 'Coast, 12 photos',
      String? message = 'Choose what to do with the album.',
    }) => GlassConfirmationDialog(
      open: open,
      onOpenChanged: onOpenChanged,
      title: title,
      message: message,
      // Short words: the test's font is square, 17 wide a letter.
      actions: [
        act('Save'),
        act('Copy'),
        act('Hide'),
        act('Delete', destructive: true),
        act('Cancel', cancel: true),
      ],
      child: const SizedBox.square(key: Key('more'), dimension: 44),
    );

    Future<void> show(
      WidgetTester t, {
      String? title = 'Coast, 12 photos',
      String? message = 'Choose what to do with the album.',
      double text = 1,
    }) async {
      onPhone(t);
      var shown = true;
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(text)),
              child: GlassScope(
                child: Overlay.wrap(
                  child: Align(
                    alignment: const Alignment(0, .9),
                    child: StatefulBuilder(
                      builder: (context, set) => dialog(
                        open: shown,
                        onOpenChanged: (v) => set(() => shown = v),
                        title: title,
                        message: message,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    testWidgets('its title is regular and in the middle when it is alone', (
      t,
    ) async {
      Text title() => t.widget(find.text('Coast, 12 photos'));
      await show(t);
      expect(title().style!.fontWeight, FontWeight.w600);
      expect(title().textAlign, TextAlign.start);
      await show(t, message: null);
      expect(title().style!.fontWeight, FontWeight.w400);
      expect(title().textAlign, TextAlign.center);
    });

    testWidgets(
      'is 240 wide, its answers 208 by 48 and 8 apart, no Cancel among them',
      (t) async {
        await show(t);
        final save = t.getRect(answer('Save')), dup = t.getRect(answer('Copy'));
        expect(
          save.size,
          within<Size>(distance: .01, from: const Size(208, 48)),
        );
        expect(dup.top - save.bottom, moreOrLessEquals(8));
        expect(find.text('Cancel'), findsNothing);
        final glass = t.getRect(find.byType(Glass).last);
        expect(glass.width, moreOrLessEquals(240));
        expect(save.left - glass.left, moreOrLessEquals(16));
        expect(
          glass.bottom - t.getRect(answer('Delete')).bottom,
          moreOrLessEquals(16),
        );
        expect(
          glass.bottom,
          lessThan(t.getRect(find.byKey(const Key('more'))).top),
        );
      },
    );

    testWidgets(
      'at accessibility size 5 it widens to 402 so that no word breaks, and what does not fit scrolls',
      (t) async {
        await show(t, text: 53 / 17);
        final glass = t.getRect(find.byType(Glass).last);
        expect(glass.width, moreOrLessEquals(402));
        expect(glass.left, moreOrLessEquals(19));
        for (final words in [
          'Coast, 12 photos',
          'Choose what to do with the album.',
          'Save',
          'Delete',
        ]) {
          final p = t.renderObject<RenderParagraph>(find.text(words));
          expect(
            p.size.width,
            greaterThanOrEqualTo(p.getMinIntrinsicWidth(double.infinity) - .01),
            reason: words,
          );
        }
        // Answers .43 of their words' size above and below: 108 high at size 5.
        expect(
          t.getRect(answer('Save')).height,
          moreOrLessEquals(1.115 * 53 + 3.2 + 2 * .43 * 53, epsilon: .5),
        );
        expect(t.getRect(answer('Delete')).bottom, greaterThan(glass.bottom));
        await t.drag(find.text('Save'), const Offset(0, -700));
        await t.pumpAndSettle();
        expect(
          t.getRect(answer('Delete')).bottom,
          lessThanOrEqualTo(glass.bottom),
        );
        await t.tap(find.text('Delete'));
        await t.pumpAndSettle();
        expect(ran, ['Delete']);
      },
    );

    testWidgets(
      'at accessibility size 2 its title starts .93 of a line under the top',
      (t) async {
        await show(t, text: 33 / 17);
        expect(
          t.getRect(find.text('Coast, 12 photos')).top -
              t.getRect(find.byType(Glass).last).top,
          moreOrLessEquals(.933 * (1.115 * 33 + 3.2), epsilon: .1),
        );
      },
    );

    testWidgets(
      'with neither title nor message the first answer is 16 from the top',
      (t) async {
        await show(t, title: null, message: null);
        expect(
          t.getRect(answer('Save')).top -
              t.getRect(find.byType(Glass).last).top,
          moreOrLessEquals(16),
        );
      },
    );

    testWidgets('an answer closes it and runs; a tap beside it cancels', (
      t,
    ) async {
      await show(t);
      await t.tap(find.text('Hide'));
      await t.pumpAndSettle();
      expect(ran, ['Hide']);
      expect(find.text('Hide'), findsNothing);
      await show(t);
      await t.tapAt(const Offset(220, 100));
      await t.pumpAndSettle();
      expect(ran, ['Hide', 'Cancel']);
      expect(find.text('Hide'), findsNothing);
    });
  });
}
