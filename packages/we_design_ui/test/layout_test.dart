// Where things stand as the room, the text or the content changes.
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'support.dart';

void _none() {}
void _pick(int _) {}

void main() {
  setUpAll(weLoadFonts);

  void window(WidgetTester tester, Size size, {double scale = 1}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  for (final direction in TextDirection.values) {
    testWidgets('the chosen tab stays in view as the window changes, '
        '${direction.name}', (tester) async {
      const names = ['Overview', 'Hours', 'Members', 'Files', 'Closing notes'];
      window(tester, const Size(390, 844));
      await tester.pumpWidget(
        WeApp(
          builder: (context, page) =>
              Directionality(textDirection: direction, child: page!),
          home: Center(
            child: WeTabBar(
              tabs: [for (final name in names) WeTab(label: name)],
              selectedIndex: 4,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      for (final width in [390.0, 260.0, 390.0]) {
        tester.view.physicalSize = Size(width, 844);
        await tester.pumpAndSettle();
        final chosen = tester.getRect(find.text(names.last));
        expect(chosen.left, greaterThanOrEqualTo(0), reason: '$width');
        expect(chosen.right, lessThanOrEqualTo(width), reason: '$width');
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('tabs that share a narrow window have it all for their words', (
    tester,
  ) async {
    const names = ['Overview', 'Hours', 'Tasks', 'Files'];
    window(tester, const Size(320, 844));
    await tester.pumpWidget(
      WeApp(
        home: Center(
          child: WeTabBar(
            tabs: [for (final name in names) WeTab(label: name)],
            selectedIndex: 0,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    expect(tester.getRect(find.text(names.first)).left, greaterThan(0));
    expect(tester.getRect(find.text(names.last)).right, lessThan(320));
  });

  testWidgets('a button at the end of one line stands in its middle', (
    tester,
  ) async {
    await show(tester, const SizedBox(width: 280, child: WePasswordField()));
    expect(
      tester.getCenter(find.byType(WeFieldButton)).dy,
      closeTo(tester.getCenter(find.byType(WeTextField)).dy, 0.6),
    );
  });

  testWidgets(
    'the figures of a time and a date stand as close as in a written one',
    (tester) async {
      await show(
        tester,
        Column(
          children: [
            WeTimeField(
              value: const WeTimeOfDay(hour: 9, minute: 30),
              onChanged: (_) {},
            ),
            WeDateField(value: DateTime(2026, 5, 4), onChanged: (_) {}),
          ],
        ),
      );
      double gap(Finder before, Finder after) =>
          tester.getRect(after).left - tester.getRect(before).right;
      expect(gap(find.text('9'), find.text(':')), lessThan(5));
      expect(gap(find.text(':'), find.text('30')), lessThan(5));
      expect(gap(find.text('5'), find.text('/').first), lessThan(5));
      expect(gap(find.text('/').first, find.text('4')), lessThan(5));
      expect(gap(find.text('4'), find.text('/').last), lessThan(5));
      expect(gap(find.text('/').last, find.text('2026')), lessThan(5));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  for (final scale in [1.0, 2.0]) {
    testWidgets('segments keep the corner of one, also under one another, '
        'at $scale', (tester) async {
      await show(
        tester,
        const WeSegmentedButton<int>(
          semanticLabel: 'Text size',
          segments: [
            WeSegment(value: 0, label: 'System'),
            WeSegment(value: 1, label: '100%'),
            WeSegment(value: 2, label: '150%'),
            WeSegment(value: 3, label: '200%'),
          ],
          value: 3,
          onChanged: _pick,
        ),
        scale: scale,
        width: 280,
      );
      final control = find.byType(WeSegmentedButton<int>);
      final well = find.descendant(
        of: control,
        matching: find.byType(WeSurface),
      );
      final first = tester.getRect(find.text('System'));
      final last = tester.getRect(find.text('200%'));
      final stacked = last.top > first.bottom;
      expect(stacked, scale == 2);
      final corners = tester.widget<WeSurface>(well.first).face.corners;
      expect(corners, BorderRadius.circular(6));
    });
  }

  testWidgets("large text makes a desktop's bar higher", (tester) async {
    window(tester, const Size(1440, 900), scale: 2);
    await tester.pumpWidget(
      const WeApp(
        home: CustomScrollView(
          slivers: [
            WeSliverAppBar(title: 'Projects'),
            WeSliverPage(sliver: SliverToBoxAdapter(child: Text('Workshops'))),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final name = tester.getRect(find.text('Projects'));
    expect(name.top, greaterThanOrEqualTo(0));
    expect(
      tester.getRect(find.text('Workshops')).top,
      greaterThan(name.bottom),
    );
    await tester.pumpWidget(const SizedBox());
  });

  for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
    testWidgets('page dots stand evenly round the open one', (tester) async {
      for (final page in [0, 2, 4]) {
        await show(
          tester,
          WePageDots(pageCount: 5, page: page, onPageChanged: (_) {}),
        );
        final dots = [
          for (final dot in find.byType(WeSurface).evaluate())
            tester.getRect(find.byWidget(dot.widget)),
        ];
        final gaps = [
          for (var i = 1; i < dots.length; i++)
            dots[i].left - dots[i - 1].right,
        ];
        expect(gaps, everyElement(closeTo(gaps.first, 0.5)));
      }
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(platform));
  }

  testWidgets("a carousel's dots are pressed only where each has room", (
    tester,
  ) async {
    for (final (width, presses) in [(294.0, 0), (600.0, 6)]) {
      await show(
        tester,
        WeCarousel(
          itemCount: 6,
          itemBuilder: (context, index) => Center(child: Text('$index')),
        ),
        width: width,
      );
      expect(
        find.descendant(
          of: find.byType(WePageDots),
          matching: find.byType(RawButton),
        ),
        findsNWidgets(presses),
      );
    }
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  for (final names in [
    ['Keep', 'Delete'],
    ['Cancel', 'Discard', 'Save changes'],
  ]) {
    testWidgets('${names.join(', ')} stand in one row or in one column', (
      tester,
    ) async {
      for (final width in [320.0, 390.0]) {
        for (final scale in [1.0, 2.0]) {
          window(tester, Size(width, 844), scale: scale);
          await tester.pumpWidget(
            WeApp(
              key: UniqueKey(),
              home: Center(
                child: WeDialog(
                  title: const Text('Leave without saving?'),
                  content: const Text('Your changes go.'),
                  actions: [
                    for (final name in names)
                      if (name == names.last)
                        WeButton.primary(onPressed: _none, child: Text(name))
                      else
                        WeButton(onPressed: _none, child: Text(name)),
                  ],
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          DesignDialogActionsCheck(
            label: '$width, $scale',
            actions: names,
          ).check(tester.element(find.byType(WeDialog))).verify();
        }
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('each step of a tour begins at its top', (tester) async {
    window(tester, const Size(844, 390));
    var step = 0;
    await tester.pumpWidget(
      WeApp(
        home: StatefulBuilder(
          builder: (context, set) => WeTour(
            step: step,
            onStepChanged: (next) => set(() => step = next ?? 0),
            steps: [
              for (final name in ['First', 'Second'])
                WeTourStep(title: Text(name), body: Text('Words ' * 300)),
            ],
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    ScrollPosition at() =>
        Scrollable.of(tester.element(find.textContaining('Words'))).position;
    at().jumpTo(at().maxScrollExtent);
    await tester.pumpAndSettle();
    expect(at().pixels, greaterThan(0));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Second'), findsOneWidget);
    expect(at().pixels, 0);
    await tester.pumpWidget(const SizedBox());
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('a link in a sentence keeps the line at $scale', (
      tester,
    ) async {
      Future<double> height(Widget mark) async {
        await show(
          tester,
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'A photo that is 4,800 pixels wide '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: mark,
                ),
                const TextSpan(text: ', and a phone shows it at 390.'),
              ],
            ),
            key: const ValueKey('sentence'),
          ),
          scale: scale,
        );
        return tester.getSize(find.byKey(const ValueKey('sentence'))).height;
      }

      final plain = await height(const SizedBox());
      const link = WeLink(onPressed: _none, child: Text('3'));
      expect(await height(link), closeTo(plain, 1));
      await show(tester, link, scale: scale);
      final target = tester.getSize(find.byType(WeLink));
      expect(target.shortestSide, greaterThanOrEqualTo(36));
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }

  testWidgets('a span of days names a year once, and not this one', (
    tester,
  ) async {
    for (final (from, to, words) in [
      (DateTime(2026, 9, 7), DateTime(2026, 12, 18), 'Sep 7 – Dec 18'),
      (DateTime(2027, 3), DateTime(2027, 4, 2), 'Mar 1 – Apr 2, 2027'),
      (
        DateTime(2026, 12, 28),
        DateTime(2027, 1, 3),
        'Dec 28, 2026 – Jan 3, 2027',
      ),
    ]) {
      await show(
        tester,
        WeDateRangePicker(
          labelText: 'Dates',
          value: WeDateRange(start: from, end: to),
          currentDate: DateTime(2026, 11, 20),
          firstDate: DateTime(2026),
          lastDate: DateTime(2027, 12, 31),
          onChanged: (_) {},
        ),
      );
      expect(find.text(words), findsOneWidget);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
