// A state cell shows its state: for every part of
// the state matrix that an app can press, disable or mark wrong, the
// pressed, disabled and error faces keep idle's size (an error may add its
// message below: the same width, no shorter) and differ from idle pixel for
// pixel. Under a resting pointer a part answers inside its own box (a lighter
// clearing than the keyboard's focus, a press distinct from both); outside the
// parts it clears the picture is idle's own. A part that answers in its own
// drawing instead (a link's words) changes and clears nothing.
//
// A part's disabled face is the switch an app turns: `enabled: false` where
// the part has it, else a null handler. Parts with no such state say why in
// [StatePart.why].
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'palette_fixtures.dart';

import 'package:ui_core_test/ui_core_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/face.dart';
import 'package:frosted_ui/src/frosted/parts/own_pointer.dart';

void _noop() {}

void _drop(Object? _) {}

const _segments = <FrostedButtonSegment<String>>[
  FrostedButtonSegment('d', Text('Day')),
  FrostedButtonSegment('w', Text('Week')),
];

const _sizes = <FrostedSelectOption<String>>[
  FrostedSelectOption('s', Text('Small')),
  FrostedSelectOption('m', Text('Medium')),
];

const _places = <FrostedNavItem>[
  FrostedNavItem(Icon(FrostedGlyphs.house), Text('Home')),
  FrostedNavItem(Icon(FrostedGlyphs.person), Text('You')),
];

/// A part of the review's state matrix: how to build it enabled or not and
/// wrong or not, which faces it has, and why it lacks the others.
typedef StatePart = ({
  String name,
  Widget Function(bool enabled, bool error) build,
  bool press,
  bool disable,
  bool error,
  bool hover,
  String why,
});

StatePart _p(
  String name,
  Widget Function(bool enabled, bool error) build, {
  bool press = true,
  bool disable = true,
  bool error = false,
  bool hover = true,
  String why = '',
}) => (
  name: name,
  build: build,
  press: press,
  disable: disable,
  error: error,
  hover: hover,
  why: why,
);

/// Fields and selects show no press of their own: a press focuses them.
const _noPress = 'a press focuses the field; it has no pressed face';

/// A page's place is never greyed: a destination the app can't go to is one
/// it leaves out.
const _destination = 'a destination is left out, never greyed';

