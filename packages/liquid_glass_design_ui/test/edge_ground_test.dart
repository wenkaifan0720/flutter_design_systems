import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

const _grey = Color(0xFFF2F2F7), _black = Color(0xFF000000);

// A page under a phone's bar, scrolled: beside the bar's words and the field, 8 points in, lies nothing but the page.
Future<ScrollController> _open(
  WidgetTester t, {
  Widget Function(ScrollController scroll, double top)? page,
  bool search = true,
  bool stays = true,
  bool large = false,
  GlassScrollEdgeStyle? style,
  Color? color,
  Brightness brightness = Brightness.light,
  double scrolled = 200,
}) async {
  await ready(t, size: const Size(402, 874));
  final scroll = ScrollController();
  addTearDown(scroll.dispose);
  await t.pumpWidget(
    stage(
      MediaQuery(
        data: MediaQueryData(
          size: const Size(402, 874),
          padding: const EdgeInsets.only(top: 62),
          viewPadding: const EdgeInsets.only(top: 62),
          platformBrightness: brightness,
        ),
        child: GlassApp(
          debugShowCheckedModeBanner: false,
          brightness: brightness,
          home: GlassBarRoom(
            bar: GlassNavigationBar(
              title: const Text('People'),
              large: large,
              controller: scroll,
              search: search ? const GlassToolbarSearch() : null,
              searchStays: stays,
              scrollEdgeStyle: style,
              scrollEdgeColor: color,
            ),
            builder: (context, top) =>
                page?.call(scroll, top) ??
                GlassList(
                  controller: scroll,
                  padding: EdgeInsets.only(top: top),
                  children: [
                    GlassListSection(
                      children: [
                        for (var i = 0; i < 40; i++)
                          GlassListRow(
                            title: SizedBox(key: ValueKey(i), height: 20),
                          ),
                      ],
                    ),
                  ],
                ),
          ),
        ),
      ),
    ),
  );
  scroll.jumpTo(scrolled);
  await t.pumpAndSettle();
  return scroll;
}

Widget Function(ScrollController, double) _block(Color block, Color ground) =>
    (scroll, top) => ColoredBox(
      color: ground,
      child: ListView(
        controller: scroll,
        padding: EdgeInsets.only(top: top),
        children: [SizedBox(height: 3000, child: ColoredBox(color: block))],
      ),
    );

void main() {
  SceneBinding.instance;

  for (final large in [false, true]) {
    testWidgets(
      'with a search that stays the bar over a grouped list keeps its grey, '
      '${large ? 'large' : 'small'} title',
      (t) async {
        await _open(t, large: large, scrolled: large ? 300 : 200);
        final seen = await see(t);
        for (final y in [20.0, 60.0, 100.0, 114.0, 140.0, 165.0, 190.0]) {
          final [r, g, b] = seen.colour(Offset(4, y));
          expect(r, closeTo(242, 2), reason: 'at $y');
          expect(g, closeTo(242, 2), reason: 'at $y');
          expect(b, closeTo(247, 2), reason: 'at $y');
        }
      },
    );
  }

  testWidgets('without one it turns all but white, as on iOS', (t) async {
    await _open(t, search: false, stays: false);
    final seen = await see(t);
    expect(seen.at(const Offset(4, 60)), closeTo(253, 3));
    expect(seen.at(const Offset(4, 130)), closeTo(242, 1));
  });

  testWidgets('in dark mode it stays black with a search that stays', (
    t,
  ) async {
    await _open(t, brightness: Brightness.dark);
    final seen = await see(t);
    for (final y in [20.0, 60.0, 114.0, 140.0]) {
      expect(seen.at(Offset(4, y)), closeTo(0, 4), reason: 'at $y');
    }
  });

  // iOS 27.2 over a black page on white and on grey, and a white one on black.
  testWidgets('the veil is whole down to the field and gone under it', (
    t,
  ) async {
    for (final (block, ground, brightness, want) in [
      (
        _black,
        const Color(0xFFFFFFFF),
        Brightness.light,
        const [127.0, 127.0, 125.0, 102.0, 74.0, 43.0, 17.0, 0.0],
      ),
      (
        _black,
        _grey,
        Brightness.light,
        const [121.0, 121.0, 119.0, 97.0, 71.0, 42.0, 17.0, 0.0],
      ),
      (
        const Color(0xFFFFFFFF),
        _black,
        Brightness.dark,
        const [102.0, 102.0, 104.0, 132.0, 165.0, 204.0, 235.0, 255.0],
      ),
    ]) {
      await _open(t, page: _block(block, ground), brightness: brightness);
      final seen = await see(t);
      for (final (i, y) in const [
        20.0,
        60.0,
        116.0,
        132.0,
        140.0,
        148.0,
        156.0,
        172.0,
      ].indexed) {
        expect(
          seen.at(Offset(6, y)),
          closeTo(want[i], 7),
          reason: '$ground at $y',
        );
      }
    }
  });

  testWidgets('a page that changes its colour changes the veil with it', (
    t,
  ) async {
    final ground = ValueNotifier(_grey);
    addTearDown(ground.dispose);
    await _open(
      t,
      page: (scroll, top) => ValueListenableBuilder(
        valueListenable: ground,
        builder: (context, color, _) => _block(_black, color)(scroll, top),
      ),
    );
    expect((await see(t)).colour(const Offset(6, 60))[0], closeTo(121, 4));
    ground.value = const Color(0xFFFF0000);
    await t.pumpAndSettle();
    final [r, g, _] = (await see(t)).colour(const Offset(6, 60));
    expect(r, closeTo(127, 4));
    expect(g, closeTo(0, 2));
  });

  testWidgets('what an app gives stays', (t) async {
    await _open(t, style: GlassScrollEdgeStyle.hard);
    expect((await see(t)).at(const Offset(4, 60)), closeTo(252, 4));
    await t.pumpWidget(const SizedBox());
    await _open(t, page: _block(_black, _grey), color: const Color(0xFFFF0000));
    final [r, g, _] = (await see(t)).colour(const Offset(6, 60));
    expect(r, closeTo(127, 4));
    expect(g, closeTo(0, 2));
  });

  testWidgets('an open search veils the page under the status bar alone', (
    t,
  ) async {
    for (final stays in [true, false]) {
      await t.pumpWidget(const SizedBox());
      await _open(
        t,
        page: _block(_black, const Color(0xFFFFFFFF)),
        stays: stays,
        // One that doesn't stay is out at the page's top.
        scrolled: stays ? 200 : 0,
      );
      await t.tap(find.byType(EditableText));
      await t.pumpAndSettle();
      final scroll = t.widget<ListView>(find.byType(ListView)).controller!;
      scroll.jumpTo(400);
      await t.pumpAndSettle();
      final seen = await see(t);
      expect(seen.at(const Offset(6, 6)), closeTo(96, 8));
      expect(seen.at(const Offset(6, 36)), closeTo(57, 9));
      for (final y in [62.0, 84.0, 110.0, 150.0]) {
        expect(seen.at(Offset(6, y)), closeTo(0, 2), reason: 'at $y');
      }
    }
  });
}
