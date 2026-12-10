// By night as by day (state audit round 2, F6 and F7): a list row darkens
// while a finger holds it, as by day, and a row in a list box's paper changes
// there too; and a split view's bar shows its sides and its grip 3:1 from the
// window, as by day its black lines do.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support/painted.dart';
import 'support/plain_page.dart';

const _frame = ValueKey('frame');

Future<void> _mount(
  WidgetTester tester,
  Brightness brightness,
  TextDirection direction,
  Widget child,
) async {
  tester.view
    ..physicalSize = const Size(480, 360)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: retroDesktopPages,
      home: RetroDesktopTheme(
        data: RetroDesktopThemeData.classic(brightness),
        child: Directionality(
          textDirection: direction,
          child: Builder(
            builder: (context) => Align(
              alignment: Alignment.topCenter,
              child: RepaintBoundary(
                key: _frame,
                child: ColoredBox(
                  // The window's face, which a list in a window stands on.
                  color: RetroDesktopTheme.of(context).colors.platinumLight,
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      final name = '${brightness.name}, ${direction.name}';
      testWidgets('a list row darkens under a finger ($name)', (tester) async {
        await _mount(
          tester,
          brightness,
          direction,
          SizedBox(
            width: 360,
            child: RetroDesktopListTile(
              title: const Text('Route change'),
              subtitle: const Text('Unread'),
              onPressed: () {},
            ),
          ),
        );
        final rest = await paintedPixels(tester, find.byKey(_frame));
        final finger = await tester.startGesture(
          tester.getCenter(find.text('Route change')),
          kind: PointerDeviceKind.touch,
        );
        await tester.pump(const Duration(milliseconds: 200));
        final held = await paintedPixels(tester, find.byKey(_frame));
        await finger.up();
        await tester.pumpAndSettle();
        expect(paintedChange(rest, held), readsAtAGlance);
      });

      testWidgets('a row in a list box changes under a finger ($name)', (
        tester,
      ) async {
        await _mount(
          tester,
          brightness,
          direction,
          SizedBox(
            width: 360,
            height: 200,
            child: RetroDesktopReorderableListView<String>(
              items: const ['Park', 'Market'],
              labelOf: (stop) => stop,
              onReorder: (_, _) {},
              itemBuilder: (context, stop) => RetroDesktopListTile(
                title: Text(stop),
                subtitle: const Text('Make first'),
                onPressed: () {},
              ),
            ),
          ),
        );
        final rest = await paintedPixels(tester, find.byKey(_frame));
        final finger = await tester.startGesture(
          tester.getCenter(find.text('Park')),
          kind: PointerDeviceKind.touch,
        );
        await tester.pump(const Duration(milliseconds: 200));
        final held = await paintedPixels(tester, find.byKey(_frame));
        await finger.up();
        await tester.pumpAndSettle();
        expect(paintedChange(rest, held), readsAtAGlance);
      });

      testWidgets("a split view's bar stands 3:1 from the window ($name)", (
        tester,
      ) async {
        await _mount(
          tester,
          brightness,
          direction,
          const SizedBox(
            width: 300,
            height: 160,
            child: RetroDesktopResizable(
              first: SizedBox.expand(),
              second: SizedBox.expand(),
            ),
          ),
        );
        final window = RetroDesktopThemeData.classic(brightness)
            .colors
            .platinumLight;
        final pixels = await paintedPixels(tester, find.byKey(_frame));
        // Two 1 px sides down a 160 px bar in a 300 x 160 frame are 0.67% of
        // it; the grip adds its own.
        expect(paintedShareAt(pixels, window, 3), greaterThanOrEqualTo(0.6));
      });
    }
  }
}
