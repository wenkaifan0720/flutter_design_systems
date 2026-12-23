import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/ring.dart' show Ring;

import 'package:ui_core/ui_core.dart' show RawMeter, RawPlatformScope;

import 'scene.dart';

const _page = Color(0xFFF2F2F7);

/// [child] 400 wide in the middle of a light page of 440 by 480.
Widget _on(
  Widget child, {
  double text = 1,
  TextDirection way = TextDirection.ltr,
  bool still = false,
  Brightness brightness = Brightness.light,
}) => stage(
  Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: still),
      child: Center(child: SizedBox(width: 400, child: child)),
    ),
  ),
  color: brightness == Brightness.dark ? const Color(0xFF000000) : _page,
  brightness: brightness,
  text: text,
  way: way,
);

/// Where the first line of [words] stands, as the paragraph lays it out.
Offset _baseline(WidgetTester t, String words) {
  final paragraph = t.renderObject<RenderParagraph>(find.text(words));
  final again = TextPainter(
    text: paragraph.text,
    textDirection: paragraph.textDirection,
    textScaler: paragraph.textScaler,
  )..layout(maxWidth: paragraph.size.width);
  final baseline = again.computeLineMetrics().first.baseline;
  again.dispose();
  return paragraph.localToGlobal(Offset(0, baseline));
}

void _near(List<int> seen, List<int> want, {int by = 4, String what = ''}) {
  for (var c = 0; c < 3; c++) {
    expect(
      (seen[c] - want[c]).abs(),
      lessThanOrEqualTo(by),
      reason: '$what: $seen, not $want',
    );
  }
}

const _blue = [0, 136, 255];
// #787880 at 20 % on the page.
const _track = [218, 218, 223];
// In the dark: the dark system blue, #787880 at 36 % and #767680 at 24 % on black.
const _darkBlue = [0, 145, 255],
    _darkTrack = [43, 43, 46],
    _darkThick = [28, 28, 31];

