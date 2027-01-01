import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// One part's own settings for its glass (GlassSettings): its style, its tint amount, or no glass at all, without a page of its own.
void main() {
  SceneBinding.instance;

  const pane = Glass(child: SizedBox(width: 160, height: 64));
  // Where the two panes of [two] lie, with their rims.
  const left = Rect.fromLTRB(28, 196, 212, 284),
      right = Rect.fromLTRB(228, 196, 412, 284);

  // Two panes side by side over upright stripes, on a page as given.
  Widget two({
    Widget first = pane,
    Widget second = pane,
    GlassStyle? style,
    double? amount,
    bool? dense,
    Brightness brightness = Brightness.light,
  }) => stage(
    GlassScope(
      tintAmount: amount,
      child: Stack(
        children: [
          const Positioned.fill(child: _Stripes()),
          Positioned(left: 40, top: 208, child: first),
          Positioned(left: 240, top: 208, child: second),
        ],
      ),
    ),
    style: style,
    dense: dense,
    brightness: brightness,
  );

  Future<Seen> shot(WidgetTester t, Widget page) async {
    await t.pumpWidget(page);
    await t.pumpAndSettle();
    return see(t);
  }

  testWidgets('settings that set nothing change nothing, to the pixel', (
    t,
  ) async {
    await ready(t);
    for (final brightness in Brightness.values) {
      for (final style in [GlassStyle.standard, GlassStyle.ice]) {
        final without = await shot(
          t,
          two(style: style, brightness: brightness),
        );
        final within = await shot(
          t,
          two(
            first: const GlassSettings(child: pane),
            second: const GlassSettings(child: pane),
            style: style,
            brightness: brightness,
          ),
        );
        expect(
          within.changed(without, by: 0),
          Rect.zero,
          reason: '${brightness.name} $style',
        );
      }
    }
  });

  testWidgets(
    'glass in a style of its own is as on a page of that style, and the glass beside it is as before',
    (t) async {
      await ready(t);
      for (final brightness in Brightness.values) {
        final reason = brightness.name;
        final standard = await shot(t, two(brightness: brightness)),
            icy = await shot(
              t,
              two(style: GlassStyle.ice, brightness: brightness),
            ),
            mixed = await shot(
              t,
              two(
                second: const GlassSettings(style: GlassStyle.ice, child: pane),
                brightness: brightness,
              ),
            );
        expect(_apart(icy, standard, right), greaterThan(10), reason: reason);
        expect(_apart(mixed, icy, right), lessThanOrEqualTo(2), reason: reason);
        expect(
          _apart(mixed, standard, left),
          lessThanOrEqualTo(2),
          reason: reason,
        );
      }
    },
  );

  testWidgets(
    'glass with a tint amount of its own is as on a page of that amount, and the glass beside it is as before',
    (t) async {
      await ready(t);
      final standard = await shot(t, two()),
          tinted = await shot(t, two(amount: 1)),
          mixed = await shot(
            t,
            two(second: const GlassSettings(tintAmount: 1, child: pane)),
          );
      expect(_apart(tinted, standard, right), greaterThan(4));
      expect(_apart(mixed, tinted, right), lessThanOrEqualTo(2));
      expect(_apart(mixed, standard, left), lessThanOrEqualTo(2));
    },
  );

  testWidgets(
    'the inner settings go first, what they leave is as around them, and a page that sets its own amount goes first inside it',
    (t) async {
      await ready(t);
      final nested = await shot(
            t,
            two(
              second: const GlassSettings(
                style: GlassStyle.ice,
                tintAmount: 1,
                child: GlassSettings(tintAmount: -1, child: pane),
              ),
            ),
          ),
          own = await shot(t, two(style: GlassStyle.ice, amount: -1));
      expect(_apart(nested, own, right), lessThanOrEqualTo(2));

      Widget page(Widget Function(Widget child) around, {double? amount}) =>
          stage(
            around(
              GlassScope(
                tintAmount: amount,
                child: const Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(child: _Stripes()),
                    pane,
                  ],
                ),
              ),
            ),
          );
      Widget settings(Widget child) =>
          GlassSettings(tintAmount: -1, child: child);
      Widget none(Widget child) => child;
      expect(
        (await shot(
          t,
          page(settings, amount: 1),
        )).changed(await shot(t, page(none, amount: 1)), by: 0),
        Rect.zero,
        reason: "the page's own amount",
      );
      expect(
        _apart(
          await shot(t, page(settings)),
          await shot(t, page(none, amount: -1)),
          const Rect.fromLTRB(128, 196, 312, 284),
        ),
        lessThanOrEqualTo(2),
        reason: 'a page that sets none',
      );
    },
  );

  testWidgets(
    'a part that is not glass has the colours of glass with Reduce Transparency, and nothing of the page shows through it',
    (t) async {
      await ready(t);
      for (final brightness in Brightness.values) {
        final reason = brightness.name;
        final standard = await shot(t, two(brightness: brightness)),
            bare = await shot(
              t,
              two(
                second: const GlassSettings(glass: false, child: pane),
                brightness: brightness,
              ),
            ),
            dense = await shot(t, two(dense: true, brightness: brightness));
        final (:spread, :mean) = _row(bare, const Offset(320, 240));
        // Opaque: the stripes under it are gone.
        expect(spread, lessThan(.5), reason: '$reason: $spread');
        expect(
          mean,
          closeTo(_row(dense, const Offset(320, 240)).mean, 3),
          reason: reason,
        );
        expect(
          _apart(bare, standard, left),
          lessThanOrEqualTo(2),
          reason: reason,
        );
      }
    },
  );

  testWidgets(
    'with Reduce Transparency on, glass and a part that is not glass look alike',
    (t) async {
      await ready(t);
      for (final brightness in Brightness.values) {
        final dense = await shot(t, two(dense: true, brightness: brightness)),
            bare = await shot(
              t,
              two(
                second: const GlassSettings(glass: false, child: pane),
                dense: true,
                brightness: brightness,
              ),
            );
        expect(
          _row(bare, const Offset(320, 240)).mean,
          closeTo(_row(dense, const Offset(320, 240)).mean, 3),
          reason: brightness.name,
        );
      }
    },
  );

  testWidgets(
    'a part that is not glass takes no picture of the page, where one of glass takes some: a tab bar too',
    (t) async {
      await ready(t);
      final bar = GlassTabBar(
        index: 0,
        onChanged: (_) {},
        tabs: const [
          GlassTab(label: 'Today'),
          GlassTab(label: 'Tasks'),
          GlassTab(label: 'Time'),
        ],
      );
      final taken = <String, double>{};
      for (final (name, over) in [
        ('pane', pane),
        ('pane, not glass', const GlassSettings(glass: false, child: pane)),
        ('bar', bar),
        ('bar, not glass', GlassSettings(glass: false, child: bar)),
      ]) {
        await t.pumpWidget(
          stage(
            Stack(
              alignment: Alignment.center,
              children: [
                const Positioned.fill(child: _Moving()),
                over,
              ],
            ),
          ),
        );
        taken[name] = await _pictures(t);
      }
      final reason = '$taken';
      expect(taken['pane'], greaterThan(0), reason: reason);
      expect(taken['bar'], greaterThan(0), reason: reason);
      expect(taken['pane, not glass'], 0, reason: reason);
      expect(taken['bar, not glass'], 0, reason: reason);
    },
  );

  testWidgets(
    'glass turns into a part that is not glass and back without a jump, and is there in every frame',
    (t) async {
      await ready(t);
      final on = ValueNotifier(true);
      addTearDown(on.dispose);
      final bare = await shot(
        t,
        stage(const Stack(children: [Positioned.fill(child: _Stripes())])),
      );
      await t.pumpWidget(
        stage(
          Stack(
            alignment: Alignment.center,
            children: [
              const Positioned.fill(child: _Stripes()),
              ValueListenableBuilder<bool>(
                valueListenable: on,
                builder: (context, value, child) =>
                    GlassSettings(glass: value, child: child!),
                child: pane,
              ),
            ],
          ),
        ),
      );
      await t.pumpAndSettle();
      for (final value in [false, true]) {
        final from = _row(await see(t), const Offset(220, 240));
        on.value = value;
        final frames = await film(t, 40);
        expectSteady(frames, bare, what: 'to $value');
        final means = [
          for (final f in frames) _row(f, const Offset(220, 240)).mean,
        ];
        final whole = (means.last - from.mean).abs();
        var most = 0.0;
        for (var i = 1; i < means.length; i++) {
          most = math.max(most, (means[i] - means[i - 1]).abs());
        }
        expect(whole, greaterThan(4), reason: 'to $value: $means');
        expect(most, lessThan(whole * .4), reason: 'to $value: $means');
        // There all the while: the stripes never show as they are.
        for (final f in frames) {
          expect(
            _row(f, const Offset(220, 240)).spread,
            lessThan(_row(bare, const Offset(220, 240)).spread - 40),
            reason: 'to $value',
          );
        }
      }
    },
  );

  testWidgets(
    'in a group, glass of other settings stands apart, and of the same it flows together',
    (t) async {
      await ready(t);
      const piece = Glass(child: SizedBox(width: 80, height: 48));
      Future<double> between(Widget second) async {
        final seen = await shot(
          t,
          stage(
            GlassGroup(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [piece, const SizedBox(width: 4), second],
              ),
            ),
          ),
        );
        // The page there is a middling grey.
        return (seen.at(const Offset(220, 240)) - 128).abs();
      }

      expect(await between(piece), greaterThan(8), reason: 'flows together');
      expect(
        await between(const GlassSettings(style: GlassStyle.ice, child: piece)),
        lessThan(3),
        reason: 'another style',
      );
      expect(
        await between(const GlassSettings(glass: false, child: piece)),
        lessThan(3),
        reason: 'not glass',
      );
      expect(
        await between(const GlassSettings(tintAmount: 1, child: piece)),
        lessThan(3),
        reason: 'another amount',
      );
    },
  );

  testWidgets("the glass of one union takes the first one's settings", (
    t,
  ) async {
    await ready(t);
    Future<Seen> union(Widget Function(Widget piece) second) => shot(
      t,
      stage(
        Stack(
          alignment: Alignment.center,
          children: [
            const Positioned.fill(child: _Stripes()),
            GlassGroup(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Glass(
                    union: 'one',
                    child: SizedBox(width: 80, height: 48),
                  ),
                  const SizedBox(width: 40),
                  second(
                    const Glass(
                      union: 'one',
                      child: SizedBox(width: 80, height: 48),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    final plain = await union((piece) => piece);
    expect(
      _apart(
        await union((piece) => GlassSettings(glass: false, child: piece)),
        plain,
        const Rect.fromLTRB(80, 200, 360, 280),
      ),
      lessThanOrEqualTo(2),
    );
  });

  testWidgets(
    "a bar's button that is not glass has no background, and still answers a press",
    (t) async {
      await ready(t);
      const sign = ColoredBox(
        color: Color(0xFF000000),
        child: SizedBox.square(dimension: 20),
      );
      Widget group({required bool glass}) => stage(
        GlassSettings(
          glass: glass,
          child: GlassButtonGroup(
            items: [
              GlassBarItem(
                icon: sign,
                semanticLabel: 'Share',
                onPressed: () {},
              ),
            ],
          ),
        ),
      );
      final on = await shot(t, group(glass: true)),
          off = await shot(t, group(glass: false)),
          middle = t.getCenter(find.byWidget(sign)),
          beside = middle + const Offset(16, 0);
      expect((on.at(beside) - 128).abs(), greaterThan(8), reason: 'on glass');
      expect((off.at(beside) - 128).abs(), lessThan(3), reason: 'off glass');
      final rest = off.at(middle);
      final finger = await t.startGesture(middle);
      await t.pump(const Duration(milliseconds: 300));
      // A fifth of its strength is left, as in UIKit's bar.
      expect((await see(t)).at(middle), closeTo(rest + .8 * (128 - rest), 6));
      await finger.up();
      await t.pumpAndSettle();
    },
  );

  testWidgets('a button that is not glass answers a press', (t) async {
    await ready(t);
    await t.pumpWidget(
      stage(
        GlassSettings(
          glass: false,
          child: GlassButton(onPressed: () {}, child: const Text('Share')),
        ),
      ),
    );
    await t.pumpAndSettle();
    final rest = await see(t);
    final finger = await t.startGesture(t.getCenter(find.text('Share')));
    await t.pump(const Duration(milliseconds: 300));
    expect((await see(t)).changed(rest), isNot(Rect.zero));
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets(
    "on a button that is not glass the words and the sign read as on Apple's bordered button, the same over a photograph as on a grey page",
    (t) async {
      await ready(t);
      final reads = <String, double>{};
      for (final brightness in Brightness.values) {
        for (final (ground, over) in [
          ('grey', const SizedBox.expand()),
          ('photograph', const _Photo()),
        ]) {
          await t.pumpWidget(
            stage(
              Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(child: over),
                  GlassSettings(
                    glass: false,
                    child: GlassButton(
                      onPressed: () {},
                      icon: const Text('+'),
                      child: const Text('Share'),
                    ),
                  ),
                ],
              ),
              brightness: brightness,
            ),
          );
          await t.pumpAndSettle();
          for (final words in ['Share', '+']) {
            reads['${brightness.name} $ground $words'] = await _reads(
              t,
              find.text(words),
            );
          }
        }
      }
      for (final brightness in Brightness.values) {
        for (final words in ['Share', '+']) {
          final reason = '${brightness.name} $words',
              grey = reads['${brightness.name} grey $words']!,
              photo = reads['${brightness.name} photograph $words']!;
          expect(photo, closeTo(grey, .02), reason: reason);
        }
      }
    },
  );

  testWidgets(
    'a tab bar that is not glass shows its chosen tab on a fill of its own',
    (t) async {
      await ready(t);
      for (final brightness in Brightness.values) {
        await t.pumpWidget(
          stage(
            GlassSettings(
              glass: false,
              child: SizedBox(
                width: 360,
                child: GlassTabBar(
                  index: 1,
                  onChanged: (_) {},
                  tabs: const [
                    GlassTab(label: 'Today'),
                    GlassTab(label: 'Tasks'),
                    GlassTab(label: 'Time'),
                  ],
                ),
              ),
            ),
            brightness: brightness,
          ),
        );
        await t.pumpAndSettle();
        final seen = await see(t),
            chosen = t.getRect(find.text('Tasks').first),
            other = t.getRect(find.text('Time').first);
        // The mark of glass with Reduce Transparency on the opaque fill: 237 on white in the light, black on 20 in the dark.
        final (mark, fill) = brightness == Brightness.dark
            ? (0, 20)
            : (237, 255);
        expect(
          seen.colour(chosen.centerLeft - const Offset(6, 0)),
          everyElement(closeTo(mark, 1.5)),
          reason: brightness.name,
        );
        expect(
          seen.colour(other.centerLeft - const Offset(6, 0)),
          everyElement(closeTo(fill, 1.5)),
          reason: brightness.name,
        );
      }
    },
  );

  testWidgets(
    "a bar's button in a colour of its own keeps it off glass, flat, opaque and as deep as it is, with its sign white on it",
    (t) async {
      await ready(t);
      final low = <String>[];
      for (final brightness in Brightness.values) {
        // A sheet's ground: white in the light, a sheet's dark in dark mode.
        final ground = brightness == Brightness.dark
            ? const Color(0xFF1C1C1E)
            : const Color(0xFFFFFFFF);
        await t.pumpWidget(
          stage(
            GlassSettings(
              glass: false,
              child: GlassButtonGroup(
                tint: const Color(0xFF0088FF),
                items: [
                  GlassBarItem(
                    icon: const Text('+'),
                    semanticLabel: 'Done',
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            color: ground,
            brightness: brightness,
          ),
        );
        await t.pumpAndSettle();
        final seen = await see(t),
            group = t.getRect(find.byType(GlassButtonGroup)),
            disc = _lum(seen.colour(group.centerRight - const Offset(6, 0))),
            sheet = _lum(seen.colour(group.centerLeft - const Offset(30, 0))),
            apart =
                (math.max(disc, sheet) + .05) / (math.min(disc, sheet) + .05),
            reads = await _reads(t, find.text('+'));
        if (apart < 3) low.add('${brightness.name} disc on the sheet: $apart');
        // White on the app's own blue reads at 3.5:1, as on Apple's.
        if (reads < 3.4) low.add('${brightness.name} sign on the disc: $reads');
        final colour = seen.colour(group.centerRight - const Offset(6, 0));
        if ((colour[0] - 0).abs() > 1 ||
            (colour[1] - 136).abs() > 1 ||
            (colour[2] - 255).abs() > 1) {
          low.add('${brightness.name} disc: $colour, not the app\'s own blue');
        }
      }
      expect(low, isEmpty);
    },
  );

  testWidgets(
    "buttons side by side in a sidebar's head have one face off glass: none, a menu's as a button's",
    (t) async {
      await ready(t);
      for (final (platform, brightness) in [
        for (final p in [TargetPlatform.iOS, TargetPlatform.macOS])
          for (final b in Brightness.values) (p, b),
      ]) {
        await _split(
          t,
          glass: false,
          brightness: brightness,
          platform: platform,
          page: brightness == Brightness.dark
              ? const Color(0xFF1E1E1E)
              : const Color(0xFFFFFFFF),
        );
        final seen = await see(t),
            more = t.getCenter(find.text('+')),
            hide = t.getCenter(find.bySemanticsLabel('Hide Sidebar')),
            between = (more + hide) / 2;
        for (final (name, middle) in [('More', more), ('Hide Sidebar', hide)]) {
          // In its circle under its sign, as beside it.
          expect(
            (seen.at(middle + const Offset(0, 17)) - seen.at(between)).abs(),
            lessThan(1.5),
            reason: '${platform.name}, ${brightness.name}: $name',
          );
        }
      }
    },
  );

  testWidgets(
    'a sidebar off glass keeps a tone of its own near its glass, apart from the page',
    (t) async {
      await ready(t);
      for (final (brightness, page, mac) in [
        (Brightness.light, const Color(0xFFFFFFFF), [228, 233, 237]),
        (Brightness.dark, const Color(0xFF1E1E1E), [39, 43, 47]),
      ]) {
        for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
          final reason = '${platform.name}, ${brightness.name}';
          await _split(
            t,
            glass: true,
            brightness: brightness,
            platform: platform,
            page: page,
          );
          final glass = (await see(t)).colour(const Offset(120, 700));
          await _split(
            t,
            glass: false,
            brightness: brightness,
            platform: platform,
            page: page,
          );
          final seen = await see(t),
              column = seen.colour(const Offset(120, 700));
          for (final (i, v) in column.indexed) {
            // A Mac's as its glass is over Stint's page; any column's near its glass.
            if (platform == TargetPlatform.macOS) {
              expect(v, closeTo(mac[i], 1.5), reason: '$reason: $column');
            }
            expect(
              v,
              closeTo(glass[i], 12),
              reason: '$reason: $column, $glass',
            );
          }
          expect(
            seen.colour(const Offset(900, 700)),
            isNot(column),
            reason: reason,
          );
        }
      }
    },
  );
}

// An iPad's tab view with its sidebar shown: More, a menu, and Hide Sidebar side by side in the sidebar's head, beside a page of [page].
Future<void> _split(
  WidgetTester t, {
  required bool glass,
  required Brightness brightness,
  required Color page,
  TargetPlatform platform = TargetPlatform.iOS,
}) async {
  const size = Size(1210, 834);
  t.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    RawPlatformScope(
      platform: platform,
      child: WidgetsApp(
        color: const Color(0xFF0088FF),
        debugShowCheckedModeBanner: false,
        builder: (context, _) => MediaQuery(
          data: MediaQueryData(size: size, platformBrightness: brightness),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: GlassScope(
              child: GlassSettings(
                glass: glass,
                child: Overlay.wrap(
                  child: GlassSplitView.tabs(
                    columns: GlassSplitColumns.all,
                    onColumnsChanged: (_) {},
                    sidebar: GlassSidebar<int>.tabs(
                      value: 0,
                      onChanged: (_) {},
                      buttons: [
                        GlassMenu(
                          semanticLabel: 'More',
                          items: [
                            GlassMenuItem(label: 'Edit', onPressed: () {}),
                          ],
                          child: const Text('+'),
                        ),
                      ],
                      sections: const [
                        GlassSidebarSection<int>(
                          items: [
                            GlassSidebarItem(
                              value: 0,
                              icon: SizedBox(),
                              label: Text('Inbox'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    detail: ColoredBox(color: page),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
}

// How far apart the brightest and the darkest of the 121 points across [middle] are, and how bright they are on average.
({double spread, double mean}) _row(Seen seen, Offset middle) {
  var lo = 255.0, hi = 0.0, sum = 0.0;
  for (var x = -60; x <= 60; x++) {
    final y = seen.at(middle + Offset(x.toDouble(), 0));
    lo = math.min(lo, y);
    hi = math.max(hi, y);
    sum += y;
  }
  return (spread: hi - lo, mean: sum / 121);
}

// The most a colour differs between [a] and [b] within [r].
int _apart(Seen a, Seen b, Rect r) {
  var most = 0;
  for (var y = r.top; y < r.bottom; y++) {
    for (var x = r.left; x < r.right; x++) {
      final p = Offset(x + .5, y + .5), ca = a.colour(p), cb = b.colour(p);
      for (var c = 0; c < 3; c++) {
        most = math.max(most, (ca[c] - cb[c]).abs());
      }
    }
  }
  return most;
}

// How many pictures are made a frame while the page under the glass moves.
Future<double> _pictures(WidgetTester t) async {
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 16));
  }
  var made = 0;
  final told = ui.Image.onCreate;
  ui.Image.onCreate = (image) {
    made++;
    told?.call(image);
  };
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 16));
  }
  ui.Image.onCreate = told;
  return made / 10;
}

double _lum(List<int> c) {
  double ch(int v) => v / 255 <= .04045
      ? v / 255 / 12.92
      : math.pow((v / 255 + .055) / 1.055, 2.4).toDouble();
  return .2126 * ch(c[0]) + .7152 * ch(c[1]) + .0722 * ch(c[2]);
}

// The strongest ink among the letters of [found] against the ground just beside them, at the worse side.
Future<double> _reads(WidgetTester t, Finder found) async {
  final seen = await see(t), box = t.getRect(found.first);
  var least = double.infinity;
  for (final side in [
    box.centerLeft - const Offset(3, 0),
    box.centerRight + const Offset(3, 0),
  ]) {
    final ground = _lum(seen.colour(side));
    var best = 1.0;
    for (var y = box.top.ceil(); y < box.bottom.floor(); y++) {
      for (var x = box.left.ceil(); x < box.right.floor(); x++) {
        final ink = _lum(seen.colour(Offset(x + .5, y + .5)));
        best = math.max(
          best,
          (math.max(ink, ground) + .05) / (math.min(ink, ground) + .05),
        );
      }
    }
    least = math.min(least, best);
  }
  return least;
}

// Upright stripes 24 points wide, black and white.
class _Stripes extends StatelessWidget {
  const _Stripes();

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(painter: _StripesPainter(0));
}

class _StripesPainter extends CustomPainter {
  const _StripesPainter(this.shift);

  final double shift;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFFFFFFFF),
    );
    for (var x = -48 + shift; x < size.width; x += 48) {
      canvas.drawRect(
        Rect.fromLTWH(x, 0, 24, size.height),
        Paint()..color = const Color(0xFF000000),
      );
    }
  }

  @override
  bool shouldRepaint(_StripesPainter old) => old.shift != shift;
}

// Stripes that move all the time, so that glass over them needs a new picture of the page in every frame.
class _Moving extends StatefulWidget {
  const _Moving();

  @override
  State<_Moving> createState() => _MovingState();
}

class _MovingState extends State<_Moving> with SingleTickerProviderStateMixin {
  late final _time = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..repeat();

  @override
  void dispose() {
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _time,
    builder: (context, _) =>
        CustomPaint(painter: _StripesPainter(48 * _time.value)),
  );
}

// A photograph's stand-in: strong colours in patches, light and dark.
class _Photo extends StatelessWidget {
  const _Photo();

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(painter: _PhotoPainter());
}

class _PhotoPainter extends CustomPainter {
  const _PhotoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const colours = [
      Color(0xFF1B4D2E),
      Color(0xFFE8C547),
      Color(0xFF3A6EA5),
      Color(0xFFF2F2F2),
      Color(0xFF8B2E2E),
      Color(0xFF101010),
    ];
    for (var y = 0.0, i = 0; y < size.height; y += 18) {
      for (var x = 0.0; x < size.width; x += 22, i++) {
        canvas.drawRect(
          Rect.fromLTWH(x, y, 22, 18),
          Paint()..color = colours[(i * 7 + (y ~/ 18)) % colours.length],
        );
      }
    }
  }

  @override
  bool shouldRepaint(_PhotoPainter old) => false;
}
