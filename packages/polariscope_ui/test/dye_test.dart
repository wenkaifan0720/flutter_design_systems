// The accent dye: Polariscope's own plastic is clear. A dye is a theme
// option: tinted resin on the states that carry meaning (the key ink of
// primary actions and selections, a switch that is on, a chosen radio, a
// link's underline, the focus glow, a chart's first series), its words held
// at 4.5:1 by night and by day. Neutral parts stay clear and danger keeps its
// red.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/surface.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

double _hue(Color c) => HSLColor.fromColor(c).hue;

bool _near(double a, double b, double degrees) {
  final d = (a - b).abs() % 360;
  return math.min(d, 360 - d) < degrees;
}

/// The surfaces inside [of].
List<RenderPolariscopeSurface> _in(WidgetTester tester, Finder of) => tester
    .renderObjectList<RenderPolariscopeSurface>(
      find.descendant(of: of, matching: find.byType(PolariscopeSurface)),
    )
    .toList();

/// The dye a surface draws: + moulded of the dyed resin, - its focus glow
/// alone, 0 none.
double _dyeOf(RenderPolariscopeSurface s) => s.debugUniforms[95];

Widget _dyed(Widget child, {bool day = false, PolariscopeDye? dye}) => Builder(
  builder: (context) => PolariscopeApp(
    brightness: day ? Brightness.light : Brightness.dark,
    theme: PolariscopeThemeData.day(dye: dye ?? PolariscopeDye.amber),
    darkTheme: PolariscopeThemeData.night(dye: dye ?? PolariscopeDye.amber),
    home: Center(child: child),
  ),
);