/// Every part an app can press, disable or mark wrong.
final stateParts = <StatePart>[
  for (final glass in [false, true])
    _p(
      'Button · ${glass ? 'glass' : 'ink'}',
      (on, _) => glass
          ? FrostedButton.glass(
              onPressed: on ? _noop : null,
              child: const Text('Book'),
            )
          : FrostedButton(
              onPressed: on ? _noop : null,
              child: const Text('Book'),
            ),
    ),
  _p(
    'Icon button',
    (on, _) => FrostedIconButton(
      const Icon(FrostedGlyphs.add),
      semanticLabel: 'Add',
      onPressed: on ? _noop : null,
    ),
  ),
  _p(
    'Button group',
    (on, _) => FrostedButtonGroup(
      items: [
        FrostedButtonGroupItem(
          label: const Text('Day'),
          onPressed: on ? _noop : null,
        ),
        FrostedButtonGroupItem(
          label: const Text('Week'),
          onPressed: on ? _noop : null,
        ),
      ],
    ),
  ),
  // The strip stands at its toggles' width; centred, the press at the
  // cell's middle lands on its middle toggle.
  _p(
    'Toggle group',
    (on, _) => Center(
      heightFactor: 1,
      child: FrostedToggleGroup<String>(
        segments: const [
          ..._segments,
          FrostedButtonSegment('m', Text('Month')),
        ],
        selected: const {'d'},
        onSelectionChanged: on ? _drop : null,
      ),
    ),
  ),
  _p(
    'Split button',
    (on, _) => FrostedSplitButton(
      label: const Text('Save'),
      onPressed: on ? _noop : null,
      actions: const [
        FrostedSplitAction(label: Text('Save as'), onPressed: _noop),
      ],
    ),
  ),
  _p(
    'Link',
    (on, _) => FrostedLink(
      'Read the terms',
      link: 'terms',
      onPressed: on ? _noop : null,
    ),
  ),
  _p(
    'Segmented button',
    (on, _) => FrostedSegmentedButton<String>(
      segments: _segments,
      value: 'd',
      label: 'Range',
      onChanged: on ? _drop : null,
    ),
  ),
  _p(
    'Chip',
    (on, _) =>
        FrostedChip(const Text('Vegan'), onPressed: _noop, isEnabled: on),
  ),
  _p(
    'Checkbox',
    (on, wrong) => FrostedCheckbox(
      value: false,
      semanticLabel: 'Agree',
      error: wrong,
      onChanged: on ? _drop : null,
    ),
    error: true,
  ),
  _p(
    'Check row',
    (on, _) => FrostedCheckRow(
      label: const Text('Agree'),
      value: false,
      onChanged: _drop,
      enabled: on,
    ),
  ),
  _p(
    'Radio group',
    (on, wrong) => FrostedRadioGroup<String>(
      labelText: 'Plan',
      value: 'a',
      options: [
        FrostedRadio('a', const Text('Monthly'), enabled: on),
        FrostedRadio('b', const Text('Yearly'), enabled: on),
      ],
      errorText: wrong ? 'Pick a plan' : null,
      onChanged: _drop,
    ),
    error: true,
  ),
  _p(
    'Choices',
    (on, _) => FrostedChoices<String>(
      semanticLabel: 'Size',
      options: _sizes,
      value: 'm',
      onChanged: on ? _drop : null,
    ),
  ),
  _p(
    'Filter chips',
    (on, _) => SizedBox(
      width: 320,
      child: FrostedFilterChipGroup<String>(
        options: const [
          FrostedFilterOption('a', Text('All')),
          FrostedFilterOption('b', Text('Some')),
        ],
        value: 'a',
        onChanged: on ? _drop : null,
      ),
    ),
  ),
  _p(
    'Switch',
    (on, _) => FrostedSwitch(
      value: false,
      semanticLabel: 'Wi-Fi',
      onChanged: on ? _drop : null,
    ),
  ),
  _p(
    'Switch row',
    (on, _) => FrostedSwitchRow(
      label: const Text('Wi-Fi'),
      value: false,
      onChanged: on ? _drop : null,
    ),
  ),
  _p(
    'Slider',
    (on, _) => SizedBox(
      width: 240,
      child: FrostedSlider(
        value: .4,
        semanticLabel: 'Volume',
        onChanged: on ? _drop : null,
      ),
    ),
    press: false,
    why: 'a press on a slider moves its value; it has no pressed face',
  ),
  _p(
    'Range slider',
    (on, _) => SizedBox(
      width: 240,
      child: FrostedRangeSlider(
        values: const RawRangeValues(.2, .7),
        onChanged: on ? _drop : null,
      ),
    ),
    press: false,
    why: 'a press on a slider moves its value; it has no pressed face',
  ),
  _p(
    'Rating',
    (on, _) => FrostedRating(
      value: 3,
      semanticLabel: 'Your rating',
      onChanged: on ? _drop : null,
    ),
    press: false,
    hover: false,
    disable: false,
    why:
        'a press on a star sets the value; it has no pressed face; with no '
        'onChanged it states the score, read only, as a display',
  ),
  _p(
    'Option',
    (on, _) => SizedBox(
      width: 280,
      child: FrostedOption(
        label: const Text('Monthly'),
        onPressed: on ? _noop : null,
      ),
    ),
  ),
  _p(
    'List tile',
    (on, _) => SizedBox(
      width: 320,
      child: FrostedListTile(
        title: const Text('Wi-Fi'),
        meta: const Text('Home'),
        onPressed: _noop,
        enabled: on,
      ),
    ),
  ),
  _p(
    'Text field',
    (on, wrong) => SizedBox(
      width: 280,
      child: FrostedTextField(
        labelText: 'Name',
        value: 'Maya',
        enabled: on,
        errorText: wrong ? 'Enter your name' : null,
      ),
    ),
    press: false,
    error: true,
    why: _noPress,
  ),
  _p(
    'Text area',
    (on, wrong) => SizedBox(
      width: 280,
      child: FrostedTextArea(
        labelText: 'Notes',
        value: 'Maya',
        enabled: on,
        errorText: wrong ? 'Too long' : null,
      ),
    ),
    press: false,
    error: true,
    why: _noPress,
  ),
  _p(
    'Password field',
    (on, wrong) => SizedBox(
      width: 280,
      child: FrostedPasswordField(
        labelText: 'Password',
        value: 'secret',
        enabled: on,
        errorText: wrong ? 'Too short' : null,
      ),
    ),
    press: false,
    error: true,
    why: _noPress,
  ),
  _p(
    'Input group',
    (on, wrong) => SizedBox(
      width: 280,
      child: FrostedInputGroup(
        labelText: 'Website',
        prefix: const Text('https://'),
        value: 'maya',
        enabled: on,
        errorText: wrong ? 'Not a site' : null,
      ),
    ),
    press: false,
    error: true,
    why: _noPress,
  ),
  _p(
    'Code field',
    (on, wrong) => SizedBox(
      width: 320,
      child: FrostedInputOtp(
        length: 4,
        labelText: 'Code',
        enabled: on,
        errorText: wrong ? 'That code has expired' : null,
      ),
    ),
    press: false,
    error: true,
    why: _noPress,
  ),
  _p(
    'Select',
    (on, wrong) => SizedBox(
      width: 280,
      child: FrostedSelect<String>(
        labelText: 'Size',
        value: 'm',
        options: _sizes,
        errorText: wrong ? 'Pick a size' : null,
        onChanged: on ? _drop : null,
      ),
    ),
    press: false,
    error: true,
    why: _noPress,
  ),
  _p(
    'Number field',
    (on, _) => FrostedNumberField(
      value: 2,
      labelText: 'Guests',
      onChanged: on ? _drop : null,
    ),
    press: false,
    why: 'its two step buttons press; the field between them does not',
  ),
  _p(
    'File upload',
    (on, wrong) => SizedBox(
      width: 320,
      child: FrostedFileUpload(
        labelText: 'Attachments',
        errorText: wrong ? 'Too large' : null,
        onPressed: on ? _noop : null,
      ),
    ),
    error: true,
  ),
  _p(
    'Form field',
    (on, wrong) => FrostedFormField(
      labelText: 'Notify me',
      errorText: wrong ? 'Pick one' : null,
      enabled: on,
      child: FrostedChip(const Text('Email'), onPressed: _noop, isEnabled: on),
    ),
    press: false,
    error: true,
    why: 'the field frames its control; the control has the pressed face',
  ),
  _p(
    'Wheel picker',
    (on, _) => FrostedWheelPicker<String>(
      options: _sizes,
      value: 'm',
      semanticLabel: 'Size',
      onChanged: on ? _drop : null,
    ),
    press: false,
    why: 'a wheel has no pressed face; a drag or the arrow keys turn it',
  ),
  _p(
    'Pagination',
    (on, _) => FrostedPagination(
      pageCount: 4,
      selectedIndex: 1,
      onChanged: on ? _drop : null,
    ),
  ),
  _p(
    'Tab bar',
    // Live, so that Tab reaches it: an inert bar takes no focus.
    (on, _) =>
        const FrostedTabBar(tabs: [Text('One'), Text('Two')], onChanged: _drop),
    press: false,
    disable: false,
    why: _destination,
  ),
  _p(
    'Navigation bar',
    (on, _) => const SizedBox(
      width: 360,
      child: FrostedNavigationBar(items: _places, onDestinationSelected: _drop),
    ),
    press: false,
    disable: false,
    why: _destination,
  ),
  _p(
    'Search field',
    (on, _) => const SizedBox(
      width: 280,
      child: FrostedSearchField(hintText: 'Search'),
    ),
    press: false,
    disable: false,
    why: 'search is how an app finds what it holds; none turns it off',
  ),
];

