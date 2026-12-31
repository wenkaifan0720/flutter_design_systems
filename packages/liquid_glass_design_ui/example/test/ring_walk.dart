import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui_example/catalogue.dart';

import 'support/rings.dart';

/// On a desktop the keyboard's ring lies round a part: on every part of the gallery it is seen all the way round, neither cut off by what clips
/// the part nor covered by what lies beside it. The way round takes minutes, so each has a file of its own.
void testRings({bool dark = false, double text = 1}) {
  const window = Size(1440, 900);
  // Cut where three of the gallery's groups begin.
  const cuts = [null, 'navigation', 'pickers', 'display', null];
  for (var part = 0; part < cuts.length - 1; part++) {
    final from = cuts[part], until = cuts[part + 1];
    testWidgets(
      'every ring from ${from ?? 'the first'} to ${until ?? 'the last'} is whole, ${dark ? 'dark' : 'light'}, text x$text',
      (t) async {
        t.view
          ..physicalSize = window * 2
          ..devicePixelRatio = 2;
        t.platformDispatcher
          ..textScaleFactorTestValue = text
          ..platformBrightnessTestValue = dark
              ? Brightness.dark
              : Brightness.light;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearAllTestValues);
        await t.runAsync(loadGlass);
        await t.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF0088FF),
            builder: (context, _) => const Catalogue(),
          ),
        );
        await t.pump(const Duration(seconds: 1));
        final (:rings, :faults) = await walkRings(
          t,
          window: window,
          accent: dark ? const Color(0xFF0091FF) : const Color(0xFF0088FF),
          name: _part,
          // A badge and the dot of someone who is there lie over a part's corner, and over its ring. The gallery's words are in the test's
          // font, as wide as they are high, and a wheel's run into the next one's place.
          covered: const ['Badge', 'Avatar', 'Date wheels'],
          // Words to select have a selection, a time marks the part of it that is typed, and a tree's row the keys are on is chosen in
          // the accent, as AppKit's outline view's is.
          own: const ['Edit menu', 'Compact date picker', 'Tree'],
          from: from == null ? null : (stop) => _heads(from, stop),
          until: until == null ? null : (stop) => _heads(until, stop),
          // Its parts lie where they do in the light.
          once: dark,
        );
        expect(rings, greaterThan(dark ? 15 : 50));
        expect(faults, isEmpty);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      timeout: const Timeout(Duration(minutes: 9)),
    );
  }
}

// Whether a stop is the control beside the title of [group].
bool _heads(String group, Element stop) {
  final control = stop
      .findAncestorWidgetOfExactType<GlassSegmentedControl<bool>>();
  return control?.semanticLabel == 'What lies under $group';
}

// The part of the gallery a stop is in, and the package's widget round it.
String _part(Element stop) {
  String? part, widget;
  stop.visitAncestorElements((a) {
    final name = '${a.widget.runtimeType}';
    if (name.startsWith('Glass') && name != 'GlassScope') widget ??= name;
    if (a.widget.key case ValueKey<(String, String)>(
      value: ('part', final p),
    )) {
      part = p;
      return false;
    }
    return true;
  });
  return '$part, $widget';
}
