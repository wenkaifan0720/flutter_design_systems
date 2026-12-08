// Every part honours its style as Material does: the part's `style`, then its
// theme style, then Terminal's own drawing. For each control family an app's
// fixedSize sizes the face, its shape and side change the drawing, a small box
// keeps a 40 target (tapTargetSize raises it, never lowers it), the theme's
// style draws as the parameter does, and right to left mirrors left to right.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'faces.dart';
import 'support/plain_page.dart';

typedef _Part = ({
  String name,
  Widget Function(TermStyle? style) build,
  TermComponentThemes Function(TermStyle style) themed,
  bool target,
  bool mirror,
  Size? fixed,
});

// A label with no ink: the face alone, the same both ways round.
const Widget _blank = SizedBox(width: 9, height: 9);

final List<_Part> _parts = [
  (
    name: 'checkbox',
    build: (s) => TermCheckbox(value: false, onChanged: (_) {}, style: s),
    themed: (s) => TermComponentThemes(checkbox: s),
    target: true,
    mirror: true,
    fixed: null,
  ),
  (
    name: 'radio',
    build: (s) =>
        TermRadio<int>(value: 1, groupValue: 0, onChanged: (_) {}, style: s),
    themed: (s) => TermComponentThemes(radio: s),
    target: true,
    mirror: true,
    fixed: null,
  ),
  (
    name: 'switch',
    build: (s) => TermSwitch(value: false, onChanged: (_) {}, style: s),
    themed: (s) => TermComponentThemes(switchTheme: s),
    target: true,
    mirror: true,
    fixed: null,
  ),
  (
    name: 'button',
    build: (s) => TermButton(label: _blank, onPressed: () {}, style: s),
    themed: (s) => TermComponentThemes(button: s),
    target: true,
    mirror: true,
    fixed: null,
  ),
  (
    name: 'filled button',
    build: (s) => TermButton.filled(label: _blank, onPressed: () {}, style: s),
    themed: (s) => TermComponentThemes(filledButton: s),
    target: true,
    mirror: true,
    fixed: null,
  ),
  (
    name: 'icon button',
    build: (s) => TermIconButton(
      glyph: _blank,
      semanticLabel: 'blank',
      onPressed: () {},
      style: s,
    ),
    themed: (s) => TermComponentThemes(iconButton: s),
    target: true,
    mirror: true,
    fixed: null,
  ),
  (
    name: 'split button',
    build: (s) => TermSplitButton(
      label: _blank,
      onPressed: () {},
      actions: [RawSplitAction(label: 'b', onPressed: () {})],
      style: s,
    ),
    themed: (s) => TermComponentThemes(splitButton: s),
    target: true,
    mirror: false,
    fixed: null,
  ),
  (
    name: 'toggle group',
    build: (s) => TermToggleGroup<int>(
      options: const [1, 2],
      selected: const {},
      emptySelectionAllowed: true,
      onSelectionChanged: (_) {},
      labelOf: (v) => '$v',
      labelBuilder: (_) => _blank,
      style: s,
    ),
    themed: (s) => TermComponentThemes(toggleGroup: s),
    target: true,
    mirror: true,
    fixed: null,
  ),
  (
    name: 'chip',
    build: (s) =>
        TermChip(label: _blank, selected: false, onSelected: (_) {}, style: s),
    themed: (s) => TermComponentThemes(chip: s),
    target: true,
    mirror: true,
    fixed: null,
  ),
  (
    name: 'tag',
    build: (s) => TermTag(label: _blank, style: s),
    themed: (s) => TermComponentThemes(tag: s),
    target: false,
    mirror: true,
    fixed: null,
  ),
  (
    name: 'badge',
    build: (s) => TermBadge(count: 3, style: s),
    themed: (s) => TermComponentThemes(badge: s),
    target: false,
    mirror: false,
    fixed: null,
  ),
  (
    name: 'key',
    build: (s) => Builder(
      builder: (context) => RawTapTargetScope(
        targets: RawTapTargets.of(context).copyWith(input: RawInput.pointer),
        child: TermKey('^K', style: s),
      ),
    ),
    themed: (s) => TermComponentThemes(key: s),
    target: false,
    mirror: false,
    fixed: null,
  ),
  (
    name: 'text field',
    build: (s) => TermTextField(labelText: 'branch', style: s),
    themed: (s) => TermComponentThemes(textField: s),
    target: true,
    mirror: false,
    fixed: const Size(200, 96),
  ),
  (
    name: 'inline text field',
    build: (s) => TermTextField.inline(style: s),
    themed: (s) => TermComponentThemes(textField: s),
    target: true,
    mirror: false,
    fixed: const Size(200, 64),
  ),
  (
    name: 'password field',
    build: (s) => TermPasswordField(labelText: 'key', style: s),
    themed: (s) => TermComponentThemes(textField: s),
    target: true,
    mirror: false,
    fixed: const Size(200, 96),
  ),
  (
    name: 'select',
    build: (s) => TermSelect<int>(
      labelText: 'env',
      value: 1,
      items: const [TermSelectItem(value: 1, label: 'one')],
      onChanged: (_) {},
      style: s,
    ),
    themed: (s) => TermComponentThemes(select: s),
    target: true,
    mirror: false,
    fixed: const Size(200, 96),
  ),
  (
    name: 'date picker',
    build: (s) => TermDatePicker(
      labelText: 'due',
      value: DateTime(2026, 12, 1),
      firstDate: DateTime(2026),
      lastDate: DateTime(2027),
      onChanged: (_) {},
      style: s,
    ),
    themed: (s) => TermComponentThemes(select: s),
    target: true,
    mirror: false,
    fixed: const Size(200, 96),
  ),
  (
    name: 'otp field',
    build: (s) => TermOtpField(length: 4, onCompleted: (_) {}, style: s),
    themed: (s) => TermComponentThemes(otpField: s),
    target: false,
    mirror: false,
    fixed: null,
  ),
  (
    name: 'tag input',
    build: (s) => TermTagInput<String>(
      labelText: 'labels',
      values: const ['a'],
      onChanged: (_) {},
      style: s,
    ),
    themed: (s) => TermComponentThemes(textField: s),
    target: false,
    mirror: false,
    fixed: const Size(200, 160),
  ),
  (
    name: 'tab bar',
    build: (s) => TermTabBar(
      tabs: const [_blank, _blank],
      selectedIndex: 0,
      onTap: (_) {},
      style: s,
    ),
    themed: (s) => TermComponentThemes(tabBar: s),
    target: true,
    mirror: false,
    fixed: null,
  ),
  (
    name: 'navigation bar',
    build: (s) => SizedBox(
      width: 300,
      child: TermNavigationBar(
        destinations: const [
          TermNavigationDestination(label: Text('runs')),
          TermNavigationDestination(label: Text('logs')),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        style: s,
      ),
    ),
    themed: (s) => TermComponentThemes(navigationBar: s),
    target: false,
    mirror: false,
    fixed: null,
  ),
  (
    name: 'slider',
    build: (s) => SizedBox(
      width: 200,
      child: TermSlider(
        value: 0.5,
        onChanged: (_) {},
        semanticLabel: 'level',
        style: s,
      ),
    ),
    themed: (s) => TermComponentThemes(slider: s),
    target: false,
    mirror: false,
    fixed: null,
  ),
  (
    name: 'range slider',
    build: (s) => SizedBox(
      width: 200,
      child: TermRangeSlider(
        values: const RawRangeValues(0.2, 0.8),
        onChanged: (_) {},
        style: s,
      ),
    ),
    themed: (s) => TermComponentThemes(slider: s),
    target: false,
    mirror: false,
    fixed: null,
  ),
  (
    name: 'rating',
    build: (s) => TermRating(
      value: 2,
      onChanged: (_) {},
      semanticLabel: 'stars',
      style: s,
    ),
    themed: (s) => TermComponentThemes(rating: s),
    target: false,
    mirror: false,
    fixed: null,
  ),
  (
    name: 'steps',
    build: (s) => TermSteps(
      steps: const [
        (label: 'build', state: TermStepState.done),
        (label: 'ship', state: TermStepState.current),
      ],
      style: s,
    ),
    themed: (s) => TermComponentThemes(steps: s),
    target: false,
    mirror: false,
    fixed: null,
  ),
  (
    name: 'avatar',
    build: (s) => TermAvatar(name: 'Mira Chen', style: s),
    themed: (s) => TermComponentThemes(avatar: s),
    target: false,
    mirror: false,
    fixed: null,
  ),
  (
    name: 'link',
    build: (s) => TermLink(label: _blank, onPressed: () {}, style: s),
    themed: (s) => TermComponentThemes(link: s),
    target: true,
    mirror: true,
    fixed: null,
  ),
];

const Key _shot = Key('shot');

// Parts with no outline to shape: their docs say `shape` and `side` don't
// apply.
const Set<String> _unshaped = {'rating', 'steps'};

Widget _host(
  Widget child, {
  TermThemeData? theme,
  TextDirection direction = TextDirection.ltr,
}) {
  final data = theme ?? TermThemeData.dark();
  return WidgetsApp(
    color: const Color(0xFF000000),
    pageRouteBuilder: termPages,
    debugShowCheckedModeBanner: false,
    home: TermTheme(
      data: data,
      child: Directionality(
        textDirection: direction,
        child: ColoredBox(
          color: data.background,
          child: Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: RepaintBoundary(key: _shot, child: child),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _pump(WidgetTester tester, Widget app) async {
  await tester.pumpWidget(app);
  await tester.pump(const Duration(milliseconds: 600));
  expect(tester.takeException(), isNull);
}

typedef _Shot = ({ByteData bytes, int width, int height});

Future<_Shot> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    final shot = (bytes: bytes, width: image.width, height: image.height);
    image.dispose();
    return shot;
  }))!;
}

/// The share of pixels that differ between [a] and [b] (b mirrored when
/// [mirror]), or 1 when their sizes differ.
double _apart(_Shot a, _Shot b, {bool mirror = false}) {
  if (a.width != b.width || a.height != b.height) return 1;
  var off = 0;
  for (var y = 0; y < a.height; y++) {
    for (var x = 0; x < a.width; x++) {
      final i = (y * a.width + x) * 4;
      final j = (y * a.width + (mirror ? a.width - 1 - x : x)) * 4;
      var d = 0;
      for (var c = 0; c < 4; c++) {
        d += (a.bytes.getUint8(i + c) - b.bytes.getUint8(j + c)).abs();
      }
      if (d > 24) off++;
    }
  }
  return off / (a.width * a.height);
}

Size _size(WidgetTester tester) => tester.getSize(find.byKey(_shot));

final TermStyle _shaped = TermStyle.from(
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  ),
  side: const BorderSide(color: Color(0xFFE3C46F), width: 2),
);

void main() {
  setUpAll(loadFaces);

  for (final part in _parts) {
    group(part.name, () {
      testWidgets('fixedSize sizes its face', (tester) async {
        final fixed = part.fixed ?? const Size(72, 48);
        await _pump(
          tester,
          _host(part.build(TermStyle.from(fixedSize: fixed))),
        );
        final size = _size(tester);
        expect(size.width, greaterThanOrEqualTo(fixed.width));
        expect(size.height, greaterThanOrEqualTo(fixed.height));
        if (part.fixed != null) {
          // A field as wide as the app asks, not as its row.
          expect(size.width, lessThan(fixed.width + 1));
        }
      });

      testWidgets(
        'shape and side change its drawing',
        skip: _unshaped.contains(part.name),
        (tester) async {
          await _pump(tester, _host(part.build(null)));
          final plain = await _pixels(tester);
          await _pump(tester, _host(part.build(_shaped)));
          final shaped = await _pixels(tester);
          expect(_apart(plain, shaped), greaterThan(0.005));
        },
      );

      testWidgets('a small box keeps a 40 target', skip: !part.target, (
        tester,
      ) async {
        await _pump(
          tester,
          _host(part.build(TermStyle.from(fixedSize: const Size(16, 16)))),
        );
        final size = _size(tester);
        expect(size.width, greaterThanOrEqualTo(40));
        expect(size.height, greaterThanOrEqualTo(40));
      });

      testWidgets('tapTargetSize raises its target', skip: !part.target, (
        tester,
      ) async {
        await _pump(
          tester,
          _host(part.build(TermStyle.from(tapTargetSize: const Size(56, 56)))),
        );
        final size = _size(tester);
        expect(size.width, greaterThanOrEqualTo(56));
        expect(size.height, greaterThanOrEqualTo(56));
      });

      testWidgets('the theme style draws as the parameter does', (
        tester,
      ) async {
        final style = TermStyle.from(
          fixedSize: part.fixed ?? const Size(64, 44),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          side: const BorderSide(color: Color(0xFFE3C46F), width: 2),
        );
        await _pump(tester, _host(part.build(style)));
        final given = await _pixels(tester);
        await _pump(
          tester,
          _host(
            part.build(null),
            theme: TermThemeData.dark().copyWith(
              components: part.themed(style),
            ),
          ),
        );
        final themed = await _pixels(tester);
        expect(_apart(given, themed), 0);
        // The parameter wins over the theme.
        final wider = Size(
          (part.fixed?.width ?? 64) + 32,
          part.fixed?.height ?? 44,
        );
        await _pump(
          tester,
          _host(
            part.build(TermStyle.from(fixedSize: wider)),
            theme: TermThemeData.dark().copyWith(
              components: part.themed(style),
            ),
          ),
        );
        expect(_size(tester).width, greaterThanOrEqualTo(wider.width));
      });

      testWidgets('right to left mirrors left to right', skip: !part.mirror, (
        tester,
      ) async {
        final style = TermStyle.from(
          fixedSize: const Size(64, 40),
          corners: const RawCorners.only(topStart: RawCorner.large),
          side: const BorderSide(color: Color(0xFFE3C46F), width: 2),
        );
        await _pump(tester, _host(part.build(style)));
        final ltr = await _pixels(tester);
        await _pump(
          tester,
          _host(part.build(style), direction: TextDirection.rtl),
        );
        final rtl = await _pixels(tester);
        expect(_apart(ltr, rtl, mirror: true), lessThan(0.01));
        expect(_apart(ltr, rtl), greaterThan(0.005));
      });
    });
  }
}