const _capture = ValueKey('state-cell');

Widget _stage(Brightness brightness, Widget part) {
  final theme = testTheme('opal', brightness);
  return FrostedApp(
    debugShowCheckedModeBanner: false,
    brightness: brightness,
    home: ColoredBox(
      color: theme.colorScheme.background,
      child: Center(
        child: RepaintBoundary(
          key: _capture,
          child: ColoredBox(
            color: theme.colorScheme.background,
            child: Padding(padding: const EdgeInsets.all(12), child: part),
          ),
        ),
      ),
    ),
  );
}

Future<void> _frames(WidgetTester tester, int ms) async {
  for (var t = 0; t < ms; t += 34) {
    await tester.pump(const Duration(milliseconds: 34));
  }
}

/// What the last [_cell] cleared: each cleared part's box in the picture, a
/// pixel round it for its rim's light, and how far it cleared.
List<(Rect, double)> _cleared = const [];

/// The last [_cell]'s picture's width in pixels.
int _width = 0;

/// Whether the last [_cell]'s part answers a pointer in its own drawing.
bool _ownPointer = false;

/// Whether [a] and [b] are the same picture outside every part the last
/// [_cell] cleared, but for 2 levels in a channel: glass next to a cleared
/// part blurs a little of the clearing into its own frost.
bool _sameButCleared(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i += 4) {
    final p = i ~/ 4;
    final at = Offset(p % _width + .5, p ~/ _width + .5);
    if (_cleared.any((c) => c.$1.contains(at))) continue;
    for (var k = 0; k < 4; k++) {
      if ((a[i + k] - b[i + k]).abs() > 2) return false;
    }
  }
  return true;
}

