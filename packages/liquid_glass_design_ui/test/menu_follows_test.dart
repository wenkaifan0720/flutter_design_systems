import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// Captured on an iPhone 17 Pro of iOS 27.2: a page that scrolls while a menu folds back takes the glass along, into the button where that is by
// then. So each picture is that of a page at rest, as far up as the page has gone.
void main() {
  SceneBinding.instance;
  const size = Size(400, 600), step = 5.0;
  const sign = SizedBox(
    width: 26,
    height: 18,
    child: ColoredBox(color: Color(0xFFE02020)),
  );
  final items = [
    for (final by in ['Name', 'Date', 'Size'])
      GlassMenuItem(label: by, onPressed: () {}),
  ];
  const round = SizedBox.square(dimension: 44, child: Center(child: sign));
  Widget asks(Widget Function(VoidCallback open) of) => Builder(
    builder: (context) =>
        of(() => showGlassMenu(context, semanticLabel: 'Sort', items: items)),
  );

  Future<void> page(
    WidgetTester t,
    Widget button,
    ScrollController scroll,
  ) async {
    await ready(t, size: size);
    await t.pumpWidget(
      RawPlatformScope(
        platform: TargetPlatform.iOS,
        child: GlassApp(
          debugShowCheckedModeBanner: false,
          home: ColoredBox(
            color: const Color(0xFFF2F2F7),
            child: Builder(
              builder: (context) => ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false),
                child: ListView(
                  controller: scroll,
                  padding: const EdgeInsets.only(top: 240, bottom: 1200),
                  children: [Center(child: button)],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // How many points of [a] look other than those of [b], which lie [by] further down.
  int apart(Seen a, Seen b, int by) {
    var n = 0;
    final x = a.rgba, y = b.rgba;
    for (var i = 0; i + by * a.width * 4 < y.length; i++) {
      if ((x[i] - y[i + by * a.width * 4]).abs() > 24) n++;
    }
    return n;
  }

  final popover = ValueNotifier(false);
  tearDownAll(popover.dispose);
  final pops = ValueListenableBuilder(
    valueListenable: popover,
    builder: (context, open, _) => GlassPopover(
      open: open,
      onOpenChanged: (open) => popover.value = open,
      content: (_) => const SizedBox(width: 160, height: 80),
      child: GlassButton.round(
        semanticLabel: 'Sort',
        onPressed: () => popover.value = true,
        icon: sign,
      ),
    ),
  );
  for (final (name, button) in <(String, Widget)>[
    (
      'a GlassMenu',
      GlassMenu(items: items, semanticLabel: 'Sort', child: round),
    ),
    (
      'a GlassMenu without glass',
      GlassMenu.internal(
        items: items,
        semanticLabel: 'Sort',
        glass: false,
        child: sign,
      ),
    ),
    (
      'what showGlassMenu opened from glass',
      asks(
        (open) => GlassButton.round(
          semanticLabel: 'Sort',
          onPressed: open,
          icon: sign,
        ),
      ),
    ),
    (
      'what showGlassMenu opened from a plain button',
      asks(
        (open) => GlassButton.plain(
          semanticLabel: 'Sort',
          onPressed: open,
          icon: sign,
        ),
      ),
    ),
    ('a GlassPopover', pops),
    (
      'a GlassPopover out of the glass of a bar',
      GlassNavigationBar(title: const Text('Files'), trailing: [pops]),
    ),
  ]) {
    testWidgets('$name goes back into a button that the page takes along', (
      t,
    ) async {
      final films = <List<Seen>>[];
      for (final by in [0.0, step]) {
        final scroll = ScrollController();
        addTearDown(scroll.dispose);
        await t.pumpWidget(const SizedBox());
        await page(t, button, scroll);
        await t.tap(find.bySemanticsLabel('Sort'));
        await t.pumpAndSettle();
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        films.add([
          for (var i = 0; i < 20; i++)
            await () {
              scroll.jumpTo(by * (i + 1));
              return see(t);
            }(),
        ]);
      }
      var most = 0;
      final all = <int>[];
      for (var i = 0; i < 20; i++) {
        final n = apart(
          films.last[i],
          films.first[i],
          (step * (i + 1)).round(),
        );
        all.add(n);
        most = math.max(most, n);
      }
      expect(most, lessThan(40), reason: 'in each picture: $all');
    });
  }
}
