import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

void main() {
  SceneBinding.instance;
  Widget talk(List<Widget> messages, {double width = 320}) => SizedBox(
    width: width,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 3,
      children: messages,
    ),
  );
  Rect bubble(WidgetTester t, String words) => t.getRect(
    find
        .ancestor(
          of: find.text(words),
          matching: find.byWidgetPredicate(
            (w) => w.runtimeType.toString() == '_Bubble',
          ),
        )
        .first,
  );

  testWidgets(
    'mine stands at the end in the accent with white words; theirs at the start in grey; right to left they swap sides',
    (t) async {
      await ready(t);
      for (final way in TextDirection.values) {
        await t.pumpWidget(
          stage(
            talk(const [
              GlassChatBubble(
                side: RawChatSide.incoming,
                text: 'Are you on the ridge yet?',
              ),
              GlassChatBubble(side: RawChatSide.outgoing, text: 'Nearly.'),
            ]),
            way: way,
            color: const Color(0xFFFFFFFF),
          ),
        );
        final column = t.getRect(find.byType(Column).first),
            theirs = bubble(t, 'Are you on the ridge yet?'),
            mine = bubble(t, 'Nearly.');
        final ltr = way == TextDirection.ltr;
        expect(
          ltr ? theirs.left : theirs.right,
          ltr ? column.left : column.right,
          reason: '$way: theirs at the start',
        );
        expect(
          ltr ? mine.right : mine.left,
          ltr ? column.right : column.left,
          reason: '$way: mine at the end',
        );
        final seen = await see(t),
            blue = seen.colour(mine.topCenter + const Offset(0, 3)),
            grey = seen.colour(theirs.topCenter + const Offset(0, 3));
        expect(blue, [0, 136, 255]);
        expect(grey, [233, 233, 235]);
      }
      final words = t
          .widget<RichText>(
            find.descendant(
              of: find.text('Nearly.'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!;
      expect(words.color, const Color(0xFFFFFFFF));
    },
  );

  testWidgets('a bubble is four fifths of the conversation at most', (t) async {
    await t.pumpWidget(
      stage(
        talk(const [
          GlassChatBubble(
            side: RawChatSide.incoming,
            text: 'The last mile is steep and the path is loose, so take it slowly.',
          ),
        ]),
      ),
    );
    expect(
      bubble(
        t,
        'The last mile is steep and the path is loose, so take it slowly.',
      ).width,
      lessThanOrEqualTo(256),
    );
  });

  testWidgets(
    "the last of a run has a tight corner at its foot on the sender's side",
    (t) async {
      await ready(t);
      await t.pumpWidget(
        stage(
          talk(const [
            GlassChatBubble(
              side: RawChatSide.outgoing,
              text: 'One',
              position: RawChatRunPosition.first,
            ),
            GlassChatBubble(
              side: RawChatSide.outgoing,
              text: 'Two',
              position: RawChatRunPosition.last,
            ),
          ]),
          color: const Color(0xFFFFFFFF),
        ),
      );
      final seen = await see(t),
          first = bubble(t, 'One'),
          last = bubble(t, 'Two');
      // 3 points in from the corner: outside a corner of 18, inside one of 6.
      expect(seen.colour(first.bottomRight + const Offset(-3, -3)), [
        255,
        255,
        255,
      ]);
      expect(seen.colour(last.bottomRight + const Offset(-3, -3)), [
        0,
        136,
        255,
      ]);
      expect(seen.colour(last.bottomLeft + const Offset(3, -3)), [
        255,
        255,
        255,
      ]);
    },
  );

  testWidgets(
    'under the last of mine, its status; a message that failed has a red mark that sends it again',
    (t) async {
      final heard = t.ensureSemantics();
      var again = 0;
      await t.pumpWidget(
        stage(
          talk([
            const GlassChatBubble(
              side: RawChatSide.outgoing,
              text: 'Nearly.',
              position: RawChatRunPosition.first,
              status: RawChatStatus.delivered,
            ),
            const GlassChatBubble(
              side: RawChatSide.outgoing,
              text: 'See you there.',
              position: RawChatRunPosition.last,
              status: RawChatStatus.delivered,
            ),
            GlassChatBubble(
              side: RawChatSide.outgoing,
              text: 'Bring water.',
              status: RawChatStatus.failed,
              onRetry: () => again++,
            ),
          ]),
        ),
      );
      expect(
        find.text('Delivered'),
        findsOneWidget,
        reason: 'only under the last of the run',
      );
      expect(find.text('Not sent'), findsOneWidget);
      expect(
        find.bySemanticsLabel('You, See you there., Delivered'),
        findsOneWidget,
      );
      await t.tap(find.text('!'));
      expect(again, 1);
      expect(find.bySemanticsLabel('Try again'), findsOneWidget);
      heard.dispose();
    },
  );

  testWidgets(
    "on a desktop with a menu it shades under a pointer and shows the keyboard's ring",
    (t) async {
      await ready(t);
      await t.pumpWidget(
        RawPlatformScope(
          platform: TargetPlatform.macOS,
          child: stage(
            talk([
              GlassChatBubble(
                side: RawChatSide.incoming,
                text: 'Are you on the ridge yet?',
                menu: [GlassMenuItem(label: 'Copy', onSelected: () {})],
              ),
            ]),
            color: const Color(0xFFFFFFFF),
          ),
        ),
      );
      final box = bubble(t, 'Are you on the ridge yet?'),
          probe = box.topCenter + const Offset(0, 3);
      final rest = (await see(t)).at(probe);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(box.center);
      await t.pumpAndSettle();
      final over = (await see(t)).at(probe);
      expect(
        rest - over,
        closeTo(.046 * rest, 1.5),
        reason: 'a 4.6 % black: $rest, $over',
      );
      await mouse.removePointer();
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      final ring = (await see(t)).colour(box.centerLeft - const Offset(2, 0));
      expect(ring[0], lessThan(60), reason: 'the accent ring: $ring');
    },
  );

  testWidgets(
    'under a pointer a 4.6 % black in the light and a 4.8 % white in the dark, at once on a desktop, mine and theirs',
    (t) async {
      await ready(t);
      final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      for (final brightness in Brightness.values) {
        for (final side in [RawChatSide.incoming, RawChatSide.outgoing]) {
          await mouse.moveTo(Offset.zero);
          await t.pumpWidget(
            stage(
              RawPlatformScope(
                platform: TargetPlatform.macOS,
                child: talk([
                  GlassChatBubble(
                    key: ValueKey((brightness, side)),
                    side: side,
                    text: 'Bring water.',
                    onPressed: () {},
                  ),
                ]),
              ),
              brightness: brightness,
              color: brightness == Brightness.light
                  ? const Color(0xFFFFFFFF)
                  : const Color(0xFF000000),
            ),
          );
          await t.pumpAndSettle();
          final box = bubble(t, 'Bring water.'),
              probe = box.topCenter + const Offset(0, 3);
          final rest = (await see(t)).at(probe);
          await mouse.moveTo(box.center);
          final first = (await see(t)).at(probe);
          await t.pumpAndSettle();
          final over = (await see(t)).at(probe);
          final want = brightness == Brightness.light
              ? -.046 * rest
              : .048 * (255 - rest);
          expect(
            over - rest,
            closeTo(want, 1.5),
            reason: '$brightness, $side: $rest, $over',
          );
          expect(first, over, reason: 'at once');
        }
      }
      await mouse.removePointer();
    },
  );

  testWidgets('its menu opens on a long press', (t) async {
    var copied = 0;
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => GlassScope(child: child!),
        home: Center(
          child: talk([
            GlassChatBubble(
              side: RawChatSide.incoming,
              text: 'Are you on the ridge yet?',
              menu: [GlassMenuItem(label: 'Copy', onSelected: () => copied++)],
            ),
          ]),
        ),
      ),
    );
    final g = await t.startGesture(
      t.getCenter(find.text('Are you on the ridge yet?')),
    );
    await t.pump(const Duration(milliseconds: 800));
    await g.up();
    await t.pumpAndSettle();
    await t.tap(find.text('Copy'));
    await t.pumpAndSettle();
    expect(copied, 1);
  });

  testWidgets('a screen reader hears one sentence; the bubble adds no node', (
    t,
  ) async {
    final heard = t.ensureSemantics();
    await t.pumpWidget(
      stage(
        talk([
          GlassChatBubble(
            side: RawChatSide.incoming,
            sender: 'Mira',
            text: 'Are you on the ridge yet?',
            onPressed: () {},
          ),
        ]),
      ),
    );
    expect(
      find.bySemanticsLabel('Mira, Are you on the ridge yet?'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Are you on the ridge yet?'), findsNothing);
    heard.dispose();
  });

  testWidgets('words grow with the text', (t) async {
    await t.pumpWidget(
      stage(
        talk(const [GlassChatBubble(side: RawChatSide.incoming, text: 'Hi')]),
      ),
    );
    final small = bubble(t, 'Hi').height;
    await t.pumpWidget(
      stage(
        talk(const [GlassChatBubble(side: RawChatSide.incoming, text: 'Hi')]),
        text: 2,
      ),
    );
    expect(
      bubble(t, 'Hi').height,
      moreOrLessEquals(small + 15 * 1.3, epsilon: 1),
    );
  });
}