/// How many parts the last [_cell] cleared as far as the keyboard's focus.
int get _fullyCleared => _cleared.where((c) => c.$2 >= 1).length;

/// The part's own size and its picture's pixels, built fresh, pressed or
/// under a resting pointer at its first pressable's centre.
Future<(Size, Uint8List)> _cell(
  WidgetTester tester,
  String key,
  Brightness brightness,
  Widget part, {
  bool press = false,
  bool hover = false,
}) async {
  await tester.pumpWidget(SizedBox(key: ValueKey(key)));
  await tester.pumpWidget(_stage(brightness, part));
  await _frames(tester, 600);
  final pressable = find.descendant(
    of: find.byKey(_capture),
    matching: find.byWidgetPredicate(
      (w) =>
          w is FrostedPressable || w is FrostedCheckbox || w is FrostedSwitch,
    ),
  );
  final at = pressable.evaluate().isEmpty
      ? tester.getCenter(find.byKey(_capture))
      : tester.getCenter(pressable.first);
  TestGesture? finger;
  if (press) {
    finger = await tester.startGesture(at);
    await _frames(tester, 240);
  } else if (hover) {
    finger = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await finger.addPointer(location: Offset.zero);
    await finger.moveTo(at);
    await _frames(tester, 400);
  }
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_capture),
  );
  final size = boundary.size;
  _ownPointer = find
      .descendant(
        of: find.byKey(_capture),
        matching: find.byType(FrostedOwnPointer),
      )
      .evaluate()
      .isNotEmpty;
  _cleared = [
    for (final e
        in find
            .descendant(
              of: find.byKey(_capture),
              matching: find.byType(FrostedCleared),
            )
            .evaluate())
      if (e.widget case FrostedCleared(:final level, :final insets)
          when level > 0)
        (
          MatrixUtils.transformRect(
            (e.renderObject! as RenderBox).getTransformTo(boundary),
            // A row's clearing reaches past its box (negative insets).
            (Offset.zero & (e.renderObject! as RenderBox).size).expandToInclude(
              insets
                  .resolve(TextDirection.ltr)
                  .deflateRect(
                    Offset.zero & (e.renderObject! as RenderBox).size,
                  ),
            ),
          ).inflate(1),
          level,
        ),
  ];
  final pixels = await tester.runAsync(() async {
    final image = await boundary.toImage();
    _width = image.width;
    try {
      return (await image.toByteData())!.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  });
  if (press) await finger?.cancel();
  if (hover) await finger?.removePointer();
  await _frames(tester, 400);
  expect(tester.takeException(), isNull, reason: key);
  return (size, pixels!);
}

/// The delivery group and the alignment strip as an app holds them: options
/// A to D, the choice kept by a [StatefulBuilder], a focusable before and
/// after. The radio group can turn B off; a toggle's segment cannot be off
/// alone, so the strip's B is only ever chosen.
Widget _radios(String kind, String? initial, FocusNode before) {
  String? chosen = initial;
  return StatefulBuilder(
    builder: (context, setState) {
      void choose(String next) => setState(() => chosen = next);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Focus(focusNode: before, child: const Text('Before')),
          SizedBox(
            key: const ValueKey('radios'),
            width: 320,
            child: kind == 'delivery'
                ? FrostedRadioGroup<String>(
                    labelText: 'Delivery',
                    value: chosen,
                    onChanged: choose,
                    options: const [
                      FrostedRadio('A', Text('A')),
                      FrostedRadio('B', Text('B'), enabled: false),
                      FrostedRadio('C', Text('C')),
                      FrostedRadio('D', Text('D')),
                    ],
                  )
                : FrostedToggleGroup<String>(
                    semanticLabel: 'Alignment',
                    segments: const [
                      FrostedButtonSegment('A', Text('A')),
                      FrostedButtonSegment('B', Text('B')),
                      FrostedButtonSegment('C', Text('C')),
                      FrostedButtonSegment('D', Text('D')),
                    ],
                    selected: {?chosen},
                    onSelectionChanged: (next) => choose(next.single),
                  ),
          ),
          const Focus(child: Text('After')),
        ],
      );
    },
  );
}

