import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/catalogue.dart';

// The page of every part reaches a group by its address (#/parts/display), the last one too, as it does by its own links.
void main() {
  Future<ScrollPosition> open(WidgetTester t, Size size) async {
    t.view
      ..physicalSize = size * 2
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      await loadGlass();
      await (FontLoader('Plex')
            ..addFont(rootBundle.load('assets/IBMPlexSans-400.ttf'))
            ..addFont(rootBundle.load('assets/IBMPlexSans-600.ttf')))
          .load();
    });
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF0088FF),
        builder: (context, _) => const Catalogue(),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    return t.state<ScrollableState>(find.byType(Scrollable).first).position;
  }

  // As the browser tells the page of an address opened in a tab that shows it already: only what follows # changes.
  Future<void> address(WidgetTester t, String location) async {
    await t.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.navigation.name,
      SystemChannels.navigation.codec.encodeMethodCall(
        MethodCall('pushRouteInformation', {'location': location}),
      ),
      (_) {},
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
  }

  Finder heading(String title) => find.byWidgetPredicate(
    (w) => w is Text && w.data == title && w.style?.fontSize == 28,
  );

  // A group's heading just under the bar, or, where the page ends too soon for that, the page at its end with the heading in sight.
  void reached(WidgetTester t, ScrollPosition page, String title, Size size) {
    final top = t.getRect(heading(title)).top;
    if (page.pixels < page.maxScrollExtent) {
      expect(top, inInclusiveRange(64, 200), reason: title);
    } else {
      expect(top, inInclusiveRange(64, size.height - 120), reason: title);
    }
    expect(page.pixels, greaterThan(size.height), reason: title);
  }

  for (final (name, size) in [
    ('a phone', const Size(390, 844)),
    ('a desktop', const Size(1440, 900)),
  ]) {
    testWidgets(
      'on $name an address brings its group to just under the bar, the last one too',
      (t) async {
        final page = await open(t, size);
        expect(page.pixels, 0);
        await address(t, '/parts/display?light');
        reached(t, page, 'Display', size);
        await address(t, '/parts/input');
        reached(t, page, 'Finger, mouse and keys', size);
        // An address the page has no group for leaves it where it is.
        final at = page.pixels;
        await address(t, '/parts/nothing');
        expect(page.pixels, at);
      },
    );
  }

  testWidgets('its own link to the last group goes as far', (t) async {
    final page = await open(t, const Size(390, 844));
    await t.tap(
      find.descendant(
        of: find.byType(GlassLink),
        matching: find.text('Finger, mouse and keys'),
      ),
    );
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    reached(t, page, 'Finger, mouse and keys', const Size(390, 844));
  });
}
