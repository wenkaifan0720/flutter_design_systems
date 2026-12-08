// The 12-01 rule on Studio: an app's size and shape reach every control's face, by the style parameter and by the
// part's theme slot; a small box keeps the touch floor's target (40); right to left draws the same size.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

import 'support/plain_page.dart';

const _ground = Color(0xFFFF00FF);
const _shot = Key('shot');
const _part = Key('part');

typedef _Family = ({
  String name,
  Size fixed,
  // Whether the family reads an outline (side, shape, radius) of its own.
  bool shaped,
  // Whether it is a choice whose box a finger presses.
  bool choice,
  StudioComponentThemes Function(StudioComponentThemes t, StudioStyle s) theme,
  Widget Function(StudioStyle? style) build,
});

final List<_Family> _families = [
  (
    name: 'checkbox',
    fixed: const Size.square(28),
    shaped: true,
    choice: true,
    theme: (t, s) => t.copyWith(checkbox: s),
    build: (s) => StudioCheckbox(
      value: true,
      onChanged: (_) {},
      semanticLabel: 'Done',
      style: s,
    ),
  ),
  (
    name: 'radio',
    fixed: const Size.square(28),
    shaped: true,
    choice: true,
    theme: (t, s) => t.copyWith(radio: s),
    build: (s) => StudioRadio<String>(
      value: 'day',
      groupValue: 'day',
      onChanged: (_) {},
      semanticLabel: 'Day',
      style: s,
    ),
  ),
  (
    name: 'switch',
    fixed: const Size(60, 32),
    shaped: true,
    choice: true,
    theme: (t, s) => t.copyWith(switchTheme: s),
    build: (s) => StudioSwitch(
      value: true,
      onChanged: (_) {},
      semanticLabel: 'Sync',
      style: s,
    ),
  ),
  (
    name: 'chip',
    fixed: const Size.fromHeight(40),
    shaped: true,
    choice: true,
    theme: (t, s) => t.copyWith(chip: s),
    build: (s) => StudioChip(
      label: const Text('Live'),
      selected: true,
      onSelected: (_) {},
      style: s,
    ),
  ),
  (
    name: 'text field',
    fixed: const Size.fromHeight(60),
    shaped: true,
    choice: false,
    theme: (t, s) => t.copyWith(textField: s),
    build: (s) => SizedBox(
      width: 240,
      child: StudioTextField(hintText: 'Search', style: s),
    ),
  ),
  (
    name: 'rating',
    fixed: const Size.fromHeight(40),
    shaped: true,
    choice: true,
    theme: (t, s) => t.copyWith(rating: s),
    build: (s) => StudioRating(
      value: 3,
      onChanged: (_) {},
      semanticLabel: 'Rating',
      style: s,
    ),
  ),
  (
    name: 'fader',
    fixed: const Size.fromHeight(48),
    shaped: true,
    choice: false,
    theme: (t, s) => t.copyWith(fader: s),
    build: (s) => SizedBox(
      width: 240,
      child: StudioFader(
        value: .5,
        onChanged: (_) {},
        semanticLabel: 'Level',
        style: s,
      ),
    ),
  ),
  (
    name: 'range fader',
    fixed: const Size.fromHeight(56),
    shaped: true,
    choice: false,
    theme: (t, s) => t.copyWith(fader: s),
    build: (s) => SizedBox(
      width: 240,
      child: StudioRangeFader(
        values: const StudioRangeValues(.2, .7),
        onChanged: (_) {},
        style: s,
      ),
    ),
  ),
  (
    name: 'meter',
    fixed: const Size.fromHeight(20),
    shaped: true,
    choice: false,
    theme: (t, s) => t.copyWith(meter: s),
    build: (s) => SizedBox(
      width: 240,
      child: StudioMeter(level: .6, semanticLabel: 'Input', style: s),
    ),
  ),
  (
    name: 'knob',
    fixed: const Size.square(60),
    shaped: false,
    choice: false,
    theme: (t, s) => t.copyWith(knob: s),
    build: (s) => StudioKnob(
      value: .4,
      onChanged: (_) {},
      semanticLabel: 'Gain',
      style: s,
    ),
  ),
  (
    name: 'list tile',
    fixed: const Size.fromHeight(64),
    shaped: true,
    choice: false,
    theme: (t, s) => t.copyWith(listTile: s),
    build: (s) => SizedBox(
      width: 300,
      child: StudioListTile(title: const Text('Inbox'), onTap: () {}, style: s),
    ),
  ),
  (
    name: 'lamp',
    fixed: const Size.square(16),
    shaped: false,
    choice: false,
    theme: (t, s) => t.copyWith(lamp: s),
    build: (s) => StudioLamp(on: true, style: s),
  ),
];