void main() {
  SceneBinding.instance;

  group('progress bar', () {
    testWidgets(
      '4 points of the page blue on the system grey, filling from the side the words start on',
      (t) async {
        await ready(t);
        await t.pumpWidget(_on(const GlassProgressBar(value: .25)));
        var seen = await see(t);
        expect(t.getSize(find.byType(GlassProgressBar)).height, 4);
        _near(seen.colour(const Offset(60, 240)), _blue, what: 'filled');
        _near(seen.colour(const Offset(320, 240)), _track, what: 'track');
        await t.pumpWidget(
          _on(const GlassProgressBar(value: .25), way: TextDirection.rtl),
        );
        seen = await see(t);
        _near(
          seen.colour(const Offset(60, 240)),
          _track,
          what: 'track, right to left',
        );
        _near(
          seen.colour(const Offset(400, 240)),
          _blue,
          what: 'filled, right to left',
        );
      },
    );

    testWidgets(
      'a new value comes at a steady pace, the whole bar in a second; at once where nothing may move',
      (t) async {
        await ready(t);
        for (final still in [false, true]) {
          final value = ValueNotifier(.2);
          addTearDown(value.dispose);
          await t.pumpWidget(
            _on(
              ValueListenableBuilder(
                valueListenable: value,
                builder: (_, v, _) => GlassProgressBar(value: v),
              ),
              still: still,
            ),
          );
          await t.pump();
          value.value = .8;
          await t.pump();
          final seen = await see(t, const Duration(milliseconds: 300));
          if (still) {
            _near(
              seen.colour(const Offset(330, 240)),
              _blue,
              what: 'there at once',
            );
          } else {
            // .3 of a second: .3 of the bar on from .2, so filled to .5 of it, 220.
            _near(
              seen.colour(const Offset(210, 240)),
              _blue,
              what: 'filled to .5',
            );
            _near(
              seen.colour(const Offset(230, 240)),
              _track,
              what: 'not yet beyond .5',
            );
          }
          await t.pumpAndSettle();
        }
      },
    );

    testWidgets(
      "its label's baseline 8 points above the bar and its value's 15.7 below, as Apple's",
      (t) async {
        await t.pumpWidget(
          _on(
            const GlassProgressBar(
              value: .6,
              label: Text('Downloading'),
              valueLabel: Text('60 %'),
            ),
          ),
        );
        final bar = t.getRect(
          find
              .descendant(
                of: find.byType(GlassProgressBar),
                matching: find.byType(CustomPaint),
              )
              .last,
        );
        expect(bar.height, 4);
        expect(bar.top - _baseline(t, 'Downloading').dy, closeTo(8, 1));
        expect(_baseline(t, '60 %').dy - bar.bottom, closeTo(15.7, .5));
      },
    );

    testWidgets(
      'in the dark: the dark system blue on the grey at 36 %, its label white and its value the secondary grey',
      (t) async {
        await ready(t);
        await t.pumpWidget(
          _on(const GlassProgressBar(value: .25), brightness: Brightness.dark),
        );
        final seen = await see(t);
        _near(seen.colour(const Offset(60, 240)), _darkBlue, what: 'filled');
        _near(seen.colour(const Offset(320, 240)), _darkTrack, what: 'track');
        await t.pumpWidget(
          _on(
            const GlassProgressBar(
              value: .6,
              label: Text('Downloading'),
              valueLabel: Text('60 %'),
            ),
            brightness: Brightness.dark,
          ),
        );
        expect(
          t
              .renderObject<RenderParagraph>(find.text('Downloading'))
              .text
              .style!
              .color,
          const Color(0xFFFFFFFF),
        );
        expect(
          t.renderObject<RenderParagraph>(find.text('60 %')).text.style!.color,
          const Color(0x99EBEBF5),
        );
      },
    );

    testWidgets('a screen reader hears the share done', (t) async {
      final semantics = t.ensureSemantics();
      await t.pumpWidget(
        _on(const GlassProgressBar(value: .35, semanticLabel: 'Upload')),
      );
      expect(
        t.getSemantics(find.byType(GlassProgressBar)),
        isSemantics(label: 'Upload', value: '35%'),
      );
      semantics.dispose();
    });
  });

  group('spinner', () {
    // Where each spoke of a large spinner in the middle is darkest: its middle, 11.6 points out.
    int darkest(Seen seen) {
      var most = 0, at = 255.0;
      for (var k = 0; k < 8; k++) {
        final turn = -math.pi / 2 + k * math.pi / 4,
            v = seen.at(
              const Offset(220, 240) +
                  Offset(math.cos(turn), math.sin(turn)) * 11.6,
            );
        if (v < at) (most, at) = (k, v);
      }
      return most;
    }

    testWidgets(
      "14, 20 and 35 across at the usual text, growing with it as Apple's",
      (t) async {
        for (final (size, across) in [
          (GlassSpinnerSize.small, 14.0),
          (GlassSpinnerSize.regular, 20.0),
          (GlassSpinnerSize.large, 34.67),
        ]) {
          await t.pumpWidget(_on(Center(child: GlassSpinner(size: size))));
          expect(
            t.getSize(find.byType(GlassSpinner)).width,
            closeTo(across, .01),
            reason: '$size',
          );
        }
        await t.pumpWidget(
          _on(const Center(child: GlassSpinner()), text: 23 / 17),
        );
        expect(t.getSize(find.byType(GlassSpinner)).width, closeTo(26.33, .01));
      },
    );

    testWidgets(
      'the darkest spoke goes round clockwise, one every tenth of a second, also with Reduce Motion, in a layer of its own',
      (t) async {
        await ready(t);
        for (final calm in [false, true]) {
          await t.pumpWidget(
            stage(
              Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    accessibleNavigation: false,
                    disableAnimations: false,
                  ),
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(),
                    child: Center(
                      child: GlassSpinner(
                        size: GlassSpinnerSize.large,
                        key: ValueKey(calm),
                      ),
                    ),
                  ),
                ),
              ),
              color: _page,
            ),
          );
          final first = darkest(await see(t));
          expect(
            darkest(await see(t, const Duration(milliseconds: 100))),
            (first + 1) % 8,
          );
          expect(
            darkest(await see(t, const Duration(milliseconds: 100))),
            (first + 2) % 8,
          );
        }
        expect(
          find.descendant(
            of: find.byType(GlassSpinner),
            matching: find.byType(RepaintBoundary),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'turning 20 times a second beside glass, painted before it, it leaves the glass as it is',
      (t) async {
        await ready(t);
        await t.pumpWidget(
          const GlassApp(
            debugShowCheckedModeBanner: false,
            home: Stack(
              children: [
                Positioned(
                  left: 200,
                  top: 300,
                  child: GlassSpinner(size: GlassSpinnerSize.large),
                ),
                Positioned(
                  left: 20,
                  top: 120,
                  width: 110,
                  height: 50,
                  child: Glass(child: SizedBox.expand()),
                ),
              ],
            ),
          ),
        );
        for (var i = 0; i < 30; i++) {
          await t.pump(const Duration(milliseconds: 16));
        }
        final before = PageLayer.captures;
        for (var i = 0; i < 60; i++) {
          await t.pump(const Duration(milliseconds: 16));
        }
        expect(PageLayer.captures - before, 0);
      },
    );

    testWidgets(
      'stands still at the step it is given, for pictures that must match',
      (t) async {
        await ready(t);
        GlassSpinner.debugStep = 10;
        addTearDown(() => GlassSpinner.debugStep = null);
        await t.pumpWidget(
          _on(const Center(child: GlassSpinner(size: GlassSpinnerSize.large))),
        );
        expect(darkest(await see(t)), 5);
        expect(darkest(await see(t, const Duration(milliseconds: 500))), 5);
      },
    );

    testWidgets(
      'in the dark the leading spoke is the brightest and the others a faint white',
      (t) async {
        await ready(t);
        GlassSpinner.debugStep = 10;
        addTearDown(() => GlassSpinner.debugStep = null);
        await t.pumpWidget(
          _on(
            const Center(child: GlassSpinner(size: GlassSpinnerSize.large)),
            brightness: Brightness.dark,
          ),
        );
        final seen = await see(t);
        double spoke(int k) {
          final turn = -math.pi / 2 + k * math.pi / 4;
          return seen.at(
            const Offset(220, 240) +
                Offset(math.cos(turn), math.sin(turn)) * 11.6,
          );
        }

        final values = [for (var k = 0; k < 8; k++) spoke(k)];
        expect(values.indexOf(values.reduce(math.max)), 5, reason: '$values');
        expect(
          values[5],
          greaterThan(values[1] + 40),
          reason: 'the lead at .51 white, the rest at .16: $values',
        );
        expect(
          values[1],
          greaterThan(10),
          reason: 'the rest still show on black: $values',
        );
      },
    );

    testWidgets("a screen reader hears 'In progress', or its label", (t) async {
      final semantics = t.ensureSemantics();
      await t.pumpWidget(_on(const Center(child: GlassSpinner())));
      expect(find.bySemanticsLabel('In progress'), findsOneWidget);
      await t.pumpWidget(
        _on(const Center(child: GlassSpinner(label: Text('Loading')))),
      );
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      expect(find.bySemanticsLabel('In progress'), findsNothing);
      semantics.dispose();
    });
  });

  group('gauge', () {
    testWidgets(
      "its bar 16 points high, filled to the share, growing with the text as Apple's",
      (t) async {
        await ready(t);
        await t.pumpWidget(_on(const GlassGauge(value: 40, max: 100)));
        final seen = await see(t);
        expect(t.getSize(find.byType(GlassGauge)).height, 16);
        _near(
          seen.colour(const Offset(170, 240)),
          _blue,
          what: 'filled to 180',
        );
        // #767680 at 12 % on the page.
        _near(seen.colour(const Offset(190, 240)), [
          227,
          227,
          233,
        ], what: 'track');
        await t.pumpWidget(_on(const GlassGauge(value: .4), text: 28 / 17));
        expect(t.getSize(find.byType(GlassGauge)).height, closeTo(24.8, .01));
      },
    );

    testWidgets('in the dark: the dark system blue on the grey at 24 %', (
      t,
    ) async {
      await ready(t);
      await t.pumpWidget(
        _on(const GlassGauge(value: 40, max: 100), brightness: Brightness.dark),
      );
      final seen = await see(t);
      _near(
        seen.colour(const Offset(170, 240)),
        _darkBlue,
        what: 'filled to 180',
      );
      _near(seen.colour(const Offset(190, 240)), _darkThick, what: 'track');
    });

    testWidgets(
      "a new value comes with SwiftUI's spring: .36 of the way at a tenth of a second",
      (t) async {
        await ready(t);
        final value = ValueNotifier(.2);
        addTearDown(value.dispose);
        await t.pumpWidget(
          _on(
            ValueListenableBuilder(
              valueListenable: value,
              builder: (_, v, _) => GlassGauge(value: v),
            ),
          ),
        );
        value.value = .8;
        await t.pump();
        // .2 and .36 of .6: .415 of 400, to 186.
        final seen = await see(t, const Duration(milliseconds: 100));
        _near(
          seen.colour(const Offset(181, 240)),
          _blue,
          what: 'filled to 186',
        );
        _near(seen.colour(const Offset(192, 240)), [
          227,
          227,
          233,
        ], what: 'not beyond 186');
        await t.pumpAndSettle();
      },
    );

    testWidgets('the marked bar: a dot at the value, cut free of the bar', (
      t,
    ) async {
      await ready(t);
      await t.pumpWidget(
        _on(
          const GlassGauge(value: .4, style: GlassGaugeStyle.accessoryLinear),
        ),
      );
      final seen = await see(t);
      expect(t.getSize(find.byType(GlassGauge)).height, 8);
      // The dot's middle at 20 + 4 + .4 of 392: 180.8; the gap 4 points round it.
      expect(seen.at(const Offset(180.8, 240)), lessThan(40));
      expect(seen.at(const Offset(186.3, 240)), greaterThan(200));
      expect(seen.at(const Offset(175.3, 240)), greaterThan(200));
      expect(seen.at(const Offset(100, 240)), lessThan(40));
    });

    testWidgets(
      'the rings: 58 across at every text size, open at the foot, mirrored for right-to-left words',
      (t) async {
        await ready(t);
        const open = GlassGauge(
          value: .4,
          valueLabel: Text('40'),
          label: Text('Lv'),
          style: GlassGaugeStyle.accessoryCircular,
        );
        await t.pumpWidget(_on(const Center(child: open), text: 3));
        expect(t.getSize(find.byType(GlassGauge)), const Size(58, 58));
        await t.pumpWidget(_on(const Center(child: open)));
        var seen = await see(t);
        // The ring's line 26.2 from the middle: open at the foot, inked at the top; the dot at .4 of 270 degrees from the lower left.
        expect(seen.at(const Offset(220, 266.2)), greaterThan(200));
        expect(seen.at(const Offset(220 + 15, 240 - 21.4)), lessThan(40));
        final dot = -math.pi / 4 - math.pi + .4 * 1.5 * math.pi;
        Offset onRing(double turn, {bool mirrored = false}) => Offset(
          220 + (mirrored ? -1 : 1) * math.cos(turn) * 26.2,
          240 + math.sin(turn) * 26.2,
        );
        expect(seen.at(onRing(dot + math.pi / 2)), lessThan(40));
        await t.pumpWidget(
          _on(const Center(child: open), way: TextDirection.rtl),
        );
        seen = await see(t);
        expect(
          seen.at(onRing(dot + math.pi / 2, mirrored: true)),
          lessThan(40),
        );
      },
    );

    testWidgets('a screen reader hears the share, or the value in words', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      await t.pumpWidget(
        _on(const GlassGauge(value: 40, max: 100, semanticLabel: 'Battery')),
      );
      expect(
        t.getSemantics(find.byType(GlassGauge)),
        isSemantics(label: 'Battery', value: '40%'),
      );
      await t.pumpWidget(
        _on(
          const GlassGauge(
            value: 40,
            max: 100,
            label: Text('Battery'),
            valueLabel: Text('40 %'),
          ),
        ),
      );
      expect(
        t.getSemantics(find.byType(GlassGauge)),
        isSemantics(label: 'Battery\n40 %'),
      );
      semantics.dispose();
    });
  });

  testWidgets(
    'a bar and gauges taking a new value beside glass, painted before it, leave the glass as it is',
    (t) async {
      await ready(t);
      final share = ValueNotifier(.3);
      await t.pumpWidget(
        GlassApp(
          debugShowCheckedModeBanner: false,
          home: Stack(
            children: [
              Positioned(
                left: 20,
                top: 300,
                width: 300,
                child: ValueListenableBuilder(
                  valueListenable: share,
                  builder: (context, v, _) => Column(
                    children: [
                      GlassProgressBar(value: v),
                      GlassGauge(value: v),
                      GlassGauge(
                        value: v,
                        style: GlassGaugeStyle.accessoryLinear,
                      ),
                      GlassGauge(
                        value: v,
                        style: GlassGaugeStyle.accessoryLinearCapacity,
                      ),
                      GlassGauge(
                        value: v,
                        style: GlassGaugeStyle.accessoryCircular,
                      ),
                      GlassGauge(
                        value: v,
                        style: GlassGaugeStyle.accessoryCircularCapacity,
                      ),
                    ],
                  ),
                ),
              ),
              const Positioned(
                left: 20,
                top: 120,
                width: 340,
                height: 50,
                child: Glass(child: SizedBox.expand()),
              ),
            ],
          ),
        ),
      );
      await t.pumpAndSettle();
      final before = PageLayer.captures;
      share.value = .8;
      for (var i = 0; i < 30; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(PageLayer.captures - before, 0);
    },
  );

  group('meter', () {
    const green = [52, 199, 89], yellow = [255, 204, 0], red = [255, 56, 60];

    // The middle of the bar, [x] along the page.
    Offset bar(WidgetTester t, double x) =>
        Offset(x, t.getRect(find.byType(RawMeter)).center.dy);

    testWidgets(
      '8 points high, green, yellow from the warning value and red from the critical one, filling from the side the words start on',
      (t) async {
        await ready(t);
        for (final (value, want) in [
          (.5, green),
          (.75, yellow),
          (.85, yellow),
          (.9, red),
          (.97, red),
        ]) {
          await t.pumpWidget(
            _on(GlassMeter(value: value, warningValue: .75, criticalValue: .9)),
          );
          await t.pumpAndSettle();
          final seen = await see(t);
          expect(t.getSize(find.byType(RawMeter)).height, 8);
          _near(seen.colour(bar(t, 40)), want, what: 'filled at $value');
          _near(
            seen.colour(bar(t, math.min(20 + 400 * value + 12, 416))),
            _track,
            what: 'track past $value',
          );
        }
        await t.pumpWidget(
          _on(
            const GlassMeter(value: .5, warningValue: .75, criticalValue: .9),
            way: TextDirection.rtl,
          ),
        );
        await t.pumpAndSettle();
        final seen = await see(t);
        _near(seen.colour(bar(t, 400)), green, what: 'filled, right to left');
        _near(seen.colour(bar(t, 60)), _track, what: 'track, right to left');
      },
    );

    testWidgets(
      "in the dark: Apple's dark green, yellow and red on the grey at 36 %",
      (t) async {
        await ready(t);
        for (final (value, want) in [
          (.5, [48, 209, 88]),
          (.8, [255, 214, 0]),
          (.95, [255, 66, 69]),
        ]) {
          await t.pumpWidget(
            _on(
              GlassMeter(value: value, warningValue: .75, criticalValue: .9),
              brightness: Brightness.dark,
            ),
          );
          await t.pumpAndSettle();
          final seen = await see(t);
          _near(seen.colour(bar(t, 40)), want, what: 'filled at $value');
          _near(
            seen.colour(bar(t, math.min(20 + 400 * value + 12, 416))),
            _darkTrack,
            what: 'track past $value',
          );
        }
      },
    );

    testWidgets(
      'with the critical value under the warning one, as for a battery, it is yellow and red at those values and under them',
      (t) async {
        await ready(t);
        for (final (value, want) in [
          (.6, green),
          (.2, yellow),
          (.15, yellow),
          (.1, red),
          (.06, red),
        ]) {
          await t.pumpWidget(
            _on(GlassMeter(value: value, warningValue: .2, criticalValue: .1)),
          );
          await t.pumpAndSettle();
          _near((await see(t)).colour(bar(t, 30)), want, what: 'at $value');
        }
      },
    );

    testWidgets(
      'a new value slides there in a third of a second, half way at the middle; at once where nothing may move',
      (t) async {
        await ready(t);
        for (final still in [false, true]) {
          final value = ValueNotifier(.2);
          addTearDown(value.dispose);
          await t.pumpWidget(
            _on(
              ValueListenableBuilder(
                valueListenable: value,
                builder: (_, v, _) => GlassMeter(value: v),
              ),
              still: still,
            ),
          );
          value.value = .8;
          await t.pump();
          final seen = await see(t, const Duration(milliseconds: 175));
          if (still) {
            _near(seen.colour(bar(t, 330)), green, what: 'there at once');
          } else {
            // Half the time, half the way: from .2 to .5 of the bar, 220.
            _near(seen.colour(bar(t, 205)), green, what: 'filled to .5');
            _near(seen.colour(bar(t, 235)), _track, what: 'not yet beyond .5');
          }
          await t.pumpAndSettle();
          _near(
            (await see(t)).colour(bar(t, 330)),
            green,
            what: 'there at the end',
          );
        }
      },
    );

    testWidgets('its words grow with the text and the bar keeps its height', (
      t,
    ) async {
      await ready(t);
      Widget meter() => const GlassMeter(
        value: .4,
        label: Text('Storage'),
        valueLabel: Text('51 GB of 128 GB'),
        caption: Text('Plenty of room'),
      );
      await t.pumpWidget(_on(meter()));
      final small = t.getSize(find.text('Storage')).height;
      await t.pumpWidget(_on(meter(), text: 2));
      expect(t.getSize(find.byType(RawMeter)).height, 8);
      expect(t.getSize(find.text('Storage')).height, closeTo(2 * small, 1));
      expect(
        t.getRect(find.text('Storage')).bottom,
        lessThanOrEqualTo(t.getRect(find.byType(RawMeter)).top),
      );
      expect(
        t.getRect(find.text('Plenty of room')).top,
        greaterThanOrEqualTo(t.getRect(find.byType(RawMeter)).bottom),
      );
    });

    testWidgets(
      'a screen reader hears it as one: the words, then the share of the scale or the value it is given',
      (t) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(
          _on(
            const GlassMeter(
              value: 59,
              max: 128,
              semanticLabel: 'Disk',
              label: Text('Storage'),
              caption: Text('Plenty of room'),
            ),
          ),
        );
        var node = t.getSemantics(find.text('Storage'));
        expect(node.label, 'Disk\nStorage\nPlenty of room');
        expect(node.value, '46%');
        expect(t.getSemantics(find.text('Plenty of room')), same(node));
        await t.pumpWidget(
          _on(
            const GlassMeter(
              value: 59,
              max: 128,
              label: Text('Storage'),
              semanticValue: '59 GB of 128 GB',
            ),
          ),
        );
        node = t.getSemantics(find.text('Storage'));
        expect(node.label, 'Storage');
        expect(node.value, '59 GB of 128 GB');
        handle.dispose();
      },
    );
  });

  group('step progress', () {
    testWidgets(
      'its line runs without laying out or painting the page again: glass elsewhere on the page keeps its capture',
      (t) async {
        await ready(t);
        final step = ValueNotifier(1);
        await t.pumpWidget(
          stage(
            Stack(
              children: [
                Positioned(
                  left: 20,
                  top: 300,
                  width: 360,
                  child: ValueListenableBuilder(
                    valueListenable: step,
                    builder: (context, now, _) => GlassStepProgress(
                      steps: const ['Cart', 'Address', 'Payment', 'Done'],
                      index: now,
                    ),
                  ),
                ),
                const Positioned(
                  left: 20,
                  top: 40,
                  width: 300,
                  height: 50,
                  child: Glass(child: SizedBox.expand()),
                ),
              ],
            ),
            color: const Color(0xFFE0E0E0),
          ),
        );
        await t.pumpAndSettle();
        final before = PageLayer.captures;
        step.value = 2;
        for (var i = 0; i < 30; i++) {
          await t.pump(const Duration(milliseconds: 16));
        }
        expect(
          PageLayer.captures - before,
          lessThanOrEqualTo(1),
          reason: 'once, for the circles that change; not on every frame of the line',
        );
      },
    );

    const names = ['Cart', 'Address', 'Payment', 'Done'];
    const wash = [225, 225, 229];

    // The middle of the circle over [name].
    Offset circle(WidgetTester t, String name) {
      final words = t.getRect(find.text(name));
      return Offset(words.center.dx, words.top - 6 - 14);
    }

    testWidgets(
      'done steps are accent circles, the step now an accent ring, those to come grey; the line in the accent up to now',
      (t) async {
        await ready(t);
        await t.pumpWidget(
          _on(const GlassStepProgress(steps: names, index: 2)),
        );
        final seen = await see(t);
        final cart = circle(t, 'Cart'),
            address = circle(t, 'Address'),
            payment = circle(t, 'Payment'),
            done = circle(t, 'Done');
        expect(t.getSize(find.text('3')).height, lessThan(20));
        _near(seen.colour(cart + const Offset(-9, 0)), _blue, what: 'done');
        _near(
          seen.colour(payment + const Offset(-13, 0)),
          _blue,
          what: 'the ring of the step now',
        );
        _near(seen.colour(payment + const Offset(-8, -8)), [
          242,
          242,
          247,
        ], what: 'inside the ring');
        _near(seen.colour(done + const Offset(-8, -8)), wash, what: 'to come');
        _near(
          seen.colour(Offset((cart.dx + address.dx) / 2, cart.dy)),
          _blue,
          what: 'the line to a done step',
        );
        _near(
          seen.colour(Offset((address.dx + payment.dx) / 2, cart.dy)),
          _blue,
          what: 'the line to the step now',
        );
        _near(
          seen.colour(Offset((payment.dx + done.dx) / 2, cart.dy)),
          _track,
          what: 'the line to a step to come',
        );
        expect(find.text('3'), findsOneWidget);
        expect(find.text('4'), findsOneWidget);
        expect(find.text('1'), findsNothing, reason: 'a tick, not its number');
      },
    );

    testWidgets(
      'in the dark: the dark accent, black inside the ring, a white wash on the steps to come and the grey at 36 % before them',
      (t) async {
        await ready(t);
        await t.pumpWidget(
          _on(
            const GlassStepProgress(steps: names, index: 2),
            brightness: Brightness.dark,
          ),
        );
        final seen = await see(t);
        final cart = circle(t, 'Cart'),
            address = circle(t, 'Address'),
            payment = circle(t, 'Payment'),
            done = circle(t, 'Done');
        _near(seen.colour(cart + const Offset(-9, 0)), _darkBlue, what: 'done');
        _near(
          seen.colour(payment + const Offset(-13, 0)),
          _darkBlue,
          what: 'the ring of the step now',
        );
        _near(seen.colour(payment + const Offset(-8, -8)), [
          0,
          0,
          0,
        ], what: 'inside the ring');
        // White at 14 % on black.
        _near(seen.colour(done + const Offset(-8, -8)), [
          36,
          36,
          36,
        ], what: 'to come');
        _near(
          seen.colour(Offset((address.dx + payment.dx) / 2, cart.dy)),
          _darkBlue,
          what: 'the line to the step now',
        );
        _near(
          seen.colour(Offset((payment.dx + done.dx) / 2, cart.dy)),
          _darkTrack,
          what: 'the line to a step to come',
        );
        expect(
          t
              .renderObject<RenderParagraph>(find.text('Payment'))
              .text
              .style!
              .color,
          const Color(0xFFFFFFFF),
        );
      },
    );

    testWidgets('the steps run from the side the words start on', (t) async {
      await ready(t);
      await t.pumpWidget(
        _on(
          const GlassStepProgress(steps: names, index: 2),
          way: TextDirection.rtl,
        ),
      );
      expect(circle(t, 'Cart').dx, greaterThan(circle(t, 'Done').dx));
      expect(t.getRect(find.text('Cart')).right, closeTo(420, 1));
    });

    testWidgets(
      "where the names don't fit, as at 200 %, only the step now is named, under the row, and the circles keep their size",
      (t) async {
        await t.pumpWidget(
          _on(const GlassStepProgress(steps: names, index: 2), text: 2),
        );
        expect(find.text('Cart'), findsNothing);
        expect(find.text('Step 3 of 4: Payment'), findsOneWidget);
        expect(t.getSize(find.text('3')).height, lessThan(20));
        await t.pumpWidget(
          _on(const GlassStepProgress(steps: names, index: 2)),
        );
        expect(find.text('Cart'), findsOneWidget);
        expect(find.text('Step 3 of 4: Payment'), findsNothing);
      },
    );

    testWidgets(
      'a done step can be gone back to; the step now and those to come take no press, nor anything while it works',
      (t) async {
        final pressed = <int>[];
        Widget steps({bool enabled = true}) => GlassStepProgress(
          steps: names,
          index: 2,
          onStepPressed: pressed.add,
          enabled: enabled,
        );
        await t.pumpWidget(_on(steps()));
        for (final name in names) {
          await t.tapAt(circle(t, name));
          await t.pumpAndSettle();
        }
        expect(pressed, [0, 1]);
        await t.pumpWidget(_on(steps(enabled: false)));
        await t.pumpAndSettle();
        await t.tapAt(circle(t, 'Cart'));
        expect(pressed, [0, 1]);
      },
    );

    testWidgets(
      'a done step under a pointer: a 4.6 % black in the light and a 4.8 % white in the dark, at once on a desktop',
      (t) async {
        await ready(t);
        final mouse = await t.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        for (final brightness in Brightness.values) {
          await mouse.moveTo(Offset.zero);
          await t.pumpWidget(
            stage(
              RawPlatformScope(
                platform: TargetPlatform.macOS,
                child: SizedBox(
                  width: 400,
                  child: GlassStepProgress(
                    key: ValueKey(brightness),
                    steps: names,
                    index: 2,
                    onStepPressed: (_) {},
                  ),
                ),
              ),
              brightness: brightness,
              color: brightness == Brightness.light
                  ? const Color(0xFFFFFFFF)
                  : const Color(0xFF000000),
            ),
          );
          await t.pumpAndSettle();
          final cart = circle(t, 'Cart'), probe = cart + const Offset(-7.5, 0);
          final rest = (await see(t)).at(probe);
          await mouse.moveTo(cart);
          final first = (await see(t)).at(probe);
          await t.pumpAndSettle();
          final over = (await see(t)).at(probe);
          final want = brightness == Brightness.light
              ? -.046 * rest
              : .048 * (255 - rest);
          expect(
            over - rest,
            closeTo(want, 1.5),
            reason: '$brightness: $rest, $over',
          );
          expect(first, over, reason: 'at once');
        }
        await mouse.removePointer();
      },
    );

    testWidgets('while it works it fades', (t) async {
      await ready(t);
      await t.pumpWidget(
        _on(const GlassStepProgress(steps: names, index: 2, enabled: false)),
      );
      await t.pumpAndSettle();
      final faded = (await see(t))
          .colour(circle(t, 'Cart') + const Offset(-9, 0));
      _near(
        faded,
        [121, 189, 251],
        by: 6,
        what: 'the accent at half its strength',
      );
    });

    testWidgets(
      'when the step now moves on, the accent runs along the line to it; with Reduce Motion it is there at once',
      (t) async {
        await ready(t);
        for (final still in [false, true]) {
          final now = ValueNotifier(1);
          addTearDown(now.dispose);
          await t.pumpWidget(
            _on(
              ValueListenableBuilder(
                valueListenable: now,
                builder: (_, n, _) => GlassStepProgress(steps: names, index: n),
              ),
              still: still,
            ),
          );
          final address = circle(t, 'Address');
          now.value = 2;
          await t.pump();
          final seen = await see(t, const Duration(milliseconds: 175));
          // The line runs between the columns of the circles and their names.
          final start = t.getRect(find.text('Address')).right,
              end = t.getRect(find.text('Payment')).left,
              y = address.dy;
          if (still) {
            _near(
              seen.colour(Offset(end - 2, y)),
              _blue,
              what: 'there at once',
            );
          } else {
            _near(
              seen.colour(Offset(start + (end - start) * .4, y)),
              _blue,
              what: 'run part way',
            );
            _near(
              seen.colour(Offset(start + (end - start) * .6, y)),
              _track,
              what: 'not yet the whole way',
            );
          }
          await t.pumpAndSettle();
        }
      },
    );

    testWidgets(
      "the keyboard's ring goes round a step that can be gone back to",
      (t) async {
        await t.pumpWidget(
          _on(GlassStepProgress(steps: names, index: 2, onStepPressed: (_) {})),
        );
        expect(find.byType(Ring), findsNWidgets(2));
        expect(
          t.widgetList<Ring>(find.byType(Ring)).where((r) => r.shown),
          isEmpty,
        );
        await t.sendKeyEvent(LogicalKeyboardKey.tab);
        await t.pump();
        expect(
          t.widgetList<Ring>(find.byType(Ring)).where((r) => r.shown),
          hasLength(1),
        );
      },
    );

    testWidgets(
      'a screen reader hears each step as one: its name and where it stands, the step now selected, a done one a button',
      (t) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(
          _on(GlassStepProgress(steps: names, index: 2, onStepPressed: (_) {})),
        );
        expect(
          t.getSemantics(find.text('Cart')),
          matchesSemantics(
            label: 'Cart',
            value: '1 of 4',
            isButton: true,
            hasTapAction: true,
            hasFocusAction: true,
            isFocusable: true,
            hasEnabledState: true,
            isEnabled: true,
          ),
        );
        expect(
          t.getSemantics(find.text('Payment')),
          matchesSemantics(
            label: 'Payment',
            value: '3 of 4',
            hasSelectedState: true,
            isSelected: true,
          ),
        );
        expect(
          t.getSemantics(find.text('Done')),
          matchesSemantics(
            label: 'Done',
            value: '4 of 4',
            hasSelectedState: false,
          ),
        );
        handle.dispose();
      },
    );
  });

  group('redacted', () {
    Widget card({bool redacted = true}) => _on(
      Center(
        child: GlassRedacted(
          redacted: redacted,
          semanticLabel: 'Loading',
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Night market',
                style: TextStyle(fontSize: 17, color: Color(0xFF000000)),
              ),
              RawImage(width: 44, height: 44),
            ],
          ),
        ),
      ),
    );

    testWidgets(
      'a line of words becomes a block from its capitals to its baseline, a picture one as big as it is',
      (t) async {
        await ready(t);
        await t.pumpWidget(card());
        final seen = await see(t),
            baseline = _baseline(t, 'Night market'),
            picture = t.getRect(find.byType(RawImage));
        // The words' colour at 16 % on the page: 203.
        expect(seen.at(baseline + const Offset(5, -6)), closeTo(203, 3));
        expect(seen.at(baseline + const Offset(5, -13)), greaterThan(238));
        expect(seen.at(baseline + const Offset(5, 2)), greaterThan(238));
        expect(seen.at(picture.center), closeTo(203, 3));
        expect(
          seen.at(picture.topLeft + const Offset(.5, .5)),
          closeTo(203, 3),
        );
      },
    );

    testWidgets('not redacted, it is its child as it is', (t) async {
      await ready(t);
      await t.pumpWidget(card(redacted: false));
      final seen = await see(t), baseline = _baseline(t, 'Night market');
      expect(seen.at(baseline + const Offset(5, -6)), lessThan(40));
    });

    testWidgets('a screen reader hears only its label while redacted', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      await t.pumpWidget(card());
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      expect(find.bySemanticsLabel('Night market'), findsNothing);
      await t.pumpWidget(card(redacted: false));
      expect(find.bySemanticsLabel('Night market'), findsOneWidget);
      expect(find.bySemanticsLabel('Loading'), findsNothing);
      semantics.dispose();
    });
  });
}
