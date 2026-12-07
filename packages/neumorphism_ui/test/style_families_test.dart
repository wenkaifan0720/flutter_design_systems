// Every control family takes an app's style like Material does: a fixedSize and a shape from the app change what is
// drawn, a box made small keeps a 40 target, and all of it holds right to left. The style comes through the part's
// \`style:\` parameter here; the theme's slot resolves the same way (style_slots tests).
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/src/neumorphism/controls.dart'
    show NeumorphicTapSurface;

import 'support.dart';

const _stage = ValueKey('stage');

void _none() {}

typedef _Build = Widget Function(NeumorphicStyle? style);

/// The families, each with the size an app might give it and a small one under the 40 floor.
final _families = <String, (_Build, Size, Size)>{
  'checkbox': (
    (s) => NeumorphicCheckbox(
      value: true,
      semanticLabel: 'Agree',
      onChanged: (_) {},
      style: s,
    ),
    const Size(28, 28),
    const Size(20, 20),
  ),
  'radio': (
    (s) => NeumorphicRadioGroup<String>(
      semanticLabel: 'Time',
      options: const [
        NeumorphicRadio('day', label: Text('Day')),
        NeumorphicRadio('night', label: Text('Night')),
      ],
      value: 'day',
      onChanged: (_) {},
      style: s,
    ),
    const Size(28, 28),
    const Size(20, 20),
  ),
  'switch': (
    (s) => NeumorphicSwitch(
      value: true,
      semanticLabel: 'Lights',
      onChanged: (_) {},
      style: s,
    ),
    const Size(44, 28),
    const Size(30, 20),
  ),
  'button': (
    (s) =>
        NeumorphicButton(onPressed: _none, style: s, child: const Text('Open')),
    const Size(160, 40),
    const Size(80, 24),
  ),
  'icon button': (
    (s) => NeumorphicIconButton(
      const Icon(NeumorphicGlyphs.plus),
      semanticLabel: 'Add',
      onPressed: _none,
      style: s,
    ),
    const Size(28, 28),
    const Size(20, 20),
  ),
  'text field': (
    (s) => NeumorphicTextField(hintText: 'A name', style: s),
    const Size(240, 40),
    const Size(240, 24),
  ),
  'select': (
    (s) => NeumorphicSelect<String>(
      labelText: 'Space',
      options: const [NeumorphicMenuItem('quiet', label: Text('Quiet room'))],
      value: 'quiet',
      onChanged: (_) {},
      style: s,
    ),
    const Size(240, 40),
    const Size(240, 24),
  ),
  'chip': (
    (s) => NeumorphicChip(
      label: const Text('Warm white'),
      onPressed: _none,
      style: s,
    ),
    const Size(140, 40),
    const Size(100, 24),
  ),
  'tag': (
    (s) => NeumorphicTag(label: const Text('New'), style: s),
    const Size(72, 28),
    const Size(48, 18),
  ),
  'tabs': (
    (s) => NeumorphicTabBar(
      tabs: const [Text('Today'), Text('Week')],
      selectedIndex: 0,
      onChanged: (_) {},
      style: s,
    ),
    const Size(120, 40),
    const Size(80, 24),
  ),
  'segments': (
    (s) => NeumorphicSegmentedButton<String>(
      semanticLabel: 'Period',
      segments: const [
        NeumorphicButtonSegment('day', label: Text('Day')),
        NeumorphicButtonSegment('week', label: Text('Week')),
      ],
      value: 'day',
      onChanged: (_) {},
      style: s,
    ),
    const Size(96, 40),
    const Size(64, 24),
  ),
  'slider': (
    (s) => NeumorphicSlider(
      semanticLabel: 'Level',
      value: .3,
      onChanged: (_) {},
      style: s,
    ),
    const Size(28, 28),
    const Size(16, 16),
  ),
  'avatar': (
    (s) => NeumorphicAvatar('NW', name: 'Nia Walker', style: s),
    const Size(56, 56),
    const Size(24, 24),
  ),
  'badge': (
    (s) => NeumorphicBadge(
      3,
      semanticLabel: '3 unread',
      style: s,
      child: const Icon(NeumorphicGlyphs.bell),
    ),
    const Size(28, 28),
    const Size(14, 14),
  ),
  'steps': (
    (s) => NeumorphicStepProgress(
      count: 4,
      currentStep: 1,
      name: const Text('Choose a space'),
      style: s,
    ),
    const Size(28, 28),
    const Size(14, 14),
  ),
  'rating': (
    (s) => NeumorphicRating(
      semanticLabel: 'Your rating',
      value: 4,
      onChanged: (_) {},
      style: s,
    ),
    const Size(32, 32),
    const Size(16, 16),
  ),
};

NeumorphicStyle _sized(Size size) =>
    NeumorphicStyle(fixedSize: WidgetStatePropertyAll(size));

const _shaped = NeumorphicStyle(
  shape: WidgetStatePropertyAll(NeumorphicRoundedBorder(radius: 3)),
);

/// The families whose style shape cuts only the disc a press sinks round a star (the rating's stars are its glyphs):
/// read on the star's face rather than on a resting picture.
const _shapeOnPress = {'rating'};

Future<Uint8List> _shot(
  WidgetTester tester,
  Widget part,
  TextDirection direction,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(480, 320);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    neumorphicApp(
      Center(
        child: RepaintBoundary(
          key: _stage,
          child: SizedBox(width: 400, height: 240, child: Center(child: part)),
        ),
      ),
      direction: direction,
      width: 480,
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_stage),
  );
  final shot = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    image.dispose();
    return bytes.buffer.asUint8List();
  }))!;
  return shot;
}

bool _same(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

void main() {
  setUpAll(loadNeumorphicFonts);

  for (final MapEntry(key: name, value: (build, size, small))
      in _families.entries) {
    for (final direction in TextDirection.values) {
      testWidgets(
        '$name: an app\'s fixedSize changes the drawing (${direction.name})',
        (tester) async {
          final own = await _shot(tester, build(null), direction);
          final sized = await _shot(tester, build(_sized(size)), direction);
          expect(
            _same(own, sized),
            isFalse,
            reason: 'fixedSize $size drew nothing new',
          );
        },
      );

      testWidgets(
        '$name: an app\'s shape changes the drawing (${direction.name})',
        (tester) async {
          if (_shapeOnPress.contains(name)) {
            await _shot(tester, build(_shaped), direction);
            final faces = tester.widgetList<NeumorphicTapSurface>(
              find.byType(NeumorphicTapSurface),
            );
            expect(faces, isNotEmpty);
            for (final face in faces) {
              expect(face.shape, const NeumorphicRoundedBorder(radius: 3));
            }
            return;
          }
          final own = await _shot(tester, build(null), direction);
          final shaped = await _shot(tester, build(_shaped), direction);
          expect(
            _same(own, shaped),
            isFalse,
            reason: 'a 3 px corner drew nothing new',
          );
        },
      );

      testWidgets('$name: a small box keeps a 40 target (${direction.name})', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _shot(tester, build(_sized(small)), direction);
        await expectLater(
          tester,
          meetsGuideline(
            const MinimumTapTargetGuideline(size: Size(40, 40), link: ''),
          ),
        );
        handle.dispose();
      });
    }
  }
}
