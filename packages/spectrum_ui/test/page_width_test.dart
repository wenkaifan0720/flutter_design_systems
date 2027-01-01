import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

const _action = SpectrumActionButton.icon(
  icon: SpectrumIcon(SpectrumIcons.search),
  semanticLabel: 'Search',
  onPressed: _none,
);

Future<void> _page(
  WidgetTester tester,
  double window, {
  double maxWidth = spectrumPageWidth,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(window, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    SpectrumApp(
      theme: SpectrumThemeData.light(device: SpectrumDevice.desktop),
      home: CustomScrollView(
        slivers: [
          SpectrumSliverAppBar(
            title: 'Tasks',
            actions: const [_action],
            maxWidth: maxWidth,
          ),
          SpectrumSliverPage(
            maxWidth: maxWidth,
            sliver: const SliverToBoxAdapter(
              child: SizedBox(key: Key('content'), height: 100),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() {
  for (final (window, width) in const [
    (411.0, 379.0),
    (1000.0, 936.0),
    (1440.0, 1200.0),
    (1920.0, 1200.0),
    (2560.0, 1200.0),
  ]) {
    testWidgets('a page in a window of ${window.round()} is '
        '${width.round()} wide, in the middle', (tester) async {
      await _page(tester, window);
      final content = tester.getRect(find.byKey(const Key('content')));
      expect((content.width, content.center.dx), (width, window / 2));
      final button = tester.getRect(find.byType(SpectrumActionButton));
      final name = tester.getRect(find.text('Tasks').last);
      expect(content.right - button.right, 0);
      expect(name.left - content.left, 0);
    });
  }

  testWidgets('a page can be narrower, and its bar with it', (tester) async {
    await _page(tester, 1920, maxWidth: 760);
    final content = tester.getRect(find.byKey(const Key('content')));
    expect((content.left, content.width), (580, 760));
    expect(tester.getRect(find.text('Tasks').last).left, 580);
    expect(tester.getRect(find.byType(SpectrumActionButton)).right, 1340);
  });

  testWidgets('a plain bar keeps to the same edges', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1920, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const SpectrumApp(
        home: Align(
          alignment: Alignment.topCenter,
          child: SpectrumAppBar(title: Text('Tasks'), actions: [_action]),
        ),
      ),
    );
    expect(tester.getRect(find.text('Tasks').last).left, 360);
    expect(tester.getRect(find.byType(SpectrumActionButton)).right, 1560);
  });

  testWidgets('what a phone\'s page holds starts well under its name', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(411, 911);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SpectrumApp(
        theme: SpectrumThemeData.light(device: SpectrumDevice.mobile),
        home: const CustomScrollView(
          slivers: [
            SpectrumSliverAppBar(title: 'Settings'),
            SpectrumSliverPage(
              sliver: SliverToBoxAdapter(
                child: SizedBox(key: Key('content'), height: 100),
              ),
            ),
          ],
        ),
      ),
    );
    final name = tester.getRect(find.text('Settings').last);
    final content = tester.getRect(find.byKey(const Key('content')));
    expect(content.top - name.center.dy, greaterThan(30));
  });
}

void _none() {}
