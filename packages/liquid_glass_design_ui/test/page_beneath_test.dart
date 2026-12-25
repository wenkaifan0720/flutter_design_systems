import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

const _key = Key('card'), _frame = Duration(milliseconds: 8);

// The page of the film: colours and words over the whole width, scrolled 250 down under its bar.
class _Cards extends StatefulWidget {
  const _Cards({required this.dark, required this.style, required this.at});

  final bool dark;
  final GlassScrollEdgeStyle style;
  final double at;

  @override
  State<_Cards> createState() => _CardsState();
}

class _CardsState extends State<_Cards> {
  late final _page = ScrollController(initialScrollOffset: widget.at);

  static const _light = [
    Color(0xFFFE363B),
    Color(0xFFFE8D28),
    Color(0xFFFFCC00),
    Color(0xFF34C759),
    Color(0xFF0088FF),
    Color(0xFF6155F5),
  ];
  static const _night = [
    Color(0xFFFC3F42),
    Color(0xFFFF9230),
    Color(0xFFFFD600),
    Color(0xFF30D158),
    Color(0xFF0091FF),
    Color(0xFF6D7CFF),
  ];

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: widget.dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
    child: Stack(
      children: [
        SingleChildScrollView(
          controller: _page,
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 44),
          child: Column(
            children: [
              for (var i = 0; i < 6; i++) ...[
                SizedBox(
                  height: 160,
                  child: i != 2
                      ? null
                      : Center(
                          child: GlassSource(
                            key: _key,
                            shape: const GlassShape.rounded(24),
                            child: Container(
                              width: 250,
                              height: 150,
                              color: const Color(0xFF00C3D0),
                            ),
                          ),
                        ),
                ),
                SizedBox(
                  height: 160,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final color in widget.dark ? _night : _light)
                        Expanded(child: ColoredBox(color: color)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: GlassNavigationBar(
            controller: _page,
            scrollEdgeStyle: widget.style,
          ),
        ),
      ],
    ),
  );
}

// The page beneath one that grows out of a card, against SwiftUI's zoom on the iOS 27.2 simulator (an iPhone Air, 420 by 912, and an iPad).
void main() {
  SceneBinding.instance;
  late GlobalKey<NavigatorState> nav;
  setUp(() => nav = GlobalKey());

  Future<void> shown(
    WidgetTester t, {
    bool dark = false,
    GlassScrollEdgeStyle style = GlassScrollEdgeStyle.hard,
    Size size = const Size(420, 912),
    Widget? home,
  }) async {
    await ready(t, size: size);
    t.view.padding = FakeViewPadding(top: size.width > 600 ? 24 : 68);
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        navigatorKey: nav,
        brightness: dark ? Brightness.dark : Brightness.light,
        home: home ?? _Cards(dark: dark, style: style, at: 250),
      ),
    );
    await t.pump(const Duration(seconds: 1));
  }

  // The page that comes out of the card.
  GlassPageRoute<void> grown() => GlassPageRoute<void>(
    from: _key,
    builder: (context) => const ColoredBox(color: Color(0xFF00C3D0)),
  );

  // All there, then held low by a finger.
  Future<TestGesture> held(WidgetTester t) async {
    nav.currentState!.push(grown());
    await t.pumpAndSettle();
    final size = t.view.physicalSize,
        finger = await t.startGesture(Offset(size.width / 2, 500));
    for (var i = 0; i < 20; i++) {
      await finger.moveBy(const Offset(0, 11));
      await t.pump(_frame);
    }
    await t.pump(const Duration(seconds: 1));
    return finger;
  }

  // Where the band is on the screen.
  final edge = find.byWidgetPredicate((w) => '${w.runtimeType}' == '_Edge');

  // What Apple's shows round the side of the page beneath, 17.5 points in, with the page over it held low by a finger. Under a band that went
  // smaller with its page (6, 105) is the bare ground, and (24, 126) is veiled.
  for (final (name, dark, size, seen) in const [
    (
      'light',
      false,
      Size(420, 912),
      [
        (6, 75, [215, 204, 204]),
        (6, 105, [215, 196, 196]),
        (6, 118, [214, 194, 195]),
        (6, 126, [215, 215, 215]),
        (24, 126, [216, 48, 48]),
        (230, 112, [147, 202, 146]),
      ],
    ),
    (
      'dark',
      true,
      Size(420, 912),
      [
        (6, 75, [18, 8, 8]),
        (6, 105, [25, 9, 9]),
        (6, 118, [26, 9, 9]),
        (6, 126, [0, 0, 0]),
        (24, 126, [216, 54, 58]),
        (230, 112, [18, 73, 24]),
      ],
    ),
    (
      'an iPad',
      false,
      Size(834, 1210),
      [
        (6, 60, [214, 194, 194]),
        (6, 75, [216, 193, 194]),
        (6, 94, [215, 215, 215]),
        (14, 105, [215, 215, 215]),
        (20, 105, [216, 48, 48]),
        (230, 75, [215, 175, 120]),
        (230, 94, [214, 118, 31]),
      ],
    ),
  ]) {
    testWidgets('the band stays as wide as the screen: $name', (t) async {
      await shown(t, dark: dark, size: size);
      final finger = await held(t), now = await see(t);
      for (final (x, y, color) in seen) {
        final ours = now.colour(Offset(x + .5, y + .5));
        for (final (i, v) in color.indexed) {
          expect(ours[i], closeTo(v, 16), reason: '$x, $y: $ours for $color');
        }
      }
      // Across the page's side it runs on, in no step.
      final band = [
        for (var x = 0.5; x < 60; x++)
          now.at(Offset(x, size.width > 600 ? 60 : 105)),
      ];
      for (final (i, v) in band.indexed.skip(1)) {
        expect((v - band[i - 1]).abs(), lessThan(14), reason: '$i: $band');
      }
      await finger.up();
      await t.pumpAndSettle();
    });
  }

