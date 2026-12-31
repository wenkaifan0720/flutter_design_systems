import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// With a Mac's sizes the system's blue is a Mac's own, 0, 122, 255 in light and dark mode: what AppKit and SwiftUI draw a progress bar, a
// slider's line, a switch and a chosen box in on macOS 27.3, the last three within 6 of 255 of it.
void main() {
  SceneBinding.instance;
  const mac = Color(0xFF007AFF), white = Color(0xFFFFFFFF);
  const own = GlassAccent(
    light: Color(0xFFB03060),
    dark: Color(0xFFE05080),
    highContrastLight: Color(0xFF902050),
    highContrastDark: Color(0xFFF080A0),
  );

  Widget page(
    Widget child, {
    bool desk = true,
    bool dark = false,
    bool contrast = false,
    GlassAccent? accent,
  }) => MediaQuery(
    data: MediaQueryData(
      size: const Size(800, 600),
      platformBrightness: dark ? Brightness.dark : Brightness.light,
      highContrast: contrast,
    ),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        accent: accent,
        child: ColoredBox(
          color: dark ? const Color(0xFF000000) : white,
          child: desk
              ? GlassSizes.desktop(child: child)
              : GlassSizes.touch(child: child),
        ),
      ),
    ),
  );

  testWidgets("the page's accent, for every part and for an app that asks", (
    t,
  ) async {
    late Color accent;
    final ask = Builder(
      builder: (context) {
        accent = GlassScope.accentOf(context);
        return const SizedBox();
      },
    );
    for (final (desk, dark, contrast, given, want) in [
      (true, false, false, null, mac),
      (true, true, false, null, mac),
      (true, false, true, null, const Color(0xFF1E6EF4)),
      (true, true, true, null, const Color(0xFF5CB8FF)),
      (true, true, false, GlassAccent.blue, mac),
      (false, false, false, null, const Color(0xFF0088FF)),
      (false, true, false, null, const Color(0xFF0091FF)),
      (true, false, false, own, own.light),
      (true, true, false, own, own.dark),
    ]) {
      await t.pumpWidget(
        page(ask, desk: desk, dark: dark, contrast: contrast, accent: given),
      );
      expect(accent, want, reason: '$desk $dark $contrast $given');
    }
  });

  testWidgets('a switch, a slider, a box and a progress bar are in it', (
    t,
  ) async {
    await ready(t, size: const Size(800, 600));
    for (final dark in [false, true]) {
      await t.pumpWidget(
        page(
          dark: dark,
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 20,
              children: [
                GlassSwitch(value: true, onChanged: (_) {}),
                SizedBox(
                  width: 200,
                  child: GlassSlider(value: .6, onChanged: (_) {}),
                ),
                GlassCheckbox(value: true, onChanged: (_) {}),
                const SizedBox(width: 200, child: GlassProgressBar(value: .6)),
              ],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final seen = await see(t);
      for (final part in [
        GlassSwitch,
        GlassSlider,
        GlassCheckbox,
        GlassProgressBar,
      ]) {
        final box = t.getRect(find.byType(part));
        final found = {
          for (var x = box.left + .5; x < box.right; x++)
            for (var y = box.top + .5; y < box.bottom; y++)
              seen.colour(Offset(x, y)).join(', '),
        };
        expect(found, contains('0, 122, 255'), reason: '$part, dark $dark');
        expect(
          found.intersection({'0, 136, 255', '0, 145, 255'}),
          isEmpty,
          reason: '$part, dark $dark',
        );
      }
    }
  });

  testWidgets('a calendar, which a Mac has as a phone does but smaller, too', (
    t,
  ) async {
    await ready(t, size: const Size(800, 600));
    await t.pumpWidget(
      page(
        Center(
          child: SizedBox(
            width: 260,
            child: GlassCalendar(
              value: DateTime(2026, 12, 31),
              currentDate: DateTime(2026, 12, 31),
              onChanged: (_) {},
              firstDate: DateTime(2026),
              lastDate: DateTime(2027),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final day = t.getRect(find.text('31')), seen = await see(t);
    expect(seen.colour(day.topCenter - const Offset(0, 2)), [0, 122, 255]);
  });

  testWidgets("a link is in the blue of a Mac's links", (t) async {
    for (final (desk, dark, given, want) in [
      (true, false, null, const Color(0xFF0068DA)),
      (true, true, null, const Color(0xFF419CFF)),
      (false, false, null, const Color(0xFF0088FF)),
      (true, true, own, own.dark),
    ]) {
      await t.pumpWidget(
        page(
          desk: desk,
          dark: dark,
          accent: given,
          Center(
            child: GlassLink(
              onPressed: () {},
              child: const Text('Trail notes'),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final ink = t.renderObject<RenderParagraph>(find.text('Trail notes'));
      expect(ink.text.style!.color, want, reason: '$desk $dark $given');
    }
  });

  testWidgets(
    'words in it are lighter on dark glass, and as they are elsewhere',
    (t) async {
      late Color onGlass, onPage;
      Widget ask(ValueSetter<Color> tell) => Builder(
        builder: (context) {
          tell(GlassScope.accentWordsOf(context));
          return const SizedBox.square(dimension: 20);
        },
      );
      for (final (desk, dark, given, glass, plain) in [
        (true, false, null, mac, mac),
        (true, true, null, const Color(0xFF419CFF), mac),
        (false, true, null, const Color(0xFF0091FF), const Color(0xFF0091FF)),
        (true, true, own, own.dark, own.dark),
      ]) {
        await t.pumpWidget(
          page(
            desk: desk,
            dark: dark,
            accent: given,
            Column(
              children: [
                ask((c) => onPage = c),
                Glass(child: ask((c) => onGlass = c)),
                GlassTabBar.strip(
                  tabs: const [
                    GlassTab(label: 'Day'),
                    GlassTab(label: 'Week'),
                  ],
                  index: 0,
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        );
        await t.pumpAndSettle();
        final why = '$desk $dark $given';
        expect((onGlass, onPage), (glass, plain), reason: why);
        final chosen = t
            .renderObjectList<RenderParagraph>(find.text('Day'))
            .map((p) => p.text.style!.color);
        expect(chosen, contains(glass), reason: why);
      }
    },
  );

  testWidgets('a blue read where the sizes are others is the accent as well', (
    t,
  ) async {
    // As an app does that reads it over a part with a Mac's sizes. Off, the page's accent leaves a button its plain grey, and any other
    // colour a grey as dark as itself.
    await ready(t, size: const Size(800, 600));
    Future<List<int>> off(Color tint) async {
      await t.pumpWidget(
        page(
          Center(
            child: GlassButton(
              onPressed: null,
              tint: tint,
              child: const Text('Send'),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final box = t.getRect(find.byType(GlassButton));
      return (await see(t)).colour(box.centerLeft + const Offset(8, 0));
    }

    final accent = await off(mac);
    expect(await off(const Color(0xFF0088FF)), accent);
    expect(await off(const Color(0xFF103060)), isNot(accent));
  });
}
