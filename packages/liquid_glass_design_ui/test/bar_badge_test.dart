import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A badge on a bar's button and a subtitle under a large title, as iOS 27.2's (iPhone 17 Pro, safe area 62): a count of 3 on a bell at
// 286 to 325.3 in a group whose glass is 61.33 to 105.33 stands at 310 to 328, 59.33 to 77.33; "12 unread" under the large title "Inbox"
// makes the bar end at 187.33 where it ends at 168 without, the title's letters on 155 and the subtitle's on 171.33.
void main() {
  setUpAll(loadGlass);

  const bell = Key('bell');

  Future<double> show(
    WidgetTester t, {
    Widget? subtitle,
    Widget? badge,
    TextDirection way = TextDirection.ltr,
    ScrollController? scroll,
    bool large = true,
    bool pad = false,
    double text = 1,
  }) async {
    t.view
      ..physicalSize = (pad ? const Size(834, 1210) : const Size(402, 874)) * 3
      ..devicePixelRatio = 3;
    addTearDown(t.view.reset);
    var top = 0.0;
    await t.pumpWidget(
      GlassApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(text),
              padding: EdgeInsets.only(top: pad ? 32 : 62, bottom: 34),
              viewPadding: EdgeInsets.only(top: pad ? 32 : 62, bottom: 34),
            ),
            child: Directionality(
              textDirection: way,
              child: GlassBarRoom(
                bar: GlassNavigationBar(
                  title: const Text('Inbox'),
                  subtitle: subtitle,
                  large: large,
                  controller: scroll,
                  trailing: [
                    GlassButtonGroup(
                      items: [
                        GlassBarItem(
                          icon:
                              badge ??
                              const GlassBadge(
                                count: 3,
                                child: SizedBox.square(
                                  key: bell,
                                  dimension: 24,
                                ),
                              ),
                          semanticLabel: 'Bell',
                          onPressed: () {},
                        ),
                        GlassBarItem(
                          icon: const SizedBox.square(dimension: 24),
                          semanticLabel: 'Compose',
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
                builder: (context, at) {
                  top = at;
                  return ListView(
                    controller: scroll,
                    padding: EdgeInsets.only(top: at),
                    children: [
                      for (var i = 0; i < 40; i++)
                        SizedBox(height: 52, child: Text('Message $i')),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    return top;
  }

  // The button's place on the glass, and the badge's capsule.
  Rect place(WidgetTester t) => t.getRect(
    find
        .ancestor(of: find.byKey(bell), matching: find.byType(ConstrainedBox))
        .first,
  );
  Rect pill(WidgetTester t, String words) => t.getRect(
    find
        .ancestor(of: find.text(words), matching: find.byType(DecoratedBox))
        .first,
  );

  testWidgets(
    "a badge on a bar's button stands on its place's corner, as Apple's",
    (t) async {
      await show(t);
      final at = place(t), badge = pill(t, '3');
      // Its end 2.7 past the place's, its middle 7 under the glass's top (4 over the place).
      expect(badge.right, moreOrLessEquals(at.right + 2.7, epsilon: .05));
      expect(badge.center.dy, moreOrLessEquals(at.top - 4 + 7, epsilon: .05));
      expect(badge.height, moreOrLessEquals(18.33, epsilon: .05));
    },
  );

  testWidgets(
    'a longer count grows towards the start, its end in the same place',
    (t) async {
      await show(
        t,
        badge: const GlassBadge(
          count: 128,
          child: SizedBox.square(key: bell, dimension: 24),
        ),
      );
      final at = place(t), badge = pill(t, '128');
      expect(badge.right, moreOrLessEquals(at.right + 2.7, epsilon: .05));
      expect(badge.width, greaterThan(18.33));
    },
  );

  testWidgets('right to left it stands on the start of the place, mirrored', (
    t,
  ) async {
    await show(t, way: TextDirection.rtl);
    final at = place(t), badge = pill(t, '3');
    expect(badge.left, moreOrLessEquals(at.left - 2.7, epsilon: .05));
    expect(badge.center.dy, moreOrLessEquals(at.top - 4 + 7, epsilon: .05));
  });

  testWidgets("a screen reader hears it with the button, in the app's words", (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await show(
      t,
      badge: const GlassBadge(
        count: 3,
        semanticLabel: '3 unread',
        child: SizedBox.square(key: bell, dimension: 24),
      ),
    );
    final button = t.getSemantics(find.bySemanticsLabel('Bell'));
    expect(button.value, '3 unread');
    handle.dispose();
  });

  testWidgets('without words of its own it hears the count', (t) async {
    final handle = t.ensureSemantics();
    await show(t);
    expect(t.getSemantics(find.bySemanticsLabel('Bell')).value, '3');
    handle.dispose();
  });

  testWidgets('a dot is heard only in the words given it', (t) async {
    final handle = t.ensureSemantics();
    await show(
      t,
      badge: const GlassBadge.dot(
        child: SizedBox.square(key: bell, dimension: 24),
      ),
    );
    expect(t.getSemantics(find.bySemanticsLabel('Bell')).value, '');
    await show(
      t,
      badge: const GlassBadge.dot(
        semanticLabel: 'New',
        child: SizedBox.square(key: bell, dimension: 24),
      ),
    );
    expect(t.getSemantics(find.bySemanticsLabel('Bell')).value, 'New');
    handle.dispose();
  });

  testWidgets('a dot is a one-figure count without its figure, in its place', (
    t,
  ) async {
    await show(t);
    final count = pill(t, '3');
    await show(
      t,
      badge: const GlassBadge.dot(
        child: SizedBox.square(key: bell, dimension: 24),
      ),
    );
    final dot = t.getRect(
      find
          .byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                w.decoration is ShapeDecoration &&
                (w.decoration as ShapeDecoration).shape is CircleBorder,
          )
          .last,
    );
    // A count's figure is wider in the test font than in the system's, so its end and height are what is compared.
    expect(dot.width, moreOrLessEquals(count.height, epsilon: .05));
    expect(dot.height, moreOrLessEquals(count.height, epsilon: .05));
    expect(dot.right, moreOrLessEquals(count.right, epsilon: .05));
    expect(dot.center.dy, moreOrLessEquals(count.center.dy, epsilon: .05));
  });

  testWidgets('a subtitle cut short stands at the start with its title, '
      'one that fits under it in the middle', (t) async {
    const long =
        '12 unread messages from the coast path walking group this morning';
    await show(t, subtitle: const Text(long), large: false);
    expect(t.getTopLeft(find.text('Inbox')).dx, 16);
    expect(t.getTopLeft(find.text(long)).dx, 16);
    // Cut 12 before the buttons' glass, as Apple's (282 against 270).
    expect(
      t.getRect(find.byType(GlassButtonGroup)).left -
          t.getRect(find.text(long)).right,
      moreOrLessEquals(12, epsilon: .05),
    );
    await show(t, subtitle: const Text('12 unread'), large: false);
    expect(
      t.getCenter(find.text('Inbox')).dx,
      moreOrLessEquals(t.getCenter(find.text('12 unread')).dx, epsilon: .05),
    );
  });

  testWidgets('a cut subtitle\'s first letter stands flush with its title\'s, '
      'either way', (t) async {
    const long =
        '12 unread messages from the coast path walking group this morning';
    // Where the first letter of [words] stands: its glyph's start.
    double first(String words, {required bool rtl}) {
      final paragraph = t.renderObject<RenderParagraph>(
        find.descendant(of: find.text(words), matching: find.byType(RichText)),
      );
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: words.length),
      );
      final edge = rtl
          ? boxes.map((b) => b.right).reduce(math.max)
          : boxes.map((b) => b.left).reduce(math.min);
      return paragraph.localToGlobal(Offset(edge, 0)).dx;
    }

    for (final rtl in [false, true]) {
      await show(
        t,
        subtitle: const Text(long),
        large: false,
        way: rtl ? TextDirection.rtl : TextDirection.ltr,
      );
      expect(
        first(long, rtl: rtl),
        moreOrLessEquals(first('Inbox', rtl: rtl), epsilon: .05),
        reason: rtl ? 'right to left' : 'left to right',
      );
    }
  });

  testWidgets('nothing marks it at 0', (t) async {
    await show(
      t,
      badge: const GlassBadge(
        count: 0,
        child: SizedBox.square(key: bell, dimension: 24),
      ),
    );
    expect(find.text('0'), findsNothing);
  });

  testWidgets(
    'a subtitle under a large title makes the bar higher and the title stand lower',
    (t) async {
      for (final (pad, safe) in [(false, 62), (true, 32)]) {
        final without = await show(t, pad: pad);
        // The large title, where the small one is there too, faded.
        Finder large(String words) => find.byWidgetPredicate(
          (w) =>
              w is RichText &&
              w.text.toPlainText() == words &&
              (w.text.style?.fontSize ?? 0) != 15 &&
              (w.text.style?.fontSize ?? 0) != 17 &&
              (w.text.style?.fontSize ?? 0) != 12,
        );
        final before = t.getTopLeft(large('Inbox')).dy;
        final top = await show(t, subtitle: const Text('12 unread'), pad: pad);
        expect(without, moreOrLessEquals(safe + 106, epsilon: .05));
        expect(top, moreOrLessEquals(safe + 125.33, epsilon: .05));
        expect(
          t.getTopLeft(large('Inbox')).dy,
          moreOrLessEquals(before + 2.33, epsilon: .05),
        );
        expect(
          t.getTopLeft(large('12 unread')).dy - t.getTopLeft(large('Inbox')).dy,
          moreOrLessEquals(38.33, epsilon: .05),
        );
        final words = t.widget<RichText>(large('12 unread'));
        expect(words.text.style!.fontSize, 11);
        expect(
          t.getRect(large('12 unread')).height,
          moreOrLessEquals(13.33, epsilon: .4),
        );
      }
    },
  );

  testWidgets(
    'with larger text a large title and its subtitle grow as Apple\'s, and the bar with them',
    (t) async {
      double drawn(String words) {
        final text = t.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text(words).first,
            matching: find.byType(RichText),
          ),
        );
        return text.textScaler.scale(text.text.style!.fontSize!);
      }

      for (final (text, title, under, end) in [
        (14 / 17, 31.0, 11.0, 125.33),
        (19 / 17, 36.0, 13.0, 127.67),
        (23 / 17, 40.0, 17.0, 134.33),
        (33 / 17, 48.0, 24.0, 150.33),
        (53 / 17, 60.0, 40.0, 181.0),
      ]) {
        // An iPad's are the same, and a title alone finds its room too.
        await show(t, pad: true, text: text);
        await show(t, subtitle: const Text('12 unread'), pad: true, text: text);
        expect(t.takeException(), isNull);
        final top = await show(
          t,
          subtitle: const Text('12 unread'),
          text: text,
        );
        expect(drawn('Inbox'), moreOrLessEquals(title, epsilon: .01));
        expect(drawn('12 unread'), moreOrLessEquals(under, epsilon: .01));
        expect(top - 62, moreOrLessEquals(end, epsilon: .3));
        // Both lie in the bar, one under the other.
        final a = t.getRect(find.text('Inbox').first),
            b = t.getRect(find.text('12 unread').first);
        expect(a.top, greaterThanOrEqualTo(62 + 54));
        expect(b.center.dy, greaterThan(a.center.dy + 20));
        expect(b.bottom, lessThan(top));
      }
    },
  );

  testWidgets(
    'with the large title gone, the small one has the subtitle under it',
    (t) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await show(t, subtitle: const Text('12 unread'), scroll: scroll);
      scroll.jumpTo(200);
      await t.pumpAndSettle();
      final shown = find.text('12 unread').hitTestable();
      expect(shown, findsOneWidget);
      expect(t.getTopLeft(shown).dy, lessThan(116));
    },
  );
}
