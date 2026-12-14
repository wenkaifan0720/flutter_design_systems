// Family-wide rules: words read on the room by night and by day, states
// draw in the light, the effects presets order from full to plain, and the
// parts hold up to the shared checks at 200 % text and in Arabic.

import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/guidelines.dart';

import 'support.dart';

double _luminance(Color c) => c.computeLuminance();

double _contrast(Color a, Color b) {
  final (x, y) = (_luminance(a), _luminance(b));
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

Color _over(Color top, Color under) => Color.alphaBlend(top, under);

void main() {
  setUpAll(loadSora);

  for (final (name, colors) in [
    ('night', HologramColors.night()),
    ('day', HologramColors.day(style: HologramDayStyle.vivid)),
    ('classic day', HologramColors.day(style: HologramDayStyle.ink)),
  ]) {
    test('$name: words read on the room and on a panel', () {
      for (final under in [colors.room, _over(colors.panel, colors.room)]) {
        expect(_contrast(colors.ink, under), greaterThanOrEqualTo(7));
        expect(_contrast(colors.inkMuted, under), greaterThanOrEqualTo(4.5));
        expect(_contrast(colors.light, under), greaterThanOrEqualTo(3));
        for (final tone in HologramTone.values) {
          expect(
            _contrast(colors.toneLight(tone), under),
            greaterThanOrEqualTo(3),
            reason: tone.name,
          );
        }
      }
    });
  }

  test('day: dense light is brighter than ink and carries dark words', () {
    for (final hue in [0.0, 60, 140, 212, 290]) {
      final c = HologramColors.day(
        hue: hue.toDouble(),
        style: HologramDayStyle.vivid,
      );
      for (final tone in [null, ...HologramTone.values]) {
        final body = c.toneCore(tone);
        // Light, not a shade: the body is far lighter than the lines' ink.
        expect(
          _luminance(body),
          greaterThan(4 * _luminance(c.toneLight(tone))),
          reason: '$hue ${tone?.name}',
        );
        expect(
          _contrast(c.onSolid, body),
          greaterThanOrEqualTo(4.5),
          reason: '$hue ${tone?.name}',
        );
      }
    }
  });

  test('classic day: dense light is the deep ink, white words on it', () {
    for (final hue in [0.0, 60, 140, 212, 290]) {
      final c = HologramColors.day(
        hue: hue.toDouble(),
        style: HologramDayStyle.ink,
      );
      expect(c.inkByDay, isTrue);
      for (final tone in [null, ...HologramTone.values]) {
        // The film's tint stays pale; the ink is the dense light.
        expect(
          _luminance(c.toneCore(tone)),
          greaterThan(4 * _luminance(c.toneLight(tone))),
          reason: '$hue ${tone?.name}',
        );
        expect(
          _contrast(c.onSolid, c.toneLight(tone)),
          greaterThanOrEqualTo(4.5),
          reason: '$hue ${tone?.name}',
        );
      }
    }
  });

  test('classic is a day: its night is the night of every palette', () {
    final night = HologramColors.night();
    expect(night.inkByDay, isFalse);
    expect(night.copyWith(dayStyle: HologramDayStyle.ink).inkByDay, isFalse);
    final light = HologramLight.of(
      HologramSurfaceKind.primary,
      const {},
      colors: night.copyWith(dayStyle: HologramDayStyle.ink),
    );
    expect(
      light,
      HologramLight.of(HologramSurfaceKind.primary, const {}, colors: night),
    );
  });

  test('classic day draws dense light and knobs in ink', () {
    final ink = HologramColors.day(style: HologramDayStyle.ink);
    final vivid = HologramColors.day(style: HologramDayStyle.vivid);
    HologramLight at(HologramSurfaceKind kind, HologramColors colors) =>
        HologramLight.of(kind, const {}, colors: colors);
    final primary = at(HologramSurfaceKind.primary, ink);
    expect(primary.inkByDay, isTrue);
    expect(primary.ink, greaterThanOrEqualTo(0.5));
    expect(primary.light, ink.light);
    // A knob is a dot of ink on a pale track; vivid draws it light.
    expect(at(HologramSurfaceKind.knob, ink).ink, greaterThanOrEqualTo(0.5));
    expect(at(HologramSurfaceKind.knob, vivid).ink, 0);
    expect(at(HologramSurfaceKind.knob, vivid).inkByDay, isFalse);
    expect(ink, isNot(vivid));
    expect(
      vivid.copyWith(dayStyle: HologramDayStyle.ink).dayStyle,
      HologramDayStyle.ink,
    );
  });

  test('a hue and chroma of their own still fit and still read', () {
    for (final hue in [0.0, 60, 140, 212, 290]) {
      final c = HologramColors.night(hue: hue.toDouble(), chroma: 0.14);
      expect(_contrast(c.light, c.room), greaterThanOrEqualTo(3));
      expect(c.light.a, 1);
    }
  });

  test('states draw in the light: more of it as a control is used', () {
    HologramLight at(Set<WidgetState> states) => HologramLight.of(
      HologramSurfaceKind.control,
      states,
      colors: HologramColors.night(),
      effects: HologramEffects.calm,
    );
    final rest = at({});
    final hover = at({WidgetState.hovered});
    final press = at({WidgetState.pressed});
    final off = at({WidgetState.disabled});
    expect(hover.edge, greaterThan(rest.edge));
    expect(press.fill, greaterThan(hover.fill));
    expect(off.edge, lessThan(rest.edge));
    expect(off.bloom, lessThan(rest.bloom));
    final focus = at({WidgetState.focused});
    expect(focus.beam, greaterThan(rest.beam));
  });

  test('the presets order from full projection to plain', () {
    const full = HologramEffects.fullProjection;
    const calm = HologramEffects.calm;
    const plain = HologramEffects.plain;
    for (final (a, b) in [(full, calm), (calm, plain)]) {
      expect(a.raster, greaterThan(b.raster));
      expect(a.bloom, greaterThan(b.bloom));
      expect(a.instability, greaterThanOrEqualTo(b.instability));
      expect(a.depth, greaterThan(b.depth));
    }
    expect(HologramEffects.lerp(full, plain, 0.5).raster, 1);
  });

  test('a theme lerps to its ends', () {
    final a = HologramThemeData.night();
    final b = HologramThemeData.day();
    expect(HologramThemeData.lerp(a, b, 0), a);
    expect(HologramThemeData.lerp(a, b, 1).colors, b.colors);
    expect(a.copyWith(), a);
  });

  for (final (name, scale, direction) in const [
    ('English', 1.0, TextDirection.ltr),
    ('large text', 2.0, TextDirection.ltr),
    ('right to left', 1.0, TextDirection.rtl),
  ]) {
    testWidgets('$name: the M1 parts pass the shared checks', (tester) async {
      tester.view
        ..physicalSize = const Size(900, 1600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: const Size(900, 1600),
            textScaler: TextScaler.linear(scale),
          ),
          child: HologramApp(
            builder: (context, child) =>
                Directionality(textDirection: direction, child: child!),
            home: const _Parts(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(checkableRoleGuideline));
      await expectLater(tester, meetsGuideline(textFieldNameGuideline));
      await expectLater(tester, meetsGuideline(tapTargetReachGuideline));
      await expectLater(tester, meetsGuideline(cursorGuideline));
      await expectLater(tester, meetsGuideline(overflowGuideline));
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  }

  testWidgets('a key and an icon key in a row share a height', (tester) async {
    for (final scale in [1.0, 2.0]) {
      await tester.pumpWidget(
        host(
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HologramButton(onPressed: () {}, child: const Text('Save')),
              HologramIconButton(
                icon: const Icon(IconData(0x41)),
                semanticLabel: 'Star',
                onPressed: () {},
              ),
            ],
          ),
          textScale: scale,
        ),
      );
      await tester.pumpAndSettle();
      if (scale == 1) {
        expect(
          tester.getSize(find.byType(HologramIconButton)).height,
          tester.getSize(find.byType(HologramButton)).height,
        );
      }
    }
  });
}

class _Parts extends StatefulWidget {
  const _Parts();

  @override
  State<_Parts> createState() => _PartsState();
}

class _PartsState extends State<_Parts> {
  bool _check = true;
  bool _switch = false;
  String _radio = 'day';
  double _slider = 0.4;
  String? _select = 'studio';
  int _tab = 0;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            HologramButton.primary(onPressed: () {}, child: const Text('Save')),
            HologramButton(onPressed: () {}, child: const Text('Draft')),
            HologramButton.text(onPressed: () {}, child: const Text('Cancel')),
            HologramIconButton(
              icon: const Icon(IconData(0x41)),
              semanticLabel: 'Star',
              onPressed: () {},
            ),
          ],
        ),
        const SizedBox(height: 16),
        const HologramTextField(labelText: 'Task', hintText: 'What now?'),
        const SizedBox(height: 16),
        HologramCheckbox(
          value: _check,
          label: const Text('Billable'),
          onChanged: (v) => setState(() => _check = v!),
        ),
        HologramSwitch(
          value: _switch,
          label: const Text('Reminders'),
          onChanged: (v) => setState(() => _switch = v),
        ),
        HologramRadioGroup<String>(
          semanticLabel: 'Group by',
          options: const [
            HologramRadioOption(value: 'day', label: 'By day'),
            HologramRadioOption(value: 'week', label: 'By week'),
          ],
          groupValue: _radio,
          onChanged: (v) => setState(() => _radio = v),
        ),
        HologramSlider(
          value: _slider,
          semanticLabel: 'Focus',
          onChanged: (v) => setState(() => _slider = v),
        ),
        const HologramProgress(value: 0.5, semanticLabel: 'Upload'),
        const SizedBox(height: 16),
        HologramSelect<String>(
          items: const [
            HologramSelectItem(value: 'studio', label: 'Studio'),
            HologramSelectItem(value: 'web', label: 'Website'),
          ],
          value: _select,
          onChanged: (v) => setState(() => _select = v),
        ),
        const SizedBox(height: 16),
        HologramTabs(
          tabs: const [Text('Today'), Text('Week')],
          selectedIndex: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            HologramChip(
              label: const Text('Studio'),
              selected: true,
              onSelected: (_) {},
            ),
            HologramChip(label: const Text('Web'), onSelected: (_) {}),
          ],
        ),
        const SizedBox(height: 16),
        HologramCard(onPressed: () {}, child: const Text('This week')),
        HologramListRow(
          title: const Text('Design review'),
          subtitle: const Text('Studio'),
          onTap: () {},
        ),
      ],
    ),
  );
}
