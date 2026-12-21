// A popover's window keeps its whole size as it unrolls, so near the
// screen's foot its overlay finds room over its anchor for all of it.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

Widget _atFoot(Widget child) => PixelApp(
  home: Stack(children: [Positioned(left: 300, bottom: 30, child: child)]),
);

void _window(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('a hover card near the foot opens over its name, whole', (
    tester,
  ) async {
    _window(tester);
    await tester.pumpWidget(
      _atFoot(
        PixelHoverCard(
          card: (context) => const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sam Okafor'),
              Text('Cartography'),
              Text('25h 30m this week'),
            ],
          ),
          child: const Text('Sam'),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await tester.pump();
    await mouse.moveTo(tester.getCenter(find.text('Sam')));
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    final name = tester.getRect(find.text('Sam'));
    expect(tester.getRect(find.text('Sam Okafor')).top, greaterThan(0));
    expect(
      tester.getRect(find.text('25h 30m this week')).bottom,
      lessThanOrEqualTo(name.top),
    );
  });

  testWidgets('a popover near the foot opens over its key, whole', (
    tester,
  ) async {
    _window(tester);
    await tester.pumpWidget(
      _atFoot(
        PixelPopover(
          builder: (context, anchor) =>
              PixelButton(onPressed: anchor.toggle, child: const Text('Sort')),
          content: (context, close) => const Column(
            mainAxisSize: MainAxisSize.min,
            children: [Text('By title'), Text('By author'), Text('By date')],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    final key = tester.getRect(find.text('Sort'));
    expect(tester.getRect(find.text('By title')).top, greaterThan(0));
    expect(
      tester.getRect(find.text('By date')).bottom,
      lessThanOrEqualTo(key.top),
    );
  });
}