// The families whose face is one surface, measured by its box.
const _single = {'checkbox', 'radio'};

StudioStyle _sized(_Family f) =>
    StudioStyle(fixedSize: WidgetStatePropertyAll(f.fixed));

const _round = StudioStyle(
  borderRadius: WidgetStatePropertyAll(BorderRadius.all(Radius.circular(12))),
  side: WidgetStatePropertyAll(BorderSide(color: Color(0xFF3060FF), width: 2)),
);

Widget _host(
  Widget child, {
  StudioThemeData? theme,
  TextDirection direction = TextDirection.ltr,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: studioPages,
  debugShowCheckedModeBanner: false,
  home: StudioTheme(
    data: theme ?? StudioThemeData.light(),
    child: Directionality(
      textDirection: direction,
      child: ColoredBox(
        color: _ground,
        child: Center(
          child: RepaintBoundary(
            key: _shot,
            child: ColoredBox(
              color: _ground,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: KeyedSubtree(key: _part, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<Uint8List> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  final shot = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = await image.toByteData(
      format: ui.ImageByteFormat.rawStraightRgba,
    );
    final out = bytes!.buffer.asUint8List(
      bytes.offsetInBytes,
      bytes.lengthInBytes,
    );
    image.dispose();
    return Uint8List.fromList(out);
  });
  return shot!;
}

bool _same(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

void main() {
  Future<Uint8List> shoot(
    WidgetTester tester,
    Widget part, {
    StudioThemeData? theme,
    TextDirection direction = TextDirection.ltr,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 600);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_host(part, theme: theme, direction: direction));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    return _pixels(tester);
  }

  StudioThemeData themed(_Family f, StudioStyle s) {
    final base = StudioThemeData.light();
    return base.copyWith(components: f.theme(base.components, s));
  }

  for (final f in _families) {
    group(f.name, () {
      testWidgets(
        "an app's fixed size changes the part, by parameter and by theme",
        (tester) async {
          final own = await shoot(tester, f.build(null));
          final ownSize = tester.getSize(find.byKey(_part));
          final byParameter = await shoot(tester, f.build(_sized(f)));
          final parameterSize = tester.getSize(find.byKey(_part));
          final byTheme = await shoot(
            tester,
            f.build(null),
            theme: themed(f, _sized(f)),
          );
          final seen = 'own $ownSize, by parameter $parameterSize';
          expect(_same(own, byParameter), isFalse, reason: seen);
          expect(_same(own, byTheme), isFalse, reason: seen);
          expect(_same(byParameter, byTheme), isTrue, reason: seen);
          if (_single.contains(f.name)) {
            final face = tester.getSize(
              find
                  .descendant(
                    of: find.byKey(_part),
                    matching: find.byType(AnimatedStudioSurface),
                  )
                  .first,
            );
            expect(face, f.fixed);
          }
        },
      );

      if (f.shaped) {
        testWidgets(
          "an app's radius and side change the part, by parameter and by theme",
          (tester) async {
            final own = await shoot(tester, f.build(null));
            final byParameter = await shoot(tester, f.build(_round));
            final byTheme = await shoot(
              tester,
              f.build(null),
              theme: themed(f, _round),
            );
            expect(_same(own, byParameter), isFalse);
            expect(_same(own, byTheme), isFalse);
            expect(_same(byParameter, byTheme), isTrue);
          },
        );
      }

      testWidgets('right to left keeps the size', (tester) async {
        await shoot(tester, f.build(_sized(f)));
        final ltr = tester.getSize(find.byKey(_part));
        await shoot(tester, f.build(_sized(f)), direction: TextDirection.rtl);
        expect(tester.getSize(find.byKey(_part)), ltr);
      });
    });
  }

  // A box 24 high: square for a choice's box, its own width for the rest.
  const small = {
    'checkbox': Size.square(24),
    'radio': Size.square(24),
    'switch': Size(44, 24),
  };
  for (final f in _families.where((f) => f.choice)) {
    testWidgets('a ${f.name} keeps a 40 target under a finger at a 24 box', (
      tester,
    ) async {
      final box = small[f.name] ?? const Size.fromHeight(24);
      for (final style in [
        StudioStyle(fixedSize: WidgetStatePropertyAll(box)),
        // A style's tap target size raises the reach, never lowers it under
        // the floor.
        StudioStyle(
          fixedSize: WidgetStatePropertyAll(box),
          tapTargetSize: Size.zero,
        ),
      ]) {
        await tester.pumpWidget(_host(f.build(style)));
        await tester.pumpAndSettle();
        final target = tester.getSize(find.byKey(_part));
        expect(target.height, greaterThanOrEqualTo(40));
        expect(target.width, greaterThanOrEqualTo(40));
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }
}
