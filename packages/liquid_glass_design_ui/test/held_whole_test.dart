import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/lens.dart' show LensMotion, LensPane;

import 'scene.dart';

// The lens on a held tab is larger than its bar, as Apple's is, and nothing cuts it: not the bar, nor what the bar lies in.
void main() {
  SceneBinding.instance;
  const names = ['Now', 'Map', 'All', 'You'];
  Widget sign = const SizedBox.square(
    dimension: 20,
    child: ColoredBox(color: Color(0xFF606060)),
  );

  final page = ScrollController();
  tearDownAll(page.dispose);

  // The place chosen at first.
  var first = 0;
  Widget chosen(Widget Function(int index, ValueChanged<int> choose) bar) {
    var index = first;
    return StatefulBuilder(
      key: UniqueKey(),
      builder: (context, set) => bar(index, (i) => set(() => index = i)),
    );
  }

  List<GlassTab> tabs(int n, {bool signs = true}) => [
    for (var i = 0; i < n; i++)
      GlassTab(label: i < 4 ? names[i] : 'Tab $i', icon: signs ? sign : null),
  ];

  Widget foot({
    GlassSearchTab? search,
    bool accessory = false,
    bool shrinks = false,
  }) => SizedBox(
    width: 402,
    child: chosen(
      (index, choose) => GlassTabBar(
        tabs: tabs(4),
        index: index,
        onChanged: choose,
        search: search,
        accessory: accessory
            ? const Center(
                child: SizedBox(
                  width: 200,
                  height: 20,
                  child: ColoredBox(color: Color(0xFFB04040)),
                ),
              )
            : null,
        controller: shrinks ? page : null,
        shrinksOnScroll: shrinks,
      ),
    ),
  );
  Widget strip({int n = 4, double? width}) => SizedBox(
    width: width,
    child: chosen(
      (index, choose) => GlassTabBar.strip(
        tabs: tabs(n, signs: false),
        index: index,
        onChanged: choose,
      ),
    ),
  );
  Widget segments({bool tabs = false}) => chosen(
    (index, choose) => GlassSegmentedControl<int>(
      value: index,
      onChanged: choose,
      tabs: tabs,
      children: {for (var i = 0; i < 3; i++) i: Text(names[i])},
    ),
  );

  final forms = <String, Widget Function()>{
    'plain': foot,
    'shrinks': () => foot(shrinks: true),
    'accessory': () => foot(accessory: true),
    'search': () => foot(search: const GlassSearchTab()),
    'field': () => foot(search: const GlassSearchTab.field()),
    'all': () =>
        foot(search: const GlassSearchTab(), accessory: true, shrinks: true),
    'all, field': () => foot(
      search: const GlassSearchTab.field(),
      accessory: true,
      shrinks: true,
    ),
    'strip': strip,
    'strip with pages': () => strip(n: 9, width: 380),
    'rail': () => SizedBox(
      height: 420,
      child: chosen(
        (index, choose) =>
            GlassTabBar.rail(tabs: tabs(4), index: index, onChanged: choose),
      ),
    ),
    'segments': () => SizedBox(width: 300, child: segments()),
    'page switch': () => SizedBox(width: 370, child: segments(tabs: true)),
    'segments on a card': () =>
        SizedBox(width: 370, child: GlassCard(child: segments())),
    'segments on a sheet': () => Overlay.wrap(
      child: GlassSheet(
        open: true,
        onOpenChanged: (_) {},
        heights: const [.5],
        content: (context) => Padding(
          padding: const EdgeInsets.all(16),
          child: Align(alignment: Alignment.topCenter, child: segments()),
        ),
        child: const SizedBox.expand(),
      ),
    ),
    'segments in a list': () => SizedBox(
      width: 402,
      height: 200,
      child: GlassList(
        children: [
          GlassListSection(children: [GlassListRow(title: segments())]),
        ],
      ),
    ),
    'segments in a bar': () => SizedBox(
      width: 402,
      child: GlassNavigationBar(title: SizedBox(width: 260, child: segments())),
    ),
  };

  LensMotion lens(WidgetTester t) =>
      t.widget<LensPane>(find.byType(LensPane).first).motion;

  Offset place(WidgetTester t, int i) {
    final row = t.getRect(find.byType(LensPane).first), room = lens(t).room!;
    return row.topLeft +
        (room.axis == Axis.vertical
            ? Offset(row.width / 2, room.middle(i))
            : Offset(room.middle(i), row.height / 2));
  }

  // On the screen, as large as a held bar shows it.
  Rect outline(WidgetTester t, {double round = 0}) => MatrixUtils.transformRect(
    t.renderObject(find.byType(LensPane).first).getTransformTo(null),
    lens(t).outline.outerRect.inflate(round),
  );

  // What is left of the lens by all it lies in: the bar, its glass, a card, a list, the page.
  Rect cut(WidgetTester t) {
    var left = Rect.largest;
    RenderObject child = t.renderObject(find.byType(LensPane).first);
    for (var up = child.parent; up != null; child = up, up = up.parent) {
      final clip = up.describeApproximatePaintClip(child);
      if (clip == null || up is RenderView) continue;
      left = left.intersect(
        MatrixUtils.transformRect(up.getTransformTo(null), clip),
      );
    }
    return left;
  }

  // Half a second later the lens has risen and rests. How it rises isn't asked here, so three of a screen's frames go by at a time.
  Future<Seen> risen(WidgetTester t, [Size? corner]) async {
    const frame = Duration(microseconds: 16667);
    await pass(t, frame);
    for (var i = 0; i < 9; i++) {
      await pass(t, frame * 3);
    }
    return see(t, frame, corner);
  }

  for (final MapEntry(key: name, value: form) in forms.entries) {
    final segments = name.startsWith('segments') || name == 'page switch';
    final places = name == 'strip with pages'
        ? [0, 4, 8]
        : segments
        ? [0, 1, 2]
        : [0, 1, name == 'search' || name == 'all' ? 4 : 3];
    // The window is no higher than it needs: drawing it takes most of the time.
    final high = switch (name) {
      'rail' || 'segments on a sheet' => 480.0,
      'segments in a list' || 'accessory' || 'all' || 'all, field' => 260.0,
      _ => 160.0,
    };
    testWidgets(
      '$name: held, the lens is larger than what it lies on and whole',
      (t) async {
        for (final way in TextDirection.values) {
          for (final i in places) {
            await ready(t, size: Size(440, high));
            first = i;
            await t.pumpWidget(stage(form(), way: way));
            await t.pumpAndSettle();
            final rest = await see(t),
                finger = await t.startGesture(place(t, i));
            final held = await risen(t);
            final lies = t.getRect(find.byType(LensPane).first),
                up = outline(t);
            final why = '${way.name}, place $i';
            if (lens(t).room!.axis == Axis.vertical) {
              expect(up.left, lessThan(lies.left), reason: why);
              expect(up.right, greaterThan(lies.right), reason: why);
            } else {
              expect(up.top, lessThan(lies.top), reason: why);
              expect(up.bottom, greaterThan(lies.bottom), reason: why);
            }
            // A bar's shadow too; on a card it ends with the card.
            final all = up.inflate(segments ? 1 : 8);
            expect(cut(t).expandToInclude(all), cut(t), reason: why);
            final seen = held.changed(rest, by: 2);
            expect(seen.expandToInclude(up.deflate(1)), seen, reason: why);
            await finger.up();
            await t.pumpAndSettle();
          }
        }
      },
    );
  }

  testWidgets(
    'the held tab of a bar that can shrink looks as one of a bar that can\'t, in every style, light and dark',
    (t) async {
      await ready(t, size: const Size(440, 160));
      for (final style in [
        GlassStyle.standard,
        GlassStyle.ice,
        GlassStyle.soapBubble,
      ]) {
        for (final brightness in Brightness.values) {
          for (final i in [0, 1, 3]) {
            Future<Seen> held(Widget Function() form) async {
              first = i;
              await t.pumpWidget(
                stage(form(), style: style, brightness: brightness),
              );
              await t.pumpAndSettle();
              final finger = await t.startGesture(place(t, i));
              final seen = await risen(t);
              await finger.up();
              await t.pumpAndSettle();
              return seen;
            }

            final plain = await held(foot);
            expect(
              (await held(() => foot(shrinks: true))).changed(plain, by: 1),
              Rect.zero,
              reason: '$style, ${brightness.name}, place $i',
            );
          }
        }
      }
    },
  );

  for (final desk in [false, true]) {
    testWidgets(
      'a bar that folds under a finger keeps its tabs within the glass and their lens whole, with ${desk ? "a Mac's" : "a phone's"} sizes',
      (t) async {
        await ready(t);
        first = 1;
        final bar = foot(shrinks: true);
        await t.pumpWidget(
          stage(
            Stack(
              alignment: Alignment.bottomCenter,
              children: [
                ListView(
                  controller: page,
                  children: const [SizedBox(height: 4000)],
                ),
                desk
                    ? GlassSizes.desktop(child: bar)
                    : GlassSizes.touch(child: bar),
              ],
            ),
          ),
        );
        await t.pumpAndSettle();
        final tabs = find
            .ancestor(
              of: find.byType(LensPane),
              matching: find.bySubtype<ClipPath>(),
            )
            .first;

        // Held as it folds: nothing of the lens is cut, and no other tab stands outside the glass.
        final finger = await t.startGesture(place(t, 1));
        await risen(t);
        expect(cut(t), Rect.largest);
        Future<void> folds({required bool held}) async {
          page.jumpTo(300);
          for (var i = 0; i < 16; i++) {
            await t.pump(const Duration(microseconds: 16667));
            final glass = t.getRect(tabs);
            expect(
              cut(t),
              rectMoreOrLessEquals(
                held ? glass.expandToInclude(outline(t, round: 16)) : glass,
                epsilon: .5,
              ),
              reason: 'frame $i, ${held ? 'held' : 'at rest'}',
            );
          }
        }

        await folds(held: true);
        await finger.up();
        page.jumpTo(0);
        await t.pumpAndSettle();
        expect(cut(t), Rect.largest);
        // At rest the glass alone cuts, from the first frame on.
        await folds(held: false);
        page.jumpTo(0);
        await t.pumpAndSettle();
      },
    );
  }

  // Apple's (a TabView with a badge of 3 on iOS 27.2, held and slid over): the sign and the name grow, the badge keeps its place on the bar
  // and is .91 as large under the lens as beside it. Where the rim passes over it, Apple's is bent; ours stays whole.
  testWidgets(
    'the badge of a held tab is a whole circle in its place, also while the glass passes over it, in every style, light and dark, both ways',
    (t) async {
      await ready(t, size: const Size(440, 160));
      for (final (name, style) in [
        ('default', GlassStyle.standard),
        ('ice', GlassStyle.ice),
        ('soap bubble', GlassStyle.soapBubble),
      ]) {
        for (final brightness in Brightness.values) {
          for (final way in TextDirection.values) {
            await t.pumpWidget(
              stage(
                SizedBox(
                  width: 402,
                  child: GlassTabBar(
                    index: 1,
                    onChanged: (_) {},
                    tabs: [
                      GlassTab(
                        label: names[0],
                        icon: const GlassBadge.dot(
                          place: GlassBadgePlace.icon,
                          child: SizedBox.square(dimension: 24),
                        ),
                      ),
                      ...tabs(4).skip(1),
                    ],
                  ),
                ),
                style: style,
                brightness: brightness,
                way: way,
              ),
            );
            await t.pumpAndSettle();
            // The box round all that is red, and how much of it is.
            (Rect, double) red(Seen seen, Rect near) {
              var box = Rect.zero, n = 0;
              for (var y = near.top.floor(); y < near.bottom; y++) {
                for (var x = near.left.floor(); x < near.right; x++) {
                  final [r, g, b] = seen.colour(Offset(x + .5, y + .5));
                  if (r < 170 || r - g < 60 || r - b < 60) continue;
                  final here = Rect.fromLTWH(x + 0.0, y + 0.0, 1, 1);
                  box = n++ == 0 ? here : box.expandToInclude(here);
                }
              }
              return (box, n / (box.width * box.height));
            }

            final why = '$name, ${brightness.name}, ${way.name}';
            // Beside the sign, over the middle of the place; the colours along a soap bubble's rim lie further off.
            final by = way == TextDirection.ltr ? 1 : -1,
                near = Rect.fromCenter(
                  center: place(t, 0) + Offset(18.0 * by, -14),
                  width: 40,
                  height: 30,
                );
            // Where that is, and what the blur there takes from beside it.
            const frame = Duration(microseconds: 16667);
            final corner = Size(near.right + 60, 160);
            final (rest, _) = red(await see(t, frame, corner), near);
            expect(rest.width, inInclusiveRange(17, 20), reason: why);
            final finger = await t.startGesture(place(t, 0));
            final (held, full) = red(await risen(t, corner), near);
            // A held bar is a little larger, and all that is on it.
            for (final side in [held.width, held.height]) {
              expect(side, inInclusiveRange(15, 19), reason: '$why: $held');
            }
            // A circle fills .785 of its box.
            expect(full, inInclusiveRange(.68, .88), reason: '$why: $held');
            expect(
              held.center.dx,
              moreOrLessEquals(rest.center.dx, epsilon: 9),
              reason: why,
            );
            // The rim of the glass passes over it: it stays the same whole circle.
            for (final x in [.3, .45, .6, .75, .9]) {
              await finger.moveTo(Offset.lerp(place(t, 0), place(t, 1), x)!);
              final (passed, full) = red(await seeLast(t, 14, corner), near);
              final which = '$why at $x: $passed, $full';
              for (final side in [passed.width, passed.height]) {
                expect(side, inInclusiveRange(15, 20), reason: which);
              }
              expect(full, inInclusiveRange(.68, .88), reason: which);
            }
            await finger.up();
            await t.pumpAndSettle();
          }
        }
      }
    },
  );
}
