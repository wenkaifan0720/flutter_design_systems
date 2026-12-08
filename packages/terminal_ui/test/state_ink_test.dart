// An app's plain side gives a part's line its width and shape in every state,
// but an error or a part turned off keeps Terminal's own ink on that line, as
// Material's InputDecorator keeps its error colour under a plain border. Only
// a side that answers the state itself (a WidgetStateProperty) replaces the
// ink. So a plain 2 px side in the theme, in the state, draws exactly as a
// side that is the state's ink at 2 px in that state and the plain colour
// otherwise.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

import 'faces.dart';
import 'support/plain_page.dart';

const Color _grey = Color(0xFF808080);
const Widget _blank = SizedBox(width: 9, height: 9);
final GlobalKey _shot = GlobalKey();

typedef _Case = ({
  String name,
  WidgetState state,
  Widget part,
  TermComponentThemes Function(TermStyle style) themed,
});

final List<_Case> _cases = [
  (
    name: 'a checkbox turned off',
    state: WidgetState.disabled,
    part: const TermCheckbox(value: false, onChanged: null),
    themed: (s) => TermComponentThemes(checkbox: s),
  ),
  (
    name: 'a checkbox in error',
    state: WidgetState.error,
    part: TermCheckbox(value: false, onChanged: (_) {}, isError: true),
    themed: (s) => TermComponentThemes(checkbox: s),
  ),
  (
    name: 'a radio turned off',
    state: WidgetState.disabled,
    part: const TermRadio<int>(value: 1, groupValue: 0, onChanged: null),
    themed: (s) => TermComponentThemes(radio: s),
  ),
  (
    name: 'a switch turned off',
    state: WidgetState.disabled,
    part: const TermSwitch(value: false, onChanged: null),
    themed: (s) => TermComponentThemes(switchTheme: s),
  ),
  (
    name: 'a button turned off',
    state: WidgetState.disabled,
    part: const TermButton(label: _blank, onPressed: null),
    themed: (s) => TermComponentThemes(button: s),
  ),
  (
    name: 'a filled button turned off',
    state: WidgetState.disabled,
    part: const TermButton.filled(label: _blank, onPressed: null),
    themed: (s) => TermComponentThemes(filledButton: s),
  ),
  (
    name: 'an icon button turned off',
    state: WidgetState.disabled,
    part: const TermIconButton(
      glyph: _blank,
      semanticLabel: 'blank',
      onPressed: null,
    ),
    themed: (s) => TermComponentThemes(iconButton: s),
  ),
  (
    name: 'a chip turned off',
    state: WidgetState.disabled,
    part: const TermChip(label: _blank, selected: false, onSelected: null),
    themed: (s) => TermComponentThemes(chip: s),
  ),
  (
    name: 'a toggle group turned off',
    state: WidgetState.disabled,
    part: TermToggleGroup<int>(
      options: const [1, 2],
      selected: const {},
      emptySelectionAllowed: true,
      onSelectionChanged: null,
      labelOf: (v) => '$v',
      labelBuilder: (_) => _blank,
    ),
    themed: (s) => TermComponentThemes(toggleGroup: s),
  ),
  (
    name: 'a text field turned off',
    state: WidgetState.disabled,
    part: const SizedBox(
      width: 240,
      child: TermTextField(labelText: 'branch', enabled: false),
    ),
    themed: (s) => TermComponentThemes(textField: s),
  ),
  (
    name: 'a text field in error',
    state: WidgetState.error,
    part: const SizedBox(
      width: 240,
      child: TermTextField(labelText: 'branch', errorText: 'taken'),
    ),
    themed: (s) => TermComponentThemes(textField: s),
  ),
  (
    name: 'a select in error',
    state: WidgetState.error,
    part: SizedBox(
      width: 240,
      child: TermSelect<int>(
        labelText: 'env',
        value: 1,
        items: const [TermSelectItem(value: 1, label: 'one')],
        onChanged: (_) {},
        errorText: 'pick another',
      ),
    ),
    themed: (s) => TermComponentThemes(select: s),
  ),
  (
    name: 'a one-time code in error',
    state: WidgetState.error,
    part: TermOtpField(length: 4, onCompleted: (_) {}, errorText: 'wrong'),
    themed: (s) => TermComponentThemes(otpField: s),
  ),
];

Future<Uint8List> _pixels(
  WidgetTester tester,
  Widget part,
  TermThemeData data,
) async {
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: termPages,
      debugShowCheckedModeBanner: false,
      home: TermTheme(
        data: data,
        child: ColoredBox(
          color: data.background,
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: RepaintBoundary(key: _shot, child: part),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 600));
  expect(tester.takeException(), isNull);
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    image.dispose();
    return bytes.buffer.asUint8List();
  }))!;
}

void main() {
  setUpAll(loadFaces);

  for (final c in _cases) {
    testWidgets('${c.name} keeps its ink under a plain side', (tester) async {
      final base = TermThemeData.dark();
      final ink = c.state == WidgetState.error
          ? base.danger
          : base.rule.withValues(alpha: 0.6);
      final plain = TermStyle.from(
        side: const BorderSide(color: _grey, width: 2),
      );
      final answering = TermStyle(
        side: WidgetStateProperty.resolveWith(
          (states) => BorderSide(
            color: states.contains(c.state) ? ink : _grey,
            width: 2,
          ),
        ),
      );
      final kept = await _pixels(
        tester,
        c.part,
        base.copyWith(components: c.themed(plain)),
      );
      final asked = await _pixels(
        tester,
        c.part,
        base.copyWith(components: c.themed(answering)),
      );
      expect(kept.length, asked.length);
      var apart = 0;
      for (var i = 0; i < kept.length; i++) {
        if (kept[i] != asked[i]) apart++;
      }
      expect(apart, 0, reason: 'bytes that differ');
      // The side's width is the app's: the line is not Terminal's own.
      final own = await _pixels(tester, c.part, base);
      var moved = own.length != kept.length;
      for (var i = 0; !moved && i < own.length; i++) {
        moved = own[i] != kept[i];
      }
      expect(moved, isTrue, reason: "the app's side draws");
    });
  }

  testWidgets("a side that answers the state is the app's ink", (tester) async {
    final base = TermThemeData.dark();
    const blue = Color(0xFF3060FF);
    final answering = TermStyle(
      side: WidgetStateProperty.resolveWith(
        (states) => BorderSide(
          color: states.contains(WidgetState.error) ? blue : _grey,
          width: 2,
        ),
      ),
    );
    final field = const SizedBox(
      width: 240,
      child: TermTextField(labelText: 'branch', errorText: 'taken'),
    );
    final asked = await _pixels(
      tester,
      field,
      base.copyWith(components: TermComponentThemes(textField: answering)),
    );
    final blueSide = await _pixels(
      tester,
      field,
      base.copyWith(
        components: TermComponentThemes(
          textField: TermStyle.from(
            side: const BorderSide(color: blue, width: 2),
          ),
        ),
      ),
    );
    // Not the plain blue one: that would keep the danger ink.
    var blues = 0;
    for (var i = 0; i + 3 < asked.length; i += 4) {
      if (asked[i] == 0x30 && asked[i + 1] == 0x60 && asked[i + 2] == 0xFF) {
        blues++;
      }
    }
    expect(blues, greaterThan(40));
    expect(blueSide, isNot(equals(asked)));
  });
}