void main() {
  // ui_core 0.3.4's radio keyboard: one Tab stop on the chosen option (else
  // the first that can be chosen), a second Tab out, and the four arrows
  // choosing as they move, wrapping and passing over a disabled option,
  // Left forward right to left; each option a checked or unchecked radio.
  for (final kind in ['delivery', 'alignment']) {
    for (final direction in TextDirection.values) {
      for (final initial in <String?>['C', null, 'B']) {
        testWidgets('the $kind radios answer the keyboard as a radio group '
            '(${direction.name}, ${initial ?? 'none'} chosen)', (tester) async {
          final semantics = tester.ensureSemantics();
          final before = FocusNode();
          addTearDown(before.dispose);
          await tester.pumpWidget(
            FrostedApp(
              debugShowCheckedModeBanner: false,
              brightness: Brightness.light,
              home: Directionality(
                textDirection: direction,
                child: Center(child: _radios(kind, initial, before)),
              ),
            ),
          );
          await tester.pumpAndSettle();
          (await const DesignRadioGroupCheck(label: 'Frosted').check(
            tester.element(find.byKey(const ValueKey('radios'))),
            before: before,
            sendKeyEvent: tester.sendKeyEvent,
            pump: tester.pump,
          )).verify();
          semantics.dispose();
        });
      }
    }
  }

  for (final brightness in Brightness.values) {
    testWidgets(
      "every pressed, disabled and error face keeps idle's size and shows "
      'the state; a resting pointer only clears the part a little '
      '(${brightness.name})',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(600, 500);
        addTearDown(tester.view.reset);
        final faults = <String>[];
        for (final part in stateParts) {
          final name = part.name;
          final (idleSize, idle) = await _cell(
            tester,
            '$name idle',
            brightness,
            part.build(true, false),
          );
          final idleFull = _fullyCleared;
          Uint8List? hovered;
          Future<void> face(
            String state,
            Widget widget, {
            bool press = false,
          }) async {
            final (size, pixels) = await _cell(
              tester,
              '$name $state',
              brightness,
              widget,
              press: press,
            );
            final grows = state == 'error';
            if (grows
                ? size.width != idleSize.width || size.height < idleSize.height
                : size != idleSize) {
              faults.add('$name $state is $size, idle $idleSize');
            }
            if (listEquals(pixels, idle)) {
              faults.add('$name $state looks idle');
            }
            if (hovered != null && listEquals(pixels, hovered)) {
              faults.add('$name $state looks as under a resting pointer');
            }
          }

          if (part.hover) {
            final (_, pixels) = await _cell(
              tester,
              '$name hovered',
              brightness,
              part.build(true, false),
              hover: true,
            );
            // A part that answers in its own drawing changes where it
            // draws, not only where it clears.
            if (!_ownPointer && !_sameButCleared(pixels, idle)) {
              faults.add('$name changes under a resting pointer');
            }
            if (_fullyCleared > idleFull) {
              faults.add('$name clears fully under a resting pointer');
            }
            hovered = pixels;
          }
          if (part.press) {
            await face('pressed', part.build(true, false), press: true);
          }
          if (part.disable) await face('disabled', part.build(false, false));
          if (part.error) await face('error', part.build(true, true));
        }
        expect(faults, isEmpty, reason: faults.join('\n'));
      },
      timeout: const Timeout(Duration(minutes: 8)),
      tags: const ['goldens'],
    );
  }

  test('a part without a face says why', () {
    for (final part in stateParts) {
      if (!part.press || !part.disable) {
        expect(part.why, isNotEmpty, reason: part.name);
      }
    }
  });

  // On a desktop a scroll view raises its scrollbar under a resting pointer
  // (the wheel picker did, at 1440): the rule holds there too.
  testWidgets(
    'under a desktop platform a resting pointer only clears the part a '
    'little',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(600, 500);
      addTearDown(tester.view.reset);
      final faults = <String>[];
      for (final part in stateParts.where((p) => p.hover)) {
        final (_, idle) = await _cell(
          tester,
          '${part.name} idle',
          Brightness.light,
          part.build(true, false),
        );
        final (_, hovered) = await _cell(
          tester,
          '${part.name} hovered',
          Brightness.light,
          part.build(true, false),
          hover: true,
        );
        if (!_ownPointer && !_sameButCleared(hovered, idle)) {
          faults.add('${part.name} changes under a resting pointer');
        }
      }
      expect(faults, isEmpty, reason: faults.join('\n'));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    timeout: const Timeout(Duration(minutes: 8)),
    tags: const ['goldens'],
  );
}
