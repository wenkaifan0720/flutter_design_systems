// A state cell shows its state, at idle's size: every pressed, disabled and error cell of the state matrix differs from
// idle pixel for pixel and keeps idle's size (an error may add its message below). Text fields, selects and sliders
// have no pressed look of their own, so their pressed cell is left out here as it is in the sheets; a part with no
// disabled state says so.
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
// ignore: unnecessary_import
import 'package:neumorphism_ui/src/neumorphism/helpers/part_layout.dart';

import 'palettes.dart';
import 'support.dart';
import 'support/plain_page.dart';

void _tap() {}
void _drop(Object? _) {}

const Key _part = Key('part');

typedef _Stated = ({
  Widget Function({bool enabled, String? error}) build,
  bool presses,
  bool disables,
  bool errs,
  Finder? pressAt,
});

/// [pressAt]: where the finger goes, when the part's middle is not what presses (a number field's figure).
_Stated _stated(
  Widget Function({bool enabled, String? error}) build, {
  bool presses = true,
  bool disables = true,
  bool errs = false,
  Finder? pressAt,
}) => (
  build: build,
  presses: presses,
  disables: disables,
  errs: errs,
  pressAt: pressAt,
);

Widget _host(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: neumorphicPages,
  debugShowCheckedModeBanner: false,
  builder: (context, navigator) => NeumorphicHost(
    theme: neumorphicPaletteTheme('porcelain', Brightness.light),
    darkTheme: neumorphicPaletteTheme('porcelain', Brightness.dark),
    brightness: Brightness.light,
    child: navigator!,
  ),
  home: plainPage(
    Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: KeyedSubtree(
          key: _part,
          child: RepaintBoundary(child: child),
        ),
      ),
    ),
  ),
);

Future<({Size size, List<int> rgba})> _pixels(WidgetTester tester) async {
  final box = tester.renderObject<RenderRepaintBoundary>(
    find
        .descendant(
          of: find.byKey(_part),
          matching: find.byType(RepaintBoundary),
        )
        .first,
  );
  final shot = await tester.runAsync(() async {
    final image = await box.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.buffer.asUint8List().toList();
  });
  return (size: box.size, rgba: shot!);
}

