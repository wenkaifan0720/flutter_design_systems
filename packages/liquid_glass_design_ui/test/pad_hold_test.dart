import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// How long a thing is held until its menu comes (iOS and iPadOS 27.2, by the app's own clock): on an iPhone a finger gone at .397 s has tapped
// and one gone at .432 s has held, on an iPad .311 s is no hold yet and .355 s is one.
void main() {
  const phone = Size(402, 874), pad = Size(834, 1194), lying = Size(1194, 834);

  Future<String> held(WidgetTester t, Size size, int milliseconds) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    var tapped = false;
    await t.pumpWidget(
      GlassApp(
        home: Center(
          child: GlassContextMenu(
            items: [GlassMenuItem(label: 'Copy', onPressed: () {})],
            child: GestureDetector(
              onTap: () => tapped = true,
              child: const ColoredBox(
                color: Color(0xFFFFFFFF),
                child: SizedBox(width: 200, height: 60, child: Text('Held')),
              ),
            ),
          ),
        ),
      ),
    );
    final finger = await t.startGesture(t.getCenter(find.text('Held')));
    await t.pump();
    await t.pump(Duration(milliseconds: milliseconds));
    await finger.up();
    await t.pump(const Duration(milliseconds: 500));
    await t.pumpAndSettle();
    final open = find.text('Copy').evaluate().isNotEmpty;
    await t.pumpWidget(const SizedBox());
    return open
        ? 'menu'
        : tapped
        ? 'tap'
        : 'nothing';
  }

  testWidgets('on an iPhone from .43 s on', (t) async {
    expect(await held(t, phone, 355), 'tap');
    expect(await held(t, phone, 397), 'tap');
    expect(await held(t, phone, 432), 'menu');
  });

  testWidgets('on an iPad from .36 s on, whichever way it is held', (t) async {
    for (final size in [pad, lying]) {
      expect(await held(t, size, 260), 'tap');
      expect(await held(t, size, 311), 'tap');
      expect(await held(t, size, 355), 'menu');
    }
  });

  testWidgets('a window made narrow on an iPad waits as an iPhone', (t) async {
    expect(await held(t, pad, 355), 'menu');
    expect(await held(t, const Size(375, 1194), 355), 'tap');
  });
}
