import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// A row on a colour or a picture of its own, first or last on a section's card, is cut to the card's round corners, as Apple's
// listRowBackground is (iPhone Air simulator, iOS 27.2).
void main() {
  SceneBinding.instance;
  const size = Size(402, 700),
      red = Color(0xFFFF0000),
      blue = Color(0xFF0000FF),
      page = [0, 0xFF, 0];

  Widget row(Color color, String name) => ColoredBox(
    key: ValueKey(name),
    color: color,
    child: GlassListRow(title: Text(name)),
  );

  Future<void> show(
    WidgetTester t,
    Widget section, {
    bool sliver = false,
    Brightness brightness = Brightness.light,
  }) => t.pumpWidget(
    RawPlatformScope(
      platform: TargetPlatform.iOS,
      child: stage(
        color: const Color(0xFF00FF00),
        size: size,
        brightness: brightness,
        Overlay.wrap(
          child: sliver
              ? CustomScrollView(slivers: [section])
              : SingleChildScrollView(child: section),
        ),
      ),
    ),
  );

  List<int> rgb(Color color) => [
    for (final c in [color.r, color.g, color.b]) (c * 255).round(),
  ];

  // The colours three points in from the four corners of [name]'s row: top left, top right, bottom left, bottom right.
  Future<List<List<int>>> corners(WidgetTester t, String name) async {
    final seen = await see(t), box = t.getRect(find.byKey(ValueKey(name)));
    final inner = box.deflate(3);
    return [
      seen.colour(inner.topLeft),
      seen.colour(inner.topRight),
      seen.colour(inner.bottomLeft),
      seen.colour(inner.bottomRight),
    ];
  }

  testWidgets('the first and the last are cut, one between them is not', (
    t,
  ) async {
    await ready(t, size: size);
    await show(
      t,
      GlassListSection(
        children: [row(red, 'One'), row(blue, 'Two'), row(red, 'Three')],
      ),
    );
    final r = rgb(red), b = rgb(blue);
    expect(await corners(t, 'One'), [page, page, r, r]);
    expect(await corners(t, 'Two'), [b, b, b, b]);
    expect(await corners(t, 'Three'), [r, r, page, page]);
  });

  testWidgets("a separator lets the row's colour through", (t) async {
    await ready(t, size: size);
    for (final (brightness, on) in [
      (Brightness.light, [232, 7, 7]),
      (Brightness.dark, [170, 42, 44]),
    ]) {
      await show(
        t,
        // On whole points.
        Padding(
          padding: const EdgeInsets.only(top: .5),
          child: GlassListSection(
            children: [row(red, 'One'), row(blue, 'Two')],
          ),
        ),
        brightness: brightness,
      );
      await t.pumpAndSettle();
      final seen = await see(t),
          box = t.getRect(find.byKey(const ValueKey('One')));
      final colour = seen.colour(Offset(box.center.dx, box.bottom - .5));
      for (var i = 0; i < 3; i++) {
        expect(
          colour[i],
          closeTo(on[i], 3),
          reason: '${brightness.name} $colour',
        );
      }
    }
  });

  testWidgets("so does a Mac's", (t) async {
    await ready(t, size: size);
    for (final (page, on) in [
      (const Color(0xFFFFFFFF), [243, 0, 0]),
      (const Color(0xFFECECEC), [235, 0, 0]),
    ]) {
      await t.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: size),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: GlassSizes.desktop(
              child: GlassHost(
                pageColor: page,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 40),
                    child: GlassListSection(
                      margin: EdgeInsets.zero,
                      children: [row(red, 'One'), row(blue, 'Two')],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final seen = await see(t),
          box = t.getRect(find.byKey(const ValueKey('One')));
      final colour = seen.colour(Offset(box.center.dx, box.bottom - .5));
      for (var i = 0; i < 3; i++) {
        expect(colour[i], closeTo(on[i], 2), reason: '$page $colour');
      }
    }
  });

  testWidgets('one alone is cut at all four', (t) async {
    await ready(t, size: size);
    await show(t, GlassListSection(children: [row(red, 'One')]));
    expect(await corners(t, 'One'), [page, page, page, page]);
  });

  testWidgets('so they are in a section that builds only what is seen', (
    t,
  ) async {
    await ready(t, size: size);
    await show(
      t,
      sliver: true,
      GlassSliverListSection<String>(
        items: const ['One', 'Two', 'Three'],
        itemBuilder: (_, name) => row(red, name),
      ),
    );
    final r = rgb(red);
    expect(await corners(t, 'One'), [page, page, r, r]);
    expect(await corners(t, 'Two'), [r, r, r, r]);
    expect(await corners(t, 'Three'), [r, r, page, page]);
  });

  testWidgets('and under a disclosure and on a row with actions', (t) async {
    await ready(t, size: size);
    await show(
      t,
      GlassListSection(
        children: [
          GlassSwipeRow(
            endActions: [
              GlassSwipeAction(
                icon: const SizedBox.square(dimension: 20),
                label: 'Flag',
                onPressed: () {},
              ),
            ],
            child: row(red, 'One'),
          ),
          GlassDisclosure(
            initiallyExpanded: true,
            title: const Text('More'),
            children: [row(blue, 'Two'), row(red, 'Three')],
          ),
        ],
      ),
    );
    await t.pumpAndSettle();
    final r = rgb(red), b = rgb(blue);
    expect(await corners(t, 'One'), [page, page, r, r]);
    expect(await corners(t, 'Two'), [b, b, b, b]);
    expect(await corners(t, 'Three'), [r, r, page, page]);
  });

  testWidgets(
    'a row put in after the last leaves that one square, and in its place',
    (t) async {
      await ready(t, size: size);
      Widget section(List<String> names) => GlassListSection(
        children: [
          for (final name in names)
            ColoredBox(
              key: ValueKey(name),
              color: red,
              child: const _Counted(),
            ),
        ],
      );
      await show(t, section(['One', 'Two']));
      final state = t.state(find.byType(_Counted).last);
      await show(t, section(['One', 'Two', 'Three']));
      await t.pumpAndSettle();
      final r = rgb(red);
      expect(t.state(find.byType(_Counted).at(1)), same(state));
      expect(await corners(t, 'Two'), [r, r, r, r]);
      expect(await corners(t, 'Three'), [r, r, page, page]);
    },
  );

  testWidgets("the list's own rows cost no cut", (t) async {
    await ready(t, size: size);
    await show(
      t,
      const GlassListSection(
        children: [
          GlassListRow(title: Text('One')),
          GlassListRow(title: Text('Two')),
        ],
      ),
    );
    expect(
      t.allRenderObjects.where((e) => '${e.runtimeType}' == '_RenderCut'),
      isEmpty,
    );
  });
}

class _Counted extends StatefulWidget {
  const _Counted();

  @override
  State<_Counted> createState() => _CountedState();
}

class _CountedState extends State<_Counted> {
  @override
  Widget build(BuildContext context) => const SizedBox(height: 60);
}