  // The card goes along with the page that comes out of it; its place is empty in every frame meanwhile, and the page moves in each.
  testWidgets('the card is not seen in its place as well', (t) async {
    await shown(t);
    nav.currentState!.push(
      GlassPageRoute<void>(
        from: _key,
        // Clear, so that the page beneath is seen through it.
        builder: (_) => const ColoredBox(color: Color(0x00000000)),
      ),
    );
    // Where its foot lies on its page, which what has grown out of it has left by then.
    Future<int> red() async {
      final place = t.getRect(find.byKey(_key));
      return (await see(t)).colour(place.bottomCenter - const Offset(0, 20))[0];
    }

    final way = <int>[];
    for (var i = 1; i <= 24; i++) {
      await t.pump(_frame);
      if (i >= 12 && i % 4 == 0) way.add(await red());
    }
    await t.pumpAndSettle();
    nav.currentState!.pop();
    for (var i = 1; i <= 8; i++) {
      await t.pump(_frame);
      if (i % 4 == 0) way.add(await red());
    }
    expect(way, everyElement(greaterThan(150)));
    await t.pumpAndSettle();
    expect(await red(), lessThan(20));
  });

  for (final style in GlassScrollEdgeStyle.values) {
    testWidgets('it stays there on the whole way: ${style.name}', (t) async {
      await shown(t, style: style);
      final was = t.getRect(edge), card = t.getRect(find.byKey(_key));
      expect(was.width, 420);
      void still() {
        final now = t.getRect(edge);
        expect((now.topLeft - was.topLeft).distance, lessThan(.01));
        expect((now.bottomRight - was.bottomRight).distance, lessThan(.01));
      }

      nav.currentState!.push(grown());
      for (var i = 0; i < 50; i++) {
        await t.pump(_frame);
        still();
      }
      // The page has gone 17.5 points in on each side.
      expect(
        t.getRect(find.byKey(_key)).width,
        closeTo(card.width * (1 - 35 / 420), .5),
      );
      await t.pumpAndSettle();
      nav.currentState!.pop();
      for (var i = 0; i < 40; i++) {
        await t.pump(_frame);
        still();
      }
      await t.pumpAndSettle();
      expect(t.getRect(find.byKey(_key)), card);
    });
  }

  testWidgets('so it does over a column with pages of its own', (t) async {
    await shown(
      t,
      home: Padding(
        padding: const EdgeInsets.only(left: 100),
        child: Navigator(
          onGenerateRoute: (_) => GlassPageRoute<void>(
            builder: (_) => const _Cards(
              dark: false,
              style: GlassScrollEdgeStyle.hard,
              at: 250,
            ),
          ),
        ),
      ),
    );
    final was = t.getRect(edge);
    expect(was.left, 100);
    nav.currentState!.push(grown());
    for (var i = 0; i < 30; i++) {
      await t.pump(_frame);
      expect((t.getRect(edge).topLeft - was.topLeft).distance, lessThan(.01));
    }
    expect(t.getRect(edge).width, closeTo(was.width, .01));
    await t.pumpAndSettle();
  });

  // Apple's: the page only darkens under a sheet, on an iPhone and an iPad, whether that is half or all of the height.
  testWidgets('under a sheet out of it the page keeps its size', (t) async {
    late StateSetter set;
    var open = false;
    await shown(
      t,
      home: StatefulBuilder(
        builder: (context, setState) {
          set = setState;
          return GlassSheet(
            open: open,
            onOpenChanged: (on) => setState(() => open = on),
            from: _key,
            semanticLabel: 'A sheet',
            content: (_) => const SizedBox(height: 300),
            child: const _Cards(
              dark: false,
              style: GlassScrollEdgeStyle.hard,
              at: 250,
            ),
          );
        },
      ),
    );
    final side = find.byType(SingleChildScrollView).first,
        page = t.getRect(side),
        was = t.getRect(edge.first);
    for (final on in [true, false]) {
      set(() => open = on);
      for (var i = 0; i < 60; i++) {
        await t.pump(_frame);
        expect((t.getRect(side), t.getRect(edge.first)), (page, was));
      }
      await t.pumpAndSettle();
    }
  });
}
