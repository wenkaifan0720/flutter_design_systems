// Where things stand as the room, the text or the content changes.
import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

import 'support.dart';

void _none() {}
void _pick(int _) {}

void main() {
  setUpAll(spectrumLoadFonts);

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
        SpectrumApp(
          builder: (context, page) =>
              Directionality(textDirection: direction, child: page!),
          home: Center(
            child: SpectrumTabs(
              tabs: [for (final name in names) SpectrumTab(label: name)],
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

  for (final density in SpectrumScale.values) {
    testWidgets('a button at the end of one line stands in its middle, '
        '${density.name}', (tester) async {
      await show(
        tester,
        const SizedBox(width: 280, child: SpectrumPasswordField()),
        theme: SpectrumThemeData.light(scale: density),
      );
      expect(
        tester.getCenter(find.byType(SpectrumFieldButton)).dy,
        closeTo(tester.getCenter(find.byType(SpectrumTextField)).dy, 0.6),
      );
    });

    testWidgets('an hour of one figure stands at its colon under a pointer, '
        '${density.name}', (tester) async {
      await show(
        tester,
        SpectrumTimeField(
          value: const SpectrumTimeOfDay(hour: 9, minute: 30),
          onChanged: (_) {},
        ),
        theme: SpectrumThemeData.light(scale: density),
      );
      final hour = tester.getRect(find.text('9'));
      final colon = tester.getRect(find.text(':'));
      expect(colon.left - hour.right, lessThan(5));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('segments keep the corner of one, also under one another, '
        'at $scale', (tester) async {
      await show(
        tester,
        const SpectrumSegmentedControl<int>(
          semanticLabel: 'Text size',
          segments: [
            SpectrumSegment(value: 0, label: 'System'),
            SpectrumSegment(value: 1, label: '100%'),
            SpectrumSegment(value: 2, label: '150%'),
            SpectrumSegment(value: 3, label: '200%'),
          ],
          value: 3,
          onChanged: _pick,
        ),
        scale: scale,
        width: scale == 1 ? 480 : 280,
      );
      final control = find.byType(SpectrumSegmentedControl<int>);
      final well = find.descendant(
        of: control,
        matching: find.byType(SpectrumSurface),
      );
      final first = tester.getRect(find.text('System'));
      final last = tester.getRect(find.text('200%'));
      final stacked = last.top > first.bottom;
      expect(stacked, scale == 2);
      final round = tester.widget<SpectrumSurface>(well.first).face.radius;
      final height = tester.getSize(well.first).height;
      expect(round, lessThanOrEqualTo(height / (stacked ? 4 : 1) / 2 + 1));
    });
  }

  testWidgets("large text makes a desktop's bar higher", (tester) async {
    window(tester, const Size(1440, 900), scale: 2);
    await tester.pumpWidget(
      const SpectrumApp(
        home: CustomScrollView(
          slivers: [
            SpectrumSliverAppBar(title: 'Projects'),
            SpectrumSliverPage(
              sliver: SliverToBoxAdapter(child: Text('Workshops')),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final name = tester.getRect(find.text('Projects').last);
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
          SpectrumPageDots(pageCount: 5, page: page, onPageChanged: (_) {}),
        );
        final dots = [
          for (final dot in find.byType(AnimatedContainer).evaluate())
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
        SpectrumCarousel(
          itemCount: 6,
          itemBuilder: (context, index) => Center(child: Text('$index')),
        ),
        width: width,
      );
      expect(
        find.descendant(
          of: find.byType(SpectrumPageDots),
          matching: find.byType(RawButton),
        ),
        findsNWidgets(presses),
      );
    }
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('each step of a tour begins at its top', (tester) async {
    window(tester, const Size(844, 390));
    var step = 0;
    await tester.pumpWidget(
      SpectrumApp(
        home: StatefulBuilder(
          builder: (context, set) => SpectrumTour(
            step: step,
            onStepChanged: (next) => set(() => step = next ?? 0),
            steps: [
              for (final name in ['First', 'Second'])
                SpectrumTourStep(title: Text(name), body: Text('Words ' * 300)),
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
      const link = SpectrumLink(onPressed: _none, child: Text('3'));
      expect(await height(link), closeTo(plain, 1));
      await show(tester, link, scale: scale);
      final target = tester.getSize(find.byType(SpectrumLink));
      expect(target.shortestSide, greaterThanOrEqualTo(36));
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }
}
