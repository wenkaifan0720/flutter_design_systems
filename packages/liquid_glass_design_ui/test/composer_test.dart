import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/composer.dart'
    show composerInBrowser;
import 'package:liquid_glass_design_ui/src/fields.dart' show ComposerField;
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// Where a message is written, at the foot of a conversation, as Messages' is.
void main() {
  SceneBinding.instance;
  const phone = Size(402, 874), mac = Size(1024, 768);
  late List<String> sent;
  late int added;

  // Fields need an overlay for their selection; a new one each time, as initialEntries count only once.
  Widget overlaid(Widget child) => Overlay(
    key: UniqueKey(),
    initialEntries: [OverlayEntry(builder: (context) => child)],
  );

  Future<void> show(
    WidgetTester t, {
    bool desk = false,
    double keyboard = 0,
    double top = 0,
    Size? screen,
    int? maxLines,
    List<Widget> attachments = const [],
    TextDirection way = TextDirection.ltr,
    double text = 1,
    String hint = 'Message',
  }) async {
    final size = screen ?? (desk ? mac : phone);
    await ready(t, size: size);
    sent = [];
    added = 0;
    Widget sized(Widget child) => desk
        ? GlassSizes.desktop(child: child)
        : GlassSizes.touch(child: child);
    await t.pumpWidget(
      stage(
        overlaid(
          sized(
            Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  viewInsets: EdgeInsets.only(bottom: keyboard),
                  padding: EdgeInsets.only(top: top),
                ),
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: GlassComposer(
                    hintText: hint,
                    maxLines: maxLines,
                    attachments: attachments,
                    onAdd: () => added++,
                    onSend: sent.add,
                  ),
                ),
              ),
            ),
          ),
        ),
        way: way,
        size: size,
        text: text,
      ),
    );
    await t.pumpAndSettle();
  }

  Finder field() => find.byType(GlassTextField);
  Finder words() => find.byType(EditableText);
  Finder send() => find.bySemanticsLabel('Send');
  Finder add() => find.bySemanticsLabel('Add');

  // A composer as an app has it: + attaches a photo, its key takes it away, and what is sent goes with the photos.
  Future<FocusNode> host(
    WidgetTester t, {
    bool desk = false,
    Brightness brightness = Brightness.light,
    TextDirection way = TextDirection.ltr,
  }) async {
    final size = desk ? mac : phone;
    await ready(t, size: size);
    sent = [];
    final node = FocusNode();
    addTearDown(node.dispose);
    var photos = 0;
    final composer = StatefulBuilder(
      builder: (context, set) => Align(
        alignment: Alignment.bottomCenter,
        child: GlassComposer(
          focusNode: node,
          hintText: 'Message',
          attachments: [
            for (var i = 0; i < photos; i++)
              GlassComposerAttachment(
                semanticLabel: 'Photo',
                onRemove: () => set(() => photos--),
                child: const SizedBox(width: 120, height: 90),
              ),
          ],
          onAdd: () => set(() => photos++),
          onSend: (words) {
            sent.add(words);
            set(() => photos = 0);
          },
        ),
      ),
    );
    // As in an app, whose WidgetsApp tells a field of a press outside it.
    await t.pumpWidget(
      stage(
        TapRegionSurface(
          // A page under it that a press lands on, as an app's.
          child: ColoredBox(
            color: const Color(0x00000000),
            child: overlaid(
              desk
                  ? GlassSizes.desktop(child: composer)
                  : GlassSizes.touch(child: composer),
            ),
          ),
        ),
        size: size,
        brightness: brightness,
        way: way,
      ),
    );
    await t.pumpAndSettle();
    return node;
  }

  testWidgets(
    "with a Mac's sizes the ring goes round the whole glass, a photo in it too, and follows it as the photo comes and goes, light and dark, right to left",
    (t) async {
      for (final brightness in Brightness.values) {
        for (final way in TextDirection.values) {
          final seeing = t.ensureSemantics();
          final note = '${brightness.name}, ${way.name}';
          await host(t, desk: true, brightness: brightness, way: way);
          final ring = find.byWidgetPredicate((w) => w is Ring && w.shown);
          final glass = find
              .ancestor(of: words(), matching: find.byType(Glass))
              .first;
          void round(String when) {
            expect(ring, findsOneWidget, reason: '$note, $when');
            expect(t.getRect(ring), t.getRect(glass), reason: '$note, $when');
          }

          await t.tap(words(), kind: PointerDeviceKind.mouse);
          await t.pumpAndSettle();
          round('without a photo');
          final one = t.getRect(glass).height;
          await t.tap(add(), kind: PointerDeviceKind.mouse);
          for (var i = 0; i < 12; i++) {
            await t.pump(const Duration(milliseconds: 16));
            round('as the photo comes, frame $i');
          }
          await t.pumpAndSettle();
          round('with a photo');
          expect(t.getRect(glass).height, greaterThan(one + 90), reason: note);
          await t.tap(
            find.bySemanticsLabel('Remove'),
            kind: PointerDeviceKind.mouse,
          );
          for (var i = 0; i < 12; i++) {
            await t.pump(const Duration(milliseconds: 16));
            round('as the photo goes, frame $i');
          }
          await t.pumpAndSettle();
          round('after the photo');
          expect(t.getRect(glass).height, closeTo(one, .01), reason: note);
          seeing.dispose();
        }
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    "with a mouse a click on +, on a photo's key or on Send leaves the cursor in the words, so Return sends; elsewhere it does as in any field",
    (t) async {
      final seeing = t.ensureSemantics();
      final node = await host(t, desk: true);
      await t.tap(words(), kind: PointerDeviceKind.mouse);
      await t.enterText(words(), 'Hello');
      await t.pump();
      expect(node.hasFocus, isTrue);
      await t.tap(add(), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel('Photo'), findsOneWidget);
      expect(node.hasFocus, isTrue);
      await t.tap(
        find.bySemanticsLabel('Remove'),
        kind: PointerDeviceKind.mouse,
      );
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel('Photo'), findsNothing);
      expect(node.hasFocus, isTrue);
      await t.tap(add(), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(sent, ['Hello']);
      expect(node.hasFocus, isTrue);
      await t.enterText(words(), 'Again');
      await t.pump();
      await t.tap(send(), kind: PointerDeviceKind.mouse);
      await t.pumpAndSettle();
      expect(sent, ['Hello', 'Again']);
      expect(node.hasFocus, isTrue);
      // With a Mac's sizes it keeps the keyboard.
      await t.tapAt(const Offset(500, 100), kind: PointerDeviceKind.mouse);
      await t.pump();
      expect(node.hasFocus, isTrue);
      seeing.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets(
    'with a finger a photo puts the cursor in the words, and the keyboard stays up while + and its key are used',
    (t) async {
      final seeing = t.ensureSemantics();
      final node = await host(t);
      final changes = <bool>[];
      node.addListener(() => changes.add(node.hasFocus));
      await t.tap(add());
      await t.pumpAndSettle();
      expect(node.hasFocus, isTrue);
      changes.clear();
      await t.tap(add());
      await t.pumpAndSettle();
      await t.tap(find.bySemanticsLabel('Remove').first);
      await t.pumpAndSettle();
      expect(find.bySemanticsLabel('Photo'), findsOneWidget);
      expect(changes, isNot(contains(false)));
      expect(node.hasFocus, isTrue);
      seeing.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'a press on the glass beside a photo goes into the words, with a mouse and with a finger; one on the photo does not',
    (t) async {
      for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
        final seeing = t.ensureSemantics();
        final node = await host(t);
        await t.tap(add(), kind: kind);
        await t.pumpAndSettle();
        node.unfocus();
        await t.pump();
        final photo = t.getRect(find.bySemanticsLabel('Photo'));
        await t.tapAt(Offset(photo.right + 60, photo.center.dy), kind: kind);
        await t.pump();
        expect(node.hasFocus, isTrue, reason: '$kind beside the photo');
        node.unfocus();
        await t.pump();
        await t.tapAt(photo.center, kind: kind);
        await t.pump();
        expect(node.hasFocus, isFalse, reason: '$kind on the photo');
        seeing.dispose();
      }
    },
  );

  testWidgets(
    "a capsule 40.7 high with a line, 20 more with each, its corners as round as a line's",
    (t) async {
      await show(t);
      expect(t.getSize(field()).height, closeTo(40.67, .05));
      await t.enterText(words(), 'one\ntwo\nthree\nfour');
      await t.pump();
      expect(t.getSize(field()).height, closeTo(100.67, .5));
      await t.enterText(words(), List.filled(9, 'line').join('\n'));
      await t.pump();
      expect(t.getSize(field()).height, closeTo(200.67, .5));
    },
  );

  testWidgets(
    "it grows until its top comes 8 under the bar at the top, standing 16 over the keyboard, as Messages' does; maxLines stops it sooner",
    (t) async {
      // An iPhone 17 Pro Max with its keyboard up: 956 high, 62 over the bar of 44, a keyboard of 347.
      const screen = Size(440, 956);
      await show(t, screen: screen, top: 62, keyboard: 347);
      await t.enterText(words(), List.filled(60, 'line').join('\n'));
      await t.pump();
      expect(
        t.getSize(field()).height,
        closeTo(956 - 62 - 44 - 8 - (347 + 16), .5),
      );
      // Its words scroll within it: nothing overflows.
      expect(t.takeException(), isNull);
      await show(t, screen: screen, top: 62, keyboard: 347, maxLines: 6);
      await t.enterText(words(), List.filled(9, 'line').join('\n'));
      await t.pump();
      expect(t.getSize(field()).height, closeTo(140.67, .5));
    },
  );

  testWidgets(
    "the send key shows once there are words, 38 by 28, 6.3 inside the field's end and foot; it sends them and empties the field",
    (t) async {
      final seeing = t.ensureSemantics();
      await show(t);
      expect(send(), findsNothing);
      await t.enterText(words(), '   ');
      await t.pump();
      expect(send(), findsNothing, reason: 'spaces alone are no message');
      // The key lies within the field's line: one line stays 40.7 high.
      await t.enterText(words(), 'Hi');
      await t.pumpAndSettle();
      expect(send(), findsOneWidget);
      expect(t.getSize(field()).height, closeTo(40.67, .05));
      await t.enterText(words(), 'See you at the lighthouse');
      await t.pumpAndSettle();
      final box = t.getRect(field()), key = t.getRect(send());
      expect(key.size, const Size(38, 28));
      expect(box.right - key.right, closeTo(6.33, .05));
      expect(box.bottom - key.bottom, closeTo(6.33, .05));
      await t.enterText(words(), 'one\ntwo\nthree');
      await t.pumpAndSettle();
      expect(
        t.getRect(field()).bottom - t.getRect(send()).bottom,
        closeTo(6.33, .05),
        reason: 'level with the last line',
      );
      await t.tap(send());
      await t.pumpAndSettle();
      expect(sent, ['one\ntwo\nthree']);
      expect(t.widget<EditableText>(words()).controller.text, isEmpty);
      expect(send(), findsNothing);
      seeing.dispose();
    },
  );

  testWidgets(
    'Return on a keyboard sends; Shift-Return and Option-Return do not',
    (t) async {
      await show(t, desk: true);
      await t.tap(words());
      await t.pump();
      await t.enterText(words(), 'Leaving now');
      await t.pump();
      for (final held in [
        LogicalKeyboardKey.shiftLeft,
        LogicalKeyboardKey.altLeft,
      ]) {
        await t.sendKeyDownEvent(held);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.sendKeyUpEvent(held);
        await t.pump();
        expect(sent, isEmpty);
      }
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      expect(sent, ['Leaving now']);
      expect(t.widget<EditableText>(words()).controller.text, isEmpty);
      // Nothing to send: Return does nothing.
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump();
      expect(sent, hasLength(1));
    },
  );

  testWidgets(
    "in a phone's browser the Return on the screen, which comes as a key's, doesn't send",
    (t) async {
      addTearDown(() => composerInBrowser = false);
      composerInBrowser = true;
      for (final (platform, sends) in const [
        (TargetPlatform.iOS, false),
        (TargetPlatform.android, false),
        (TargetPlatform.macOS, true),
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        await show(t);
        await t.tap(words());
        await t.pump();
        await t.enterText(words(), 'Leaving now');
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
        await t.pump();
        debugDefaultTargetPlatformOverride = null;
        expect(sent, sends ? ['Leaving now'] : isEmpty, reason: '$platform');
      }
    },
  );

  testWidgets(
    'on a phone 28 from the sides of the screen, 16 over the keyboard; the add key a glass circle 11 before the field',
    (t) async {
      final seeing = t.ensureSemantics();
      await show(t);
      expect(t.getRect(add()).left, closeTo(28, .05));
      expect(t.getRect(field()).right, closeTo(phone.width - 28, .05));
      expect(t.getSize(add()).height, closeTo(40.67, .05));
      expect(
        t.getRect(field()).left - t.getRect(add()).right,
        closeTo(11, .05),
      );
      await show(t, keyboard: 336);
      expect(t.getRect(add()).left, closeTo(16, .05));
      expect(t.getRect(field()).right, closeTo(phone.width - 16, .05));
      // On a screen 414 wide or more, as far as a page's cards: 20.
      await show(t, keyboard: 347, screen: const Size(440, 956));
      expect(t.getRect(add()).left, closeTo(20, .05));
      expect(t.getRect(field()).right, closeTo(440 - 20, .05));
      // An iPad's the same: inside its corners, never at its edge.
      await show(t, screen: const Size(834, 1210));
      expect(t.getRect(add()).left, closeTo(28, .05));
      expect(t.getRect(field()).right, closeTo(834 - 28, .05));
      await t.tap(add());
      expect(added, 1);
      seeing.dispose();
    },
  );

  testWidgets(
    "a photo lies over the words in the same glass, 6 inside it, its corners rounded by 12, with a key that takes it away; the send key shows without words",
    (t) async {
      final seeing = t.ensureSemantics();
      var removed = 0;
      await show(
        t,
        attachments: [
          GlassComposerAttachment(
            semanticLabel: 'Photo',
            onRemove: () => removed++,
            child: const SizedBox(width: 206.67, height: 155),
          ),
        ],
      );
      final box = t.getRect(field()),
          photo = t.getRect(find.byType(GlassComposerAttachment)),
          line = t.getRect(words());
      expect(photo.width, closeTo(206.67, .01));
      expect(photo.height, closeTo(155, .01));
      expect(photo.left - box.left, closeTo(6, .05));
      expect(photo.top - box.top, closeTo(6, .05));
      // 6 under it a hairline of 1, then the words' line as without: 40.7 high with one line.
      expect(box.height, closeTo(6 + 155 + 6 + 1 + 40.67, .1));
      expect(line.top, greaterThan(photo.bottom + 7));
      final clip = t.widget<ClipRSuperellipse>(
        find.descendant(
          of: find.byType(GlassComposerAttachment),
          matching: find.byType(ClipRSuperellipse),
        ),
      );
      expect(clip.borderRadius, BorderRadius.circular(12));
      // The key 20 across, 4 inside its top end.
      final key = t.getRect(find.bySemanticsLabel('Remove'));
      expect(key.size.width, greaterThanOrEqualTo(20));
      expect(find.bySemanticsLabel('Photo'), findsOneWidget);
      expect(send(), findsOneWidget, reason: 'a photo alone may be sent');
      await t.tap(send());
      expect(sent, ['']);
      await t.tap(find.bySemanticsLabel('Remove'));
      expect(removed, 1);
      seeing.dispose();
    },
  );

  testWidgets(
    "at twice the size of text its keys keep their size, as Messages' do, in the middle of the last line",
    (t) async {
      final seeing = t.ensureSemantics();
      await show(t, text: 2);
      await t.enterText(words(), 'one\ntwo');
      await t.pumpAndSettle();
      final box = t.getRect(field()),
          plus = t.getRect(add()),
          key = t.getRect(send());
      expect(plus.size.width, closeTo(40.67, .05));
      expect(key.size, const Size(38, 28));
      // The last line 40 high over the words' 10.3 from the foot: its middle 30.3 up.
      expect(box.bottom - key.center.dy, closeTo(30.33, .05));
      expect(plus.center.dy, closeTo(key.center.dy, .05));
      seeing.dispose();
    },
  );

  testWidgets(
    'a long hint is one line, cut short, so that a short message is as high and the send key in its middle',
    (t) async {
      for (final desk in [false, true]) {
        const hint =
            'Write a comment for everyone on this walk along the river';
        await show(
          t,
          desk: desk,
          text: 2,
          hint: hint,
          screen: desk ? const Size(360, 700) : null,
        );
        final line = t.renderObject<RenderParagraph>(find.text(hint));
        expect(line.didExceedMaxLines, isTrue);
        final empty = t.getRect(field());
        await t.enterText(words(), 'Hi');
        await t.pumpAndSettle();
        expect(t.getSize(field()).height, closeTo(empty.height, .1));
        expect(
          t.getCenter(send()).dy,
          closeTo(t.getCenter(words()).dy, 1),
          reason: 'on a Mac: $desk',
        );
      }
    },
  );

  testWidgets(
    "right to left the send key lies at the field's left end, the add key at the right",
    (t) async {
      final seeing = t.ensureSemantics();
      await show(t, way: TextDirection.rtl);
      await t.enterText(words(), 'مرحبا');
      await t.pumpAndSettle();
      final box = t.getRect(field());
      expect(t.getRect(send()).left - box.left, closeTo(6.33, .05));
      expect(t.getRect(add()).left, greaterThan(box.right));
      seeing.dispose();
    },
  );

  testWidgets(
    "with a Mac's sizes the field is 28 high and the send key 26 by 20",
    (t) async {
      final seeing = t.ensureSemantics();
      await show(t, desk: true);
      expect(t.getSize(field()).height, closeTo(28, .05));
      await t.enterText(words(), 'Hi');
      await t.pumpAndSettle();
      expect(t.getSize(send()), const Size(26, 20));
      seeing.dispose();
    },
  );
  testWidgets(
    "with a Mac's sizes 12 from the sides, and the ring round the field within the composer at one line and two, light and dark",
    (t) async {
      for (final brightness in Brightness.values) {
        await ready(t, size: mac);
        final node = FocusNode();
        addTearDown(node.dispose);
        await t.pumpWidget(
          RawPlatformScope(
            platform: TargetPlatform.macOS,
            child: stage(
              overlaid(
                GlassSizes.desktop(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: GlassComposer(
                      hintText: 'Message',
                      focusNode: node,
                      onAdd: () {},
                      onSend: (_) {},
                    ),
                  ),
                ),
              ),
              color: brightness == Brightness.light
                  ? const Color(0xFFFFFFFF)
                  : const Color(0xFF1C1E20),
              brightness: brightness,
              size: mac,
            ),
          ),
        );
        await t.pumpAndSettle();
        var whole = t.getRect(find.byType(GlassComposer));
        expect(t.getRect(add()).left - whole.left, closeTo(12, .05));
        expect(whole.right - t.getRect(field()).right, closeTo(12, .05));
        for (final written in ['', 'one\ntwo']) {
          if (written.isNotEmpty) await t.enterText(words(), written);
          node.unfocus();
          await t.pumpAndSettle();
          final rest = await see(t);
          node.requestFocus();
          await t.pumpAndSettle();
          whole = t.getRect(find.byType(GlassComposer));
          final ring = (await see(t)).changed(rest),
              box = t.getRect(field()),
              at =
                  '${brightness.name}, ${written.isEmpty ? 'one line' : 'two lines'}';
          // It is there, round the field, and nothing of it beyond the composer.
          expect(ring.left, lessThan(box.left - 2), reason: at);
          expect(ring.right, greaterThan(box.right + 2), reason: at);
          expect(ring.bottom, greaterThan(box.bottom + 2), reason: at);
          expect(
            whole.contains(ring.topLeft),
            isTrue,
            reason: '$at: $ring in $whole',
          );
          expect(
            ring.right <= whole.right && ring.bottom <= whole.bottom,
            isTrue,
            reason: '$at: $ring in $whole',
          );
        }
      }
    },
  );

  // Its keys, its field and a photo in it, on a page that has its margin already.
  for (final desk in [false, true]) {
    testWidgets(
      'with a margin of nothing it ends where its room does, ${desk ? 'on a Mac' : 'on a phone'}',
      (t) async {
        const room = Rect.fromLTWH(40, 200, 320, 300);
        Future<void> lay({
          EdgeInsetsGeometry? margin,
          double keyboard = 0,
          TextDirection way = TextDirection.ltr,
        }) async {
          final composer = GlassComposer(
            margin: margin,
            hintText: 'Message',
            onSend: (_) {},
            attachments: const [
              GlassComposerAttachment(
                semanticLabel: 'A photo',
                child: SizedBox(width: 60, height: 40),
              ),
            ],
          );
          await t.pumpWidget(
            stage(
              overlaid(
                Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(
                      context,
                    ).copyWith(viewInsets: EdgeInsets.only(bottom: keyboard)),
                    child: Stack(
                      children: [
                        Positioned.fromRect(
                          rect: room,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: desk
                                ? GlassSizes.desktop(child: composer)
                                : GlassSizes.touch(child: composer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              way: way,
            ),
          );
          await t.pumpAndSettle();
        }

        Rect field() => t.getRect(find.byType(ComposerField));
        await ready(t, size: desk ? mac : phone);
        await lay();
        expect(field().left, room.left + (desk ? 12 : 28));
        for (final keyboard in [0.0, 300.0]) {
          await lay(margin: EdgeInsets.zero, keyboard: keyboard);
          expect(field().left, room.left);
          expect(field().right, room.right);
          expect(field().bottom, room.bottom);
        }
        await lay(
          margin: const EdgeInsetsDirectional.only(start: 10),
          way: TextDirection.rtl,
        );
        expect(field().left, room.left);
        expect(field().right, room.right - 10);
      },
    );
  }
}
