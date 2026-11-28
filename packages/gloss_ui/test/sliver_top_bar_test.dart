// A page that scrolls its own list heads it with the bar as a sliver: the
// large title collapses into the bar as the list scrolls.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

void main() {
  testWidgets('a sliver bar collapses over its list', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => GlossHost(child: child!),
        home: GlossScreen(
          scroll: false,
          fullBleed: true,
          body: CustomScrollView(
            controller: controller,
            slivers: [
              const GlossSliverTopBar(
                bar: GlossTopBar(title: 'Books', large: true),
              ),
              SliverList.list(
                children: [
                  for (var i = 0; i < 40; i++)
                    SizedBox(height: 48, child: Text('Row $i')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bar = find.byType(GlossBar).first;
    final rest = tester.getSize(bar).height;
    expect(rest, greaterThan(GlossTopBar.height + 24));
    final first = tester.getTopLeft(find.text('Row 0')).dy;
    expect(first, moreOrLessEquals(rest, epsilon: 0.01));

    controller.jumpTo(400);
    await tester.pump();
    expect(tester.getSize(bar).height, GlossTopBar.height);
    expect(tester.getTopLeft(bar).dy, 0, reason: 'pinned');
    // A row scrolled under the bar is hidden by it: the bar takes the tap.
    await tester.tapAt(const Offset(195, 20));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a bar without a large title pins at its own height', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => GlossHost(child: child!),
        home: GlossScreen(
          scroll: false,
          fullBleed: true,
          body: CustomScrollView(
            controller: controller,
            slivers: [
              const GlossSliverTopBar(bar: GlossTopBar(title: 'Book')),
              SliverList.list(
                children: [
                  for (var i = 0; i < 40; i++)
                    SizedBox(height: 48, child: Text('Row $i')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bar = find.byType(GlossBar).first;
    expect(tester.getSize(bar).height, GlossTopBar.height);
    controller.jumpTo(400);
    await tester.pump();
    expect(tester.getSize(bar).height, GlossTopBar.height);
    expect(tester.getTopLeft(bar).dy, 0);
  });
}
