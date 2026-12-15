import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

// [art] and [high] as the pixel suite's, at three and two logical pixels.
Widget _wide(Widget child, {int art = 120, int? high}) => SizedBox(
  width: art * 3.0,
  height: high == null ? null : high * 2.0,
  child: child,
);

void main() {
  setUpAll(loadSora);

  group('HologramScrollArea', () {
    Widget area(ScrollController scroll) => _wide(
      high: 60,
      HologramScrollArea(
        controller: scroll,
        alwaysShown: true,
        semanticLabel: 'Terms',
        child: SingleChildScrollView(
          controller: scroll,
          child: Column(
            children: [
              for (var i = 0; i < 30; i++)
                SizedBox(height: 20, child: Text('Line $i')),
            ],
          ),
        ),
      ),
    );

    testWidgets('a tab stop the keys scroll', (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(host(area(scroll)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      final step = scroll.offset;
      expect(step, greaterThan(0));
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.pumpAndSettle();
      expect(scroll.offset, greaterThan(step * 2));
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      expect(scroll.offset, 0);
    });

    testWidgets('the bar sits at the reading end', (tester) async {
      for (final rtl in [false, true]) {
        final scroll = ScrollController();
        await tester.pumpWidget(
          host(
            direction: rtl ? TextDirection.rtl : TextDirection.ltr,
            area(scroll),
          ),
        );
        await tester.pump();
        final box = tester.getRect(find.byType(HologramScrollArea));
        final bars = find.descendant(
          of: find.byType(HologramScrollArea),
          matching: find.byWidgetPredicate(
            (w) => w is HologramSurface && w.kind == HologramSurfaceKind.track,
          ),
        );
        final narrow = bars
            .evaluate()
            .map((e) => tester.getRect(find.byWidget(e.widget)))
            .where((r) => r.width < 20 && r.height > 20);
        expect(narrow, isNotEmpty);
        for (final r in narrow) {
          // The bar keeps a hair off the edge.
          expect(rtl ? r.left - box.left : box.right - r.right, lessThan(4));
        }
        scroll.dispose();
      }
    });
  });

  testWidgets('HologramSplitView: the arrows move the divider; RTL mirrors', (
    tester,
  ) async {
    for (final rtl in [false, true]) {
      final shares = <double>[];
      await tester.pumpWidget(
        host(
          direction: rtl ? TextDirection.rtl : TextDirection.ltr,
          _wide(
            high: 60,
            HologramSplitView(
              key: ValueKey(rtl),
              semanticLabel: 'Resize the list',
              onChanged: shares.add,
              first: const Text('List'),
              second: const Text('Detail'),
            ),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(shares.single, rtl ? lessThan(0.5) : greaterThan(0.5));
      expect(
        tester.getCenter(find.text('List')).dx <
            tester.getCenter(find.text('Detail')).dx,
        !rtl,
      );
    }
  });

  testWidgets('HologramAvatarGroup counts the rest; first at the start', (
    tester,
  ) async {
    for (final rtl in [false, true]) {
      await tester.pumpWidget(
        host(
          direction: rtl ? TextDirection.rtl : TextDirection.ltr,
          const HologramAvatarGroup(
            max: 2,
            semanticLabel: 'Four people',
            children: [
              HologramAvatar(initials: 'MR'),
              HologramAvatar(initials: 'JO'),
              HologramAvatar(initials: 'AN'),
              HologramAvatar(initials: 'KT'),
            ],
          ),
        ),
      );
      expect(find.text('+2'), findsOneWidget);
      // Two shown and the count.
      expect(find.byType(HologramAvatar), findsNWidgets(3));
      expect(find.bySemanticsLabel('Four people'), findsOneWidget);
      // Built last to first, so the first paints on top.
      expect(
        tester.getCenter(find.byType(HologramAvatar).last),
        tester.getCenter(find.text('MR')),
      );
      final first = tester.getCenter(find.text('MR')).dx;
      final second = tester.getCenter(find.text('JO')).dx;
      final rest = tester.getCenter(find.text('+2')).dx;
      expect(first < second && second < rest, !rtl);
      expect(first > second && second > rest, rtl);
      // They overlap: closer than an avatar is wide.
      final size = tester.getSize(find.byType(HologramAvatar).first).width;
      expect((second - first).abs(), lessThan(size));
      // Each is cut from the one it covers by a ring of the room.
      final room = HologramTheme.of(tester.element(find.text('MR')))
          .colors
          .room;
      expect(
        find
            .ancestor(
              of: find.widgetWithText(HologramAvatar, 'MR'),
              matching: find.byType(CustomPaint),
            )
            .first,
        paints..circle(radius: size / 2 + 2, color: room),
      );
    }
  });

  group('HologramBadge', () {
    testWidgets('says its label, or the one given', (tester) async {
      await tester.pumpWidget(
        host(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HologramBadge(label: 'New', tone: HologramTone.info),
              HologramBadge(
                label: '3',
                semanticLabel: '3 unread',
                child: ExcludeSemantics(child: Text('◇')),
              ),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('New'), findsOneWidget);
      expect(find.bySemanticsLabel('3 unread'), findsOneWidget);
      // On a glyph it stands over it; alone it is light on the page.
      bool raised(String words) => tester
          .widget<HologramSurface>(
            find.ancestor(
              of: find.text(words),
              matching: find.byType(HologramSurface),
            ),
          )
          .raised;
      expect(raised('3'), isTrue);
      expect(raised('New'), isFalse);
    });

    testWidgets('pins to the top reading end', (tester) async {
      for (final rtl in [false, true]) {
        await tester.pumpWidget(
          host(
            direction: rtl ? TextDirection.rtl : TextDirection.ltr,
            const HologramBadge(
              semanticLabel: 'New mail',
              child: ExcludeSemantics(child: Text('◇')),
            ),
          ),
        );
        final icon = tester.getRect(find.text('◇'));
        final dot = tester.getRect(find.bySemanticsLabel('New mail'));
        expect(dot.top, lessThan(icon.top));
        expect(dot.center.dx > icon.center.dx, !rtl);
      }
    });
  });

  testWidgets('HologramMedia is an image by its label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        _wide(
          const HologramMedia(
            aspectRatio: 4 / 3,
            semanticLabel: 'A desk by a window',
            caption: Text('The studio, May'),
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('A desk by a window')),
      isSemantics(label: 'A desk by a window', isImage: true),
    );
    expect(find.text('The studio, May'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('HologramDescriptionList stacks when narrow', (tester) async {
    Future<bool> beside(int art) async {
      await tester.pumpWidget(
        host(
          _wide(
            art: art,
            const HologramDescriptionList(
              items: [HologramDescription('Status', Text('Open'))],
            ),
          ),
        ),
      );
      return (tester.getCenter(find.text('Status')).dy -
                  tester.getCenter(find.text('Open')).dy)
              .abs() <
          4;
    }

    expect(await beside(160), isTrue);
    expect(await beside(80), isFalse);
  });

  group('HologramChatBubble', () {
    testWidgets('yours at the reading end, theirs at the start; mirrored', (
      tester,
    ) async {
      for (final rtl in [false, true]) {
        await tester.pumpWidget(
          host(
            direction: rtl ? TextDirection.rtl : TextDirection.ltr,
            _wide(
              const Column(
                children: [
                  HologramChatBubble(
                    side: HologramChatSide.incoming,
                    sender: 'Ana',
                    text: 'Are you in?',
                  ),
                  HologramChatBubble(
                    side: HologramChatSide.outgoing,
                    text: 'On my way',
                  ),
                ],
              ),
            ),
          ),
        );
        final box = tester.getRect(find.byType(Column).first);
        final theirs = tester.getRect(find.text('Are you in?'));
        final yours = tester.getRect(find.text('On my way'));
        expect(theirs.center.dx < box.center.dx, !rtl);
        expect(yours.center.dx > box.center.dx, !rtl);
        expect(find.text('Ana'), findsOneWidget);
      }
    });

    testWidgets('a failed message speaks in danger and offers a retry', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var tries = 0;
      await pumpHost(
        tester,
        _wide(
          HologramChatBubble(
            side: HologramChatSide.outgoing,
            text: 'Sent?',
            status: HologramChatStatus.failed,
            onRetry: () => tries++,
          ),
        ),
      );
      final bubble = tester.widget<HologramSurface>(
        find
            .ancestor(
              of: find.text('Sent?'),
              matching: find.byType(HologramSurface),
            )
            .first,
      );
      expect(bubble.states, contains(WidgetState.error));
      await tester.tap(find.text('Try again'));
      expect(tries, 1);
      // One button a screen reader finds inside the message.
      final retry = find.semantics.byPredicate(
        (node) =>
            !node.isMergedIntoParent &&
            node.getSemanticsData().label == 'Try again',
      );
      expect(
        retry.evaluate().single.getSemanticsData().flagsCollection.isButton,
        isTrue,
      );
      tester.semantics.tap(retry);
      expect(tries, 2);
      handle.dispose();
    });
  });

  group('HologramFloatingButton', () {
    testWidgets('a button by its label; off, it does nothing', (tester) async {
      final handle = tester.ensureSemantics();
      var pressed = 0;
      await pumpHost(
        tester,
        HologramFloatingButton(
          icon: const ExcludeSemantics(child: Text('+')),
          semanticLabel: 'New task',
          onPressed: () => pressed++,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('New task')),
        isSemantics(
          label: 'New task',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      await tester.tap(find.bySemanticsLabel('New task'));
      expect(pressed, 1);
      expect(tester.getSize(find.byType(HologramFloatingButton)).height, 56);
      handle.dispose();
    });

    testWidgets('extended, it grows with its words', (tester) async {
      await pumpHost(
        tester,
        HologramFloatingButton.extended(
          icon: const ExcludeSemantics(child: Text('+')),
          label: const Text('New task'),
          onPressed: () {},
        ),
        textScale: 2,
      );
      final size = tester.getSize(find.byType(HologramFloatingButton));
      expect(size.height, greaterThan(56));
      expect(size.width, greaterThan(size.height));
    });

    testWidgets('it stands over the page: nothing under it shows through', (
      tester,
    ) async {
      await pumpHost(
        tester,
        HologramFloatingButton(
          icon: const ExcludeSemantics(child: Text('+')),
          semanticLabel: 'New task',
          onPressed: () {},
        ),
      );
      final key = find.descendant(
        of: find.byType(HologramFloatingButton),
        matching: find.byType(HologramSurface),
      );
      expect(tester.widget<HologramSurface>(key).raised, isTrue);
      final panel = HologramTheme.of(tester.element(key)).colors.panel
          .withValues(alpha: 1);
      expect(key, paints..rrect(color: panel));
    });
  });

  testWidgets('HologramDivider is a rule of light, across or down', (
    tester,
  ) async {
    await pumpHost(
      tester,
      const SizedBox(
        width: 200,
        height: 100,
        child: Row(
          children: [
            Expanded(child: HologramDivider(indent: 20)),
            HologramDivider.vertical(),
          ],
        ),
      ),
    );
    final across = tester.getSize(find.byType(HologramDivider).first);
    final down = tester.getSize(find.byType(HologramDivider).last);
    expect(across.height, 16);
    expect(down, const Size(16, 100));
  });

  testWidgets('HologramScaffold floats its main action on a phone only', (
    tester,
  ) async {
    Widget app(double width) => MediaQuery(
      data: MediaQueryData(size: Size(width, 700)),
      child: HologramScaffold(
        destinations: const [
          HologramDestination(icon: Text('a'), label: 'Today'),
          HologramDestination(icon: Text('b'), label: 'Reports'),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        action: HologramFloatingButton(
          icon: const ExcludeSemantics(child: Text('+')),
          semanticLabel: 'New task',
          onPressed: () {},
        ),
        body: const SizedBox.expand(),
      ),
    );
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpHost(tester, app(390));
    final phone = tester.getRect(find.byType(HologramFloatingButton));
    final bar = tester.getRect(find.byType(HologramNavigationBar));
    expect(phone.bottom, lessThan(bar.top));
    expect(phone.right, greaterThan(300));
  });
}