bool _same(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

Widget _wide(Widget child) => SizedBox(width: 280, child: child);

final Map<String, _Stated> _parts = {
  'NeumorphicButton': _stated(
    ({enabled = true, error}) => NeumorphicButton(
      onPressed: enabled ? _tap : null,
      child: const Text('Save'),
    ),
  ),
  'NeumorphicButton.filled': _stated(
    ({enabled = true, error}) => NeumorphicButton.filled(
      onPressed: enabled ? _tap : null,
      child: const Text('Save'),
    ),
  ),
  'NeumorphicButton.text': _stated(
    ({enabled = true, error}) => NeumorphicButton.text(
      onPressed: enabled ? _tap : null,
      child: const Text('Save'),
    ),
  ),
  'NeumorphicButton (destructive)': _stated(
    ({enabled = true, error}) => NeumorphicButton(
      isDestructiveAction: true,
      onPressed: enabled ? _tap : null,
      child: const Text('Delete'),
    ),
  ),
  'NeumorphicIconButton': _stated(
    ({enabled = true, error}) => NeumorphicIconButton(
      const Icon(NeumorphicGlyphs.close),
      semanticLabel: 'Close',
      onPressed: enabled ? _tap : null,
    ),
  ),
  'NeumorphicRoundButton': _stated(
    ({enabled = true, error}) => NeumorphicRoundButton(
      const Icon(NeumorphicGlyphs.plus),
      semanticLabel: 'Add',
      onPressed: enabled ? _tap : null,
    ),
  ),
  'NeumorphicSplitButton': _stated(
    ({enabled = true, error}) => NeumorphicSplitButton(
      label: const Text('Start'),
      onPressed: enabled ? _tap : null,
      actions: const [
        NeumorphicSplitAction(label: Text('Later'), onPressed: _tap),
      ],
    ),
  ),
  'NeumorphicChip': _stated(
    ({enabled = true, error}) => NeumorphicChip(
      label: const Text('Warm'),
      isEnabled: enabled,
      onPressed: _tap,
    ),
  ),
  'NeumorphicLink': _stated(
    ({enabled = true, error}) => NeumorphicLink(
      onPressed: enabled ? _tap : null,
      child: const Text('Details'),
    ),
  ),
  'NeumorphicCheckbox': _stated(
    ({enabled = true, error}) => NeumorphicCheckbox(
      value: false,
      semanticLabel: 'Agree',
      isError: error != null,
      onChanged: enabled ? _drop : null,
    ),
    errs: true,
  ),
  'NeumorphicSwitch': _stated(
    ({enabled = true, error}) => NeumorphicSwitch(
      value: false,
      semanticLabel: 'Lamp',
      onChanged: enabled ? _drop : null,
    ),
  ),
  'NeumorphicRadioGroup': _stated(
    ({enabled = true, error}) => NeumorphicRadioGroup<String>(
      semanticLabel: 'Room',
      value: 'a',
      options: const [
        NeumorphicRadio('a', label: Text('A')),
        NeumorphicRadio('b', label: Text('B')),
      ],
      onChanged: enabled ? _drop : null,
    ),
  ),
  'NeumorphicSegmentedButton': _stated(
    ({enabled = true, error}) => _wide(
      NeumorphicSegmentedButton<String>(
        semanticLabel: 'View',
        value: 'a',
        segments: const [
          NeumorphicButtonSegment('a', label: Text('Day')),
          NeumorphicButtonSegment('b', label: Text('Week')),
        ],
        onChanged: enabled ? _drop : null,
      ),
    ),
  ),
  'NeumorphicToggleGroup': _stated(
    ({enabled = true, error}) => _wide(
      NeumorphicToggleGroup<String>(
        semanticLabel: 'Rooms',
        selected: const {'a'},
        items: const [
          NeumorphicButtonSegment('a', label: Text('Bed')),
          NeumorphicButtonSegment('b', label: Text('Hall')),
        ],
        onChanged: enabled ? _drop : null,
      ),
    ),
  ),
  'NeumorphicRating': _stated(
    ({enabled = true, error}) => NeumorphicRating(
      semanticLabel: 'Sleep',
      value: 3,
      onChanged: _drop,
      enabled: enabled,
    ),
  ),
  'NeumorphicNumberField': _stated(
    ({enabled = true, error}) => _wide(
      NeumorphicNumberField(
        value: 2,
        unit: const Text('Lamps'),
        onChanged: enabled ? (_) => _tap() : null,
      ),
    ),
    pressAt: find.byIcon(NeumorphicGlyphs.plus),
  ),
  'NeumorphicTextField': _stated(
    ({enabled = true, error}) => _wide(
      NeumorphicTextField(
        labelText: 'Name',
        enabled: enabled,
        errorText: error,
      ),
    ),
    presses: false,
    errs: true,
  ),
  'NeumorphicPasswordField': _stated(
    ({enabled = true, error}) => _wide(
      NeumorphicPasswordField(
        labelText: 'Password',
        enabled: enabled,
        errorText: error,
      ),
    ),
    presses: false,
    errs: true,
  ),
  'NeumorphicInputGroup': _stated(
    ({enabled = true, error}) => _wide(
      NeumorphicInputGroup(
        labelText: 'Site',
        prefix: 'https://',
        enabled: enabled,
        errorText: error,
      ),
    ),
    presses: false,
    errs: true,
  ),
  'NeumorphicCombobox': _stated(
    ({enabled = true, error}) => _wide(
      NeumorphicCombobox<String>(
        labelText: 'Room',
        options: const ['Bed', 'Hall'],
        enabled: enabled,
        errorText: error,
      ),
    ),
    presses: false,
    errs: true,
  ),
  'NeumorphicSelect': _stated(
    ({enabled = true, error}) => _wide(
      NeumorphicSelect<String>(
        labelText: 'Room',
        value: 'a',
        errorText: error,
        options: const [NeumorphicMenuItem('a', label: Text('Bed'))],
        onChanged: enabled ? _drop : null,
      ),
    ),
    presses: false,
    errs: true,
  ),
  'NeumorphicSlider': _stated(
    ({enabled = true, error}) => _wide(
      NeumorphicSlider(
        semanticLabel: 'Warmth',
        value: .5,
        onChanged: enabled ? _drop : null,
      ),
    ),
    presses: false,
  ),
  'NeumorphicRangeSlider': _stated(
    ({enabled = true, error}) => _wide(
      NeumorphicRangeSlider(
        labelText: 'Comfort',
        values: const RawRangeValues(.2, .8),
        onChanged: enabled ? _drop : null,
      ),
    ),
    presses: false,
  ),
  'NeumorphicWheelPicker': _stated(
    ({enabled = true, error}) => _wide(
      NeumorphicWheelPicker<int>(
        semanticLabel: 'Lamps',
        items: const [1, 2, 3],
        value: 2,
        rows: 3,
        onChanged: enabled ? _drop : null,
      ),
    ),
    presses: false,
  ),
};

void main() {
  setUpAll(loadNeumorphicFonts);

  group('a state cell shows its state, at idle\'s size', () {
    for (final MapEntry(key: name, value: part) in _parts.entries) {
      testWidgets(name, (tester) async {
        Future<({Size size, List<int> rgba})> cell(Widget child) async {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(_host(child));
          await tester.pump(const Duration(milliseconds: 400));
          return _pixels(tester);
        }

        final idle = await cell(part.build());
        if (part.presses) {
          final finger = await tester.startGesture(
            tester.getCenter(part.pressAt ?? find.byKey(_part)),
            kind: PointerDeviceKind.touch,
          );
          await tester.pump(const Duration(milliseconds: 150));
          await tester.pump(const Duration(milliseconds: 400));
          final pressed = await _pixels(tester);
          await finger.cancel();
          await tester.pump(const Duration(milliseconds: 400));
          expect(pressed.size, idle.size, reason: 'pressed keeps idle\'s size');
          expect(
            _same(pressed.rgba, idle.rgba),
            isFalse,
            reason: 'pressed looks pressed',
          );
        }
        if (part.disables) {
          final off = await cell(part.build(enabled: false));
          expect(off.size, idle.size, reason: 'disabled keeps idle\'s size');
          expect(
            _same(off.rgba, idle.rgba),
            isFalse,
            reason: 'disabled looks disabled',
          );
        }
        if (part.errs) {
          final wrong = await cell(part.build(error: 'Required'));
          expect(wrong.size.width, idle.size.width, reason: 'error width');
          expect(
            wrong.size.height,
            greaterThanOrEqualTo(idle.size.height),
            reason: 'an error only adds below',
          );
          // The look has no error colour: a field in error keeps its face and says so in the words and mark below it.
          expect(
            _same(wrong.rgba, idle.rgba),
            isFalse,
            reason: 'error looks like an error',
          );
        }
      }, tags: ['goldens']);
    }
  });

  // A list beside its detail marks the open row: its band goes in, as a bank's chosen cell does, at idle's size; it is
  // announced selected; and choosing it keeps the row mounted, so a row chosen from the keyboard keeps its focus.
  group('a chosen list row', () {
    for (final grouped in [true, false]) {
      testWidgets(grouped ? 'in a grouped list' : 'on its own', (tester) async {
        Widget rows(bool chosen) {
          final tiles = [
            const NeumorphicListTile(
              key: Key('first'),
              title: Text('Floor lamp'),
              subtitle: Text('Living room'),
              isFirst: true,
              onPressed: _tap,
            ),
            NeumorphicListTile(
              key: const Key('chosen'),
              title: const Text('Pendants'),
              subtitle: const Text('Kitchen'),
              selected: chosen,
              onPressed: _tap,
            ),
          ];
          return _wide(
            grouped
                ? NeumorphicListSection(children: tiles)
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: NeumorphicColumn(gap: 0, children: tiles),
                  ),
          );
        }

        Future<({Size size, List<int> rgba})> cell(bool chosen) async {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(_host(rows(chosen)));
          await tester.pump(const Duration(milliseconds: 400));
          return _pixels(tester);
        }

        final idle = await cell(false);
        final chosen = await cell(true);
        expect(chosen.size, idle.size, reason: 'chosen keeps idle\'s size');
        expect(
          _same(chosen.rgba, idle.rgba),
          isFalse,
          reason: 'chosen looks chosen',
        );

        final handle = tester.ensureSemantics();
        expect(
          tester.getSemantics(find.bySemanticsLabel(RegExp('^Pendants'))),
          isSemantics(isSelected: true, isButton: true),
        );
        expect(
          tester.getSemantics(find.bySemanticsLabel(RegExp('^Floor lamp'))),
          isNot(isSemantics(isSelected: true)),
        );
        handle.dispose();

        // Focus the row, then choose it: it stays mounted and keeps its focus.
        await tester.pumpWidget(_host(rows(false)));
        final node = Focus.of(
          tester.element(
            find
                .descendant(
                  of: find.byKey(const Key('chosen')),
                  matching: find.text('Pendants'),
                )
                .first,
          ),
        );
        node.requestFocus();
        await tester.pump();
        expect(node.hasFocus, isTrue);
        await tester.pumpWidget(_host(rows(true)));
        await tester.pump(const Duration(milliseconds: 400));
        expect(node.hasFocus, isTrue, reason: 'choosing a row keeps its focus');
      }, tags: ['goldens']);
    }
  });
}
