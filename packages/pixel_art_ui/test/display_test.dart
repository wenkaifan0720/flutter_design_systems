import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core/ui_core.dart' show RawButton;

import 'support.dart';

Widget _wide(Widget child, {int art = 120, int? high}) => Builder(
  builder: (context) => SizedBox(
    width: PixelGrid.of(context).art(art),
    height: high == null ? null : PixelGrid.of(context).art(high),
    child: child,
  ),
);

Widget _carousel({
  PixelCarouselController? controller,
  ValueChanged<int>? onPageChanged,
  bool loop = false,
}) => _wide(
  PixelCarousel(
    itemCount: 3,
    controller: controller,
    loop: loop,
    onPageChanged: onPageChanged,
    semanticLabel: 'Highlights',
    itemBuilder: (context, i) => Center(child: Text('Slide ${i + 1}')),
  ),
);

void main() {
  group('PixelScrollArea', () {
    Widget area(ScrollController scroll) => _wide(
      high: 60,
      PixelScrollArea(
        controller: scroll,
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
        await tester.pumpWidget(host(rtl: rtl, area(scroll)));
        await tester.pump();
        final box = tester.getRect(find.byType(PixelScrollArea));
        final bars = find.descendant(
          of: find.byType(PixelScrollArea),
          matching: find.byType(PixelPaint),
        );
        final narrow = bars
            .evaluate()
            .map((e) => tester.getRect(find.byWidget(e.widget)))
            .where((r) => r.width < 20 && r.height > 20);
        expect(narrow, isNotEmpty);
        for (final r in narrow) {
          expect(rtl ? r.left - box.left : box.right - r.right, lessThan(1));
        }
        scroll.dispose();
      }
    });
  });

  testWidgets('PixelSplitView: the arrows move the divider; RTL mirrors', (
    tester,
  ) async {
    for (final rtl in [false, true]) {
      final shares = <double>[];
      await tester.pumpWidget(
        host(
          rtl: rtl,
          _wide(
            high: 60,
            PixelSplitView(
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

  group('PixelCarousel', () {
    testWidgets('the arrows, the pips and the keys turn it', (tester) async {
      final pages = <int>[];
      await tester.pumpWidget(host(_carousel(onPageChanged: pages.add)));
      await tester.tap(find.bySemanticsLabel('Next page'));
      await tester.pumpAndSettle();
      final keys = find.descendant(
        of: find.byType(PixelCarousel),
        matching: find.byType(RawButton),
      );
      expect(keys, findsNWidgets(5));
      await tester.tap(keys.at(3));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Previous page'));
      await tester.pumpAndSettle();
      expect(pages, [1, 2, 1]);
    });

    testWidgets('the ends stop unless it loops', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(host(_carousel()));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Previous page')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      await tester.pumpWidget(host(_carousel(loop: true)));
      await tester.pump();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Previous page')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: true),
      );
      handle.dispose();
    });

    testWidgets('turns at once under Reduce Motion', (tester) async {
      final controller = PixelCarouselController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        host(reduce: true, _carousel(controller: controller)),
      );
      await tester.tap(find.bySemanticsLabel('Next page'));
      await tester.pump();
      await tester.pump();
      expect(controller.page, 1);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('next is at the reading end', (tester) async {
      for (final rtl in [false, true]) {
        await tester.pumpWidget(host(rtl: rtl, _carousel()));
        expect(
          tester.getCenter(find.bySemanticsLabel('Next page')).dx >
              tester.getCenter(find.bySemanticsLabel('Previous page')).dx,
          !rtl,
        );
      }
    });
  });

  testWidgets('PixelTimeline is a list of its entries', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        _wide(
          const PixelTimeline(
            entries: [
              PixelTimelineEntry(title: 'Sketch', time: '09:00'),
              PixelTimelineEntry(
                title: 'Ink',
                status: PixelTimelineStatus.current,
              ),
              PixelTimelineEntry(
                title: 'Print',
                subtitle: 'Friday',
                status: PixelTimelineStatus.upcoming,
              ),
            ],
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(PixelTimeline)),
      isSemantics(role: SemanticsRole.list),
    );
    expect(
      tester.getCenter(find.text('Sketch')).dy,
      lessThan(tester.getCenter(find.text('Print')).dy),
    );
    expect(find.text('Friday'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('PixelAvatarGroup counts the rest; first at the start', (
    tester,
  ) async {
    for (final rtl in [false, true]) {
      await tester.pumpWidget(
        host(
          rtl: rtl,
          const PixelAvatarGroup(
            max: 2,
            semanticLabel: 'Four people',
            children: [
              PixelAvatar(initials: 'MR'),
              PixelAvatar(initials: 'JO', tone: 1),
              PixelAvatar(initials: 'AN', tone: 2),
              PixelAvatar(initials: 'KT', tone: 3),
            ],
          ),
        ),
      );
      expect(find.text('+2'), findsOneWidget);
      expect(find.byType(PixelAvatar), findsNWidgets(2));
      expect(find.bySemanticsLabel('Four people'), findsOneWidget);
      // Built last to first, so the first paints on top.
      final first = tester.getCenter(find.byType(PixelAvatar).at(1)).dx;
      final second = tester.getCenter(find.byType(PixelAvatar).at(0)).dx;
      final rest = tester.getCenter(find.text('+2')).dx;
      expect(first < second && second < rest, !rtl);
      expect(first > second && second > rest, rtl);
      // They overlap: closer than an avatar is wide.
      final size = tester.getSize(find.byType(PixelAvatar).first).width;
      expect((second - first).abs(), lessThan(size));
    }
  });

  group('PixelBadge', () {
    testWidgets('says its label, or the one given', (tester) async {
      await tester.pumpWidget(
        host(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelBadge(label: 'New', tone: PixelBadgeTone.fill),
              PixelBadge(
                label: '3',
                semanticLabel: '3 unread',
                child: PixelIcon(PixelIcons.bell),
              ),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('New'), findsOneWidget);
      expect(find.bySemanticsLabel('3 unread'), findsOneWidget);
    });

    testWidgets('pins to the top reading end', (tester) async {
      for (final rtl in [false, true]) {
        await tester.pumpWidget(
          host(
            rtl: rtl,
            const PixelBadge(
              semanticLabel: 'New mail',
              child: PixelIcon(PixelIcons.mail),
            ),
          ),
        );
        final icon = tester.getRect(find.byType(PixelIcon));
        final dot = tester.getRect(find.bySemanticsLabel('New mail'));
        expect(dot.top, lessThan(icon.top));
        expect(dot.center.dx > icon.center.dx, !rtl);
      }
    });
  });

  testWidgets('PixelMedia is an image by its label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      host(
        _wide(
          const PixelMedia(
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

  testWidgets('PixelDescriptionList stacks when narrow', (tester) async {
    Future<bool> beside(int art) async {
      await tester.pumpWidget(
        host(
          _wide(
            art: art,
            const PixelDescriptionList(
              items: [PixelDescription('Status', Text('Open'))],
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

  testWidgets('whole art pixels at every density and at 200%', (tester) async {
    for (final dpr in dprs) {
      for (final scale in [1.0, 2.0]) {
        final scroll = ScrollController();
        setView(tester, dpr, const Size(900, 3000));
        await tester.pumpWidget(
          host(
            textScale: scale,
            alignment: Alignment.topLeft,
            SingleChildScrollView(
              child: _wide(
                art: 180,
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _wide(
                      art: 180,
                      high: 50,
                      PixelScrollArea(
                        controller: scroll,
                        child: SingleChildScrollView(
                          controller: scroll,
                          child: const SizedBox(height: 900),
                        ),
                      ),
                    ),
                    _wide(
                      art: 180,
                      high: 50,
                      const PixelSplitView(
                        first: SizedBox.expand(),
                        second: SizedBox.expand(),
                      ),
                    ),
                    PixelCarousel(
                      itemCount: 3,
                      itemBuilder: (context, i) => Text('Slide $i'),
                    ),
                    const PixelTimeline(
                      entries: [
                        PixelTimelineEntry(title: 'Sketch', time: '09:00'),
                        PixelTimelineEntry(
                          title: 'Ink',
                          subtitle: 'Brush',
                          status: PixelTimelineStatus.current,
                        ),
                        PixelTimelineEntry(
                          title: 'Print',
                          status: PixelTimelineStatus.upcoming,
                        ),
                      ],
                    ),
                    const Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: PixelAvatarGroup(
                        max: 2,
                        children: [
                          PixelAvatar(initials: 'MR'),
                          PixelAvatar(initials: 'JO'),
                          PixelAvatar(initials: 'AN'),
                        ],
                      ),
                    ),
                    const Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: PixelBadge(
                        label: '12',
                        child: PixelBadge(label: 'New', icon: PixelIcons.check),
                      ),
                    ),
                    const PixelMedia(aspectRatio: 16 / 9, caption: Text('Cap')),
                    const PixelDescriptionList(
                      items: [
                        PixelDescription('Status', Text('Open')),
                        PixelDescription('Owner', Text('Maya Ruiz')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$dpr x$scale');
        expectWholeArt(tester, find.byType(Column).first, dpr);
        scroll.dispose();
      }
    }
  });
}