void main() {
  test('clear plastic is the default, with the field\'s own key ink', () {
    expect(PolariscopeThemeData.day().dye, PolariscopeDye.clear);
    expect(PolariscopeThemeData.night().dye.isClear, isTrue);
    expect(
      PolariscopeThemeData.day().colors.key,
      const PolariscopeColors.day().key,
    );
    expect(
      PolariscopeThemeData.night(dye: PolariscopeDye.clear).colors,
      PolariscopeThemeData.night().colors,
    );
  });

  test('any dye prints a key ink its words read on at 4.5:1, by night and '
      'by day', () {
    final dyes = [
      PolariscopeDye.amber,
      PolariscopeDye.blue,
      for (var h = 0; h < 360; h += 30)
        for (final l in [0.3, 0.5, 0.7])
          PolariscopeDye(HSLColor.fromAHSL(1, h.toDouble(), 0.8, l).toColor()),
    ];
    for (final dye in dyes) {
      for (final t in [
        PolariscopeThemeData.night(dye: dye),
        PolariscopeThemeData.day(dye: dye),
      ]) {
        final c = t.colors;
        expect(
          _contrast(c.key, c.onKey),
          greaterThanOrEqualTo(4.5),
          reason: '${dye.color} ${t.brightness}',
        );
        // The ink is the dye's own hue, not grey.
        if (HSLColor.fromColor(dye.color!).saturation > 0.3) {
          expect(
            _near(_hue(c.key), _hue(dye.color!), 12),
            isTrue,
            reason: '${dye.color} ${t.brightness}: key ${c.key}',
          );
        }
      }
    }
  });

  test('danger keeps its red under any dye', () {
    for (final dye in [PolariscopeDye.amber, PolariscopeDye.blue]) {
      expect(
        PolariscopeThemeData.day(dye: dye).colors.danger,
        PolariscopeThemeData.day().colors.danger,
      );
      expect(
        PolariscopeThemeData.night(dye: dye).colors.danger,
        PolariscopeThemeData.night().colors.danger,
      );
    }
  });

  test('a new dye brings its key ink; given colours and a given key win', () {
    final t = PolariscopeThemeData.day().copyWith(dye: PolariscopeDye.blue);
    expect(t.colors.key, PolariscopeDye.blue.inkFor(Brightness.light)!.$1);
    const own = PolariscopeColors.day();
    expect(
      PolariscopeThemeData.day()
          .copyWith(dye: PolariscopeDye.blue, colors: own)
          .colors,
      own,
    );
    const key = Color(0xFF123456);
    expect(
      PolariscopeThemeData.from(
        brightness: Brightness.light,
        key: key,
        dye: PolariscopeDye.amber,
      ).colors.key,
      key,
    );
  });

  test('a chart\'s first series is the dye; a status ink of nearly its hue '
      'steps aside', () {
    for (final dye in [PolariscopeDye.amber, PolariscopeDye.blue]) {
      for (final t in [
        PolariscopeThemeData.night(dye: dye),
        PolariscopeThemeData.day(dye: dye),
      ]) {
        final c = t.colors;
        expect(polariscopeSeriesInk(c, 0), c.key);
        final hued = [for (var i = 0; i < 5; i++) polariscopeSeriesInk(c, i)]
            .where((s) => HSLColor.fromColor(s).saturation > 0.25)
            .toList();
        for (var i = 0; i < hued.length; i++) {
          for (var j = i + 1; j < hued.length; j++) {
            expect(
              _near(_hue(hued[i]), _hue(hued[j]), 35),
              isFalse,
              reason: '$dye ${t.brightness}: ${hued[i]} and ${hued[j]}',
            );
          }
        }
      }
    }
    // Clear: the status inks in their order.
    const c = PolariscopeColors.day();
    expect(polariscopeSeriesInk(c, 1), c.info);
    expect(polariscopeSeriesInk(c, 3), c.warning);
  });

  group('the dye goes on the states that carry meaning', () {
    for (final day in [false, true]) {
      final field = day ? 'day' : 'night';
      testWidgets('a switch on is filled with the dye, and a chosen radio is '
          'moulded of the dyed resin, by $field', (tester) async {
        await tester.pumpWidget(
          _dyed(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PolariscopeSwitch(value: true, onChanged: (_) {}),
                PolariscopeSwitch(value: false, onChanged: (_) {}),
                RadioGroup<int>(
                  groupValue: 1,
                  onChanged: (_) {},
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PolariscopeRadio<int>(value: 1, label: Text('On')),
                      PolariscopeRadio<int>(value: 2, label: Text('Off')),
                    ],
                  ),
                ),
              ],
            ),
            day: day,
          ),
        );
        await tester.pump(const Duration(milliseconds: 400));
        final switches = find.byType(PolariscopeSwitch);
        final key = PolariscopeTheme.of(tester.element(switches.first))
            .colors
            .key;
        expect(_in(tester, switches.first).single.mould.print?.color, key);
        expect(_in(tester, switches.last).single.mould.print, isNull);
        expect(_dyeOf(_in(tester, switches.last).single), 0);
        final radios = find.byType(PolariscopeRadio<int>);
        expect(_dyeOf(_in(tester, radios.first).single), greaterThan(0));
        expect(_dyeOf(_in(tester, radios.last).single), 0);
      });
    }

    testWidgets('a primary key and a chosen segment print in the dye; a plain '
        'key and a card stay clear', (tester) async {
      final theme = PolariscopeThemeData.night(dye: PolariscopeDye.amber);
      await tester.pumpWidget(
        _dyed(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PolariscopeButton.primary(
                onPressed: () {},
                child: const Text('Save'),
              ),
              PolariscopeButton(onPressed: () {}, child: const Text('Later')),
              PolariscopeSegmentedButton<int>(
                options: const [
                  PolariscopeToggleOption(value: 1, label: 'Day'),
                  PolariscopeToggleOption(value: 2, label: 'Week'),
                ],
                value: 1,
                onChanged: (_) {},
              ),
              const PolariscopeCard(child: Text('Plain')),
            ],
          ),
        ),
      );
      final prints = [
        for (final s in _surfaces(tester))
          if (s.mould.print != null) s.mould.print!.color,
      ];
      expect(prints, everyElement(theme.colors.key));
      expect(prints, hasLength(greaterThanOrEqualTo(2)));
      final buttons = find.byType(PolariscopeButton);
      expect(_in(tester, buttons.last).single.mould.print, isNull);
      expect(_dyeOf(_in(tester, buttons.last).single), 0);
      expect(_dyeOf(_in(tester, find.byType(PolariscopeCard)).first), 0);
    });

    testWidgets('a link\'s underline is printed in the dye, its words in ink', (
      tester,
    ) async {
      final theme = PolariscopeThemeData.day(dye: PolariscopeDye.blue);
      await tester.pumpWidget(
        _dyed(
          PolariscopeLink(onPressed: () {}, child: const Text('Terms')),
          day: true,
          dye: PolariscopeDye.blue,
        ),
      );
      // The words as drawn (a halo of the plastic under them is drawn too).
      final styles = [
        for (final t in tester.widgetList<RichText>(
          find.descendant(
            of: find.byType(PolariscopeLink),
            matching: find.byType(RichText),
          ),
        ))
          ?t.text.style,
      ].where((x) => x.decoration == TextDecoration.underline).toList();
      expect(styles, isNotEmpty);
      final style = styles.firstWhere((x) => x.color == theme.colors.ink);
      expect(style.decorationColor, theme.colors.key);
      expect(style.color, theme.colors.ink);
    });

    testWidgets('the focus glow passes the dye; clear plastic draws none', (
      tester,
    ) async {
      for (final dye in [PolariscopeDye.amber, PolariscopeDye.clear]) {
        final node = FocusNode();
        addTearDown(node.dispose);
        await tester.pumpWidget(
          _dyed(
            PolariscopeButton(
              focusNode: node,
              onPressed: () {},
              child: const Text('Later'),
            ),
            dye: dye,
          ),
        );
        FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.alwaysTraditional;
        node.requestFocus();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        final s = _in(tester, find.byType(PolariscopeButton)).single;
        expect(
          _dyeOf(s),
          dye.isClear ? 0 : lessThan(0),
          reason: '$dye: a focus glow through the dye',
        );
      }
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic;
    });
  });
}

List<RenderPolariscopeSurface> _surfaces(WidgetTester tester) => tester
    .renderObjectList<RenderPolariscopeSurface>(find.byType(PolariscopeSurface))
    .toList();
