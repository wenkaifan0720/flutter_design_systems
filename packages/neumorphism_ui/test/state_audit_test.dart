import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support/painted.dart';
import 'support/plain_page.dart';

// The state audit's findings on Neumorphism: no moulded part answered the
// pointer; a checkbox's press barely showed; a radio's chosen dot was small.
// A state is depth here: a face swells off the wall under the pointer (the
// wide pair of the keyboard's lift, round the face and never on it), a socket
// or a well goes part of the way to its focus, and nothing is tinted.

const _frame = ValueKey('frame');
const _away = Offset(799, 599);

void _hit() {}

Widget _app(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: neumorphicPages,
  home: NeumorphicTheme(
    data: brightness == Brightness.dark
        ? NeumorphicThemeData.dark()
        : NeumorphicThemeData.light(),
    child: Directionality(
      textDirection: direction,
      child: Builder(
        builder: (context) => Align(
          alignment: Alignment.topCenter,
          // The wall inside the frame: a state is measured on it.
          child: RepaintBoundary(
            key: _frame,
            child: ColoredBox(
              color: context.neumorphicTheme.colors.background,
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [child],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

void _oneToOne(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(800, 600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: _away);
  addTearDown(mouse.removePointer);
  return mouse;
}

Future<Uint8List> _shot(WidgetTester tester) =>
    paintedPixels(tester, find.byKey(_frame));

/// [box], a place on the screen, in the frame's own pixels.
Rect _inFrame(WidgetTester tester, Rect box) =>
    box.shift(-tester.getTopLeft(find.byKey(_frame)));

/// How many of [region]'s pixels moved more than 8 levels between two shots
/// of the frame, how far they moved in all, and how much darker they are.
({int moved, int total, int darker}) _moved(
  WidgetTester tester,
  Uint8List rest,
  Uint8List now,
  Rect region,
) {
  // A frame a fraction of a pixel wide is shot a whole pixel wider.
  final width = tester.getSize(find.byKey(_frame)).width.ceil();
  final height = rest.length ~/ 4 ~/ width;
  var moved = 0;
  var total = 0;
  var darker = 0;
  for (var y = region.top.floor(); y < region.bottom.ceil(); y++) {
    if (y < 0 || y >= height) continue;
    for (var x = region.left.floor(); x < region.right.ceil(); x++) {
      if (x < 0 || x >= width) continue;
      final i = 4 * (y * width + x);
      var most = 0;
      for (var k = 0; k < 3; k++) {
        final d = rest[i + k] - now[i + k];
        darker += d;
        total += d.abs();
        if (d.abs() > most) most = d.abs();
      }
      if (most > 8) moved++;
    }
  }
  return (moved: moved, total: total, darker: darker);
}

/// The frame at rest, with the pointer [at] a place, and held there.
Future<({Uint8List rest, Uint8List hover, Uint8List held})> _point(
  WidgetTester tester,
  Offset at,
) async {
  await tester.pumpAndSettle();
  final rest = await _shot(tester);
  final mouse = await _mouse(tester);
  await mouse.moveTo(at);
  await tester.pumpAndSettle();
  final hover = await _shot(tester);
  await mouse.down(at);
  await tester.pumpAndSettle();
  final held = await _shot(tester);
  await mouse.moveTo(_away);
  await mouse.up();
  await tester.pumpAndSettle();
  expect(await _shot(tester), rest, reason: 'the part stayed up after it');
  return (rest: rest, hover: hover, held: held);
}

void main() {
  // What presses swells: its face is found by its words, eight pixels in
  // from its start.
  final faces = <String, (Widget Function(), Finder Function())>{
    'a button': (
      () => const NeumorphicButton(onPressed: _hit, child: Text('Save')),
      () => find.byType(NeumorphicButton),
    ),
    'a filled button': (
      () => const NeumorphicButton.filled(onPressed: _hit, child: Text('Go')),
      () => find.byType(NeumorphicButton),
    ),
    'a chip': (
      () => const NeumorphicChip(label: Text('Quiet'), onPressed: _hit),
      () => find.byType(NeumorphicChip),
    ),
    'a round button': (
      () => const NeumorphicRoundButton(
        Icon(NeumorphicGlyphs.plus),
        semanticLabel: 'Add',
        onPressed: _hit,
      ),
      () => find.byType(NeumorphicRoundButton),
    ),
    'a list row': (
      () => const NeumorphicListTile(title: Text('Profile'), onPressed: _hit),
      () => find.byType(NeumorphicListTile),
    ),
  };

  for (final MapEntry(key: name, value: (build, part)) in faces.entries) {
    for (final brightness in Brightness.values) {
      for (final direction in TextDirection.values) {
        testWidgets('$name swells under the pointer, untinted '
            '(${brightness.name}, ${direction.name})', (tester) async {
          _oneToOne(tester);
          await tester.pumpWidget(
            _app(build(), brightness: brightness, direction: direction),
          );
          final box = tester.getRect(part());
          final shots = await _point(tester, box.center);
          final hover = paintedChange(shots.rest, shots.hover);
          expect(
            hover,
            showsOnThePart,
            reason: '$name under the pointer: $hover',
          );
          // The swell lies round the face: the wall beside it moves and the
          // face itself keeps every pixel, so it is no tint.
          final label = find.descendant(
            of: part(),
            matching: find.byWidgetPredicate((w) => w is Text || w is Icon),
          );
          final inside = _inFrame(
            tester,
            tester.getRect(label.first),
          ).inflate(2);
          expect(
            _moved(tester, shots.rest, shots.hover, inside).moved,
            0,
            reason: '$name: its face changed under the pointer',
          );
          // A press is the inset, another thing than the swell.
          expect(
            paintedChange(shots.hover, shots.held),
            showsOnThePart,
            reason: '$name held reads as it does under the pointer',
          );
        });
      }
    }
  }

  for (final direction in TextDirection.values) {
    testWidgets('the swell throws its shade away from the light '
        '(${direction.name})', (tester) async {
      _oneToOne(tester);
      await tester.pumpWidget(
        _app(
          const NeumorphicButton(onPressed: _hit, child: Text('Save')),
          direction: direction,
        ),
      );
      final box = tester.getRect(find.byType(NeumorphicButton));
      final shots = await _point(tester, box.center);
      final face = _inFrame(tester, box);
      final left = _moved(
        tester,
        shots.rest,
        shots.hover,
        Rect.fromLTRB(face.left - 14, face.top, face.left - 2, face.bottom),
      );
      final right = _moved(
        tester,
        shots.rest,
        shots.hover,
        Rect.fromLTRB(face.right + 2, face.top, face.right + 14, face.bottom),
      );
      // The light stands at the top start: the shade falls to the end.
      final (shaded, lit) = direction == TextDirection.ltr
          ? (right, left)
          : (left, right);
      expect(
        shaded.darker,
        greaterThan(lit.darker),
        reason: 'shade ${shaded.darker}, light ${lit.darker}',
      );
      expect(shaded.darker, greaterThan(0));
    });
  }

  testWidgets('the swell stops short of the keyboard lift', (tester) async {
    _oneToOne(tester);
    await tester.pumpWidget(
      _app(const NeumorphicButton(onPressed: _hit, child: Text('Save'))),
    );
    final box = tester.getRect(find.byType(NeumorphicButton));
    final shots = await _point(tester, box.center);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final focus = paintedChange(shots.rest, await _shot(tester));
    final hover = paintedChange(shots.rest, shots.hover);
    expect(
      focus.strong,
      greaterThan(hover.strong * 1.5),
      reason: 'focus $focus, hover $hover',
    );
  });

  testWidgets('a disabled button stays as it is under the pointer', (
    tester,
  ) async {
    _oneToOne(tester);
    await tester.pumpWidget(_app(const NeumorphicButton(child: Text('Save'))));
    await tester.pumpAndSettle();
    final rest = await _shot(tester);
    final mouse = await _mouse(tester);
    await mouse.moveTo(tester.getCenter(find.byType(NeumorphicButton)));
    await tester.pumpAndSettle();
    expect(await _shot(tester), rest);
  });

  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets('a checkbox deepens under the pointer and goes right in '
          'while held (${brightness.name}, ${direction.name})', (tester) async {
        _oneToOne(tester);
        await tester.pumpWidget(
          _app(
            NeumorphicCheckbox(
              value: false,
              semanticLabel: 'Agree',
              onChanged: (_) {},
            ),
            brightness: brightness,
            direction: direction,
          ),
        );
        final target = tester.getRect(find.byType(NeumorphicCheckbox));
        final shots = await _point(tester, target.center);
        final box = _inFrame(tester, target);
        final all = _inFrame(tester, target.inflate(24));
        final hover = _moved(tester, shots.rest, shots.hover, box);
        final held = _moved(tester, shots.rest, shots.held, box);
        expect(
          hover.moved,
          greaterThan(40),
          reason: 'under the pointer: ${hover.moved}',
        );
        // The socket goes down; nothing rises round it.
        expect(
          _moved(tester, shots.rest, shots.hover, all).moved,
          hover.moved,
          reason: 'the wall round the box moved',
        );
        expect(
          held.total,
          greaterThan(hover.total * 1.5),
          reason: 'held ${held.total}, under the pointer ${hover.total}',
        );
        expect(held.moved, greaterThan(250), reason: 'held: ${held.moved}');
      });
    }
  }

  for (final brightness in Brightness.values) {
    testWidgets("a switch's thumb starts to rise under the pointer "
        '(${brightness.name})', (tester) async {
      _oneToOne(tester);
      await tester.pumpWidget(
        _app(
          NeumorphicSwitch(
            value: false,
            semanticLabel: 'Alerts',
            onChanged: (_) {},
          ),
          brightness: brightness,
        ),
      );
      final box = tester.getRect(find.byType(NeumorphicSwitch));
      final shots = await _point(tester, box.center);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focus = paintedChange(shots.rest, await _shot(tester));
      final hover = paintedChange(shots.rest, shots.hover);
      expect(hover.any, greaterThan(0), reason: 'under the pointer: $hover');
      expect(hover.most, greaterThan(24), reason: 'under the pointer: $hover');
      expect(
        focus.any,
        greaterThan(hover.any),
        reason: 'focus $focus, under the pointer $hover',
      );
    });

    testWidgets("a field's well deepens under the pointer "
        '(${brightness.name})', (tester) async {
      _oneToOne(tester);
      await tester.pumpWidget(
        _app(
          const NeumorphicTextField(labelText: 'Name'),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      final rest = await _shot(tester);
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(find.byType(EditableText)));
      await tester.pumpAndSettle();
      final well = _inFrame(tester, tester.getRect(find.byType(EditableText)));
      final hover = _moved(tester, rest, await _shot(tester), well.inflate(16));
      expect(
        hover.moved,
        greaterThan(300),
        reason: 'under the pointer: ${hover.moved}',
      );
    });
  }

  testWidgets("a slider's thumb swells under the pointer, not its track", (
    tester,
  ) async {
    _oneToOne(tester);
    await tester.pumpWidget(
      _app(
        NeumorphicSlider(semanticLabel: 'Volume', value: .5, onChanged: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
    final rest = await _shot(tester);
    final box = tester.getRect(find.byType(NeumorphicSlider));
    final mouse = await _mouse(tester);
    await mouse.moveTo(box.centerLeft + const Offset(40, 0));
    await tester.pumpAndSettle();
    expect(await _shot(tester), rest, reason: 'on the track');
    await mouse.moveTo(box.center);
    await tester.pumpAndSettle();
    final hover = paintedChange(rest, await _shot(tester));
    expect(hover.most, greaterThan(24), reason: 'on the thumb: $hover');
    await mouse.moveTo(_away);
    await tester.pumpAndSettle();
    expect(await _shot(tester), rest, reason: 'after the pointer left');
  });

  for (final brightness in Brightness.values) {
    testWidgets("a radio's chosen dot is a bead half its socket wide "
        '(${brightness.name})', (tester) async {
      _oneToOne(tester);
      await tester.pumpWidget(
        _app(
          NeumorphicRadioGroup<int>(
            semanticLabel: 'Delivery',
            value: 0,
            options: const [
              NeumorphicRadio(0, label: Text('Standard')),
              NeumorphicRadio(1, label: Text('Express')),
            ],
            onChanged: (_) {},
          ),
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      final pixels = await _shot(tester);
      final pigment = tester
          .element(find.text('Standard'))
          .neumorphicTheme
          .colors
          .accent;
      final (r, g, b) = (
        (pigment.r * 255).round(),
        (pigment.g * 255).round(),
        (pigment.b * 255).round(),
      );
      var bead = 0;
      for (var i = 0; i < pixels.length; i += 4) {
        if ((pixels[i] - r).abs() < 6 &&
            (pixels[i + 1] - g).abs() < 6 &&
            (pixels[i + 2] - b).abs() < 6) {
          bead++;
        }
      }
      // A 12 px bead is 113 px, its rim blended into the socket; the 10 px dot
      // it was, 79.
      expect(bead, greaterThan(75), reason: '$bead px of pigment');
    });
  }
}
