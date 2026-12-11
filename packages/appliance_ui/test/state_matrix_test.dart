// The state matrix, on what is painted: for every pressable part, by day and
// by night, a pointer passing over leaves the part as it is and shows the
// click cursor (an appliance answers a touch, not a hand over it); pressing,
// keyboard focus and disabling each change the face; and none of them moves
// the part by a pixel. A field's error shows under it. Each part at rest,
// held, focused and disabled is also a golden, at twice the size.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _frame = ValueKey('frame');

void _none() {}

typedef _Spec = ({String name, Widget Function(bool enabled) build});

final _specs = <_Spec>[
  (
    name: 'button',
    build: (on) => ApplianceButton(
      onPressed: on ? _none : null,
      child: const Text('Start'),
    ),
  ),
  (
    name: 'filled button',
    build: (on) => ApplianceButton.filled(
      onPressed: on ? _none : null,
      child: const Text('Start'),
    ),
  ),
  (
    name: 'text button',
    build: (on) => ApplianceButton.text(
      onPressed: on ? _none : null,
      child: const Text('Start'),
    ),
  ),
  (
    name: 'icon button',
    build: (on) => ApplianceIconButton(
      icon: const Icon(LucideIcons.timer),
      semanticLabel: 'Timer',
      onPressed: on ? _none : null,
    ),
  ),
  (
    name: 'link',
    build: (on) =>
        ApplianceLink(const Text('Returns'), onPressed: on ? _none : null),
  ),
  (
    name: 'checkbox',
    build: (on) => ApplianceCheckbox(
      value: false,
      semanticLabel: 'Gift wrap',
      onChanged: on ? (_) {} : null,
    ),
  ),
  (
    name: 'radio',
    build: (on) => RadioGroup<String>(
      groupValue: 'b',
      onChanged: (_) {},
      child: ApplianceRadio<String>(
        value: 'a',
        semanticLabel: 'Standard',
        enabled: on,
      ),
    ),
  ),
  (
    name: 'switch',
    build: (on) => ApplianceSwitch(
      value: true,
      semanticLabel: 'Order updates',
      onChanged: on ? (_) {} : null,
    ),
  ),
  (
    name: 'chip',
    build: (on) => ApplianceChip(
      const Text('Clay'),
      selected: false,
      onSelected: on ? (_) {} : null,
    ),
  ),
  (
    name: 'list row',
    build: (on) => SizedBox(
      width: 320,
      child: ApplianceListGroup(
        children: [
          ApplianceListTile(
            title: const Text('Addresses'),
            onTap: on ? _none : null,
          ),
        ],
      ),
    ),
  ),
  (
    name: 'select',
    build: (on) => SizedBox(
      width: 280,
      child: ApplianceSelect<String>(
        labelText: 'Finish',
        items: const [
          ApplianceSelectItem(value: 'chalk', label: Text('Chalk')),
          ApplianceSelectItem(value: 'clay', label: Text('Clay')),
        ],
        value: 'clay',
        onChanged: on ? (_) {} : null,
      ),
    ),
  ),
  (
    name: 'segmented',
    build: (on) => ApplianceSegmentedButton<String>(
      segments: const [
        ApplianceSegment(value: 'a', label: Text('Day')),
        ApplianceSegment(value: 'b', label: Text('Week')),
        ApplianceSegment(value: 'c', label: Text('Month')),
      ],
      value: 'b',
      onChanged: on ? (_) {} : null,
    ),
  ),
  (
    name: 'toggle group',
    build: (on) => ApplianceToggleGroup<String>(
      options: [
        ApplianceToggleOption(
          value: 'b',
          label: const Text('Bold'),
          enabled: on,
        ),
        ApplianceToggleOption(
          value: 'i',
          label: const Text('Italic'),
          enabled: on,
        ),
      ],
      selected: const {'i'},
      multiSelectionEnabled: true,
      onSelectionChanged: (_) {},
    ),
  ),
];

Widget _app(Brightness brightness, Widget child) => ApplianceApp(
  debugShowCheckedModeBanner: false,
  brightness: brightness,
  home: ApplianceScreen(
    body: Align(
      alignment: Alignment.topCenter,
      child: RepaintBoundary(
        key: _frame,
        child: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  ),
);

Future<Uint8List> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_frame),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.buffer.asUint8List();
  }))!;
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Compare saved images when they are available, or record them when requested.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

String _slug(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[^a-z0-9]+'), '_')
    .replaceAll(RegExp(r'^_|_$'), '');

/// The first thing in the frame that presses: its face, not its label.
Finder _presses() => find
    .descendant(
      of: find.byKey(_frame),
      matching: find.byWidgetPredicate(
        (w) => w is MouseRegion && w.cursor == SystemMouseCursors.click,
      ),
    )
    .first;

/// The part under the frame's padding.
Finder _part() => find
    .descendant(of: find.byKey(_frame), matching: find.byType(Padding))
    .first;

Size _size(WidgetTester tester) => tester.getSize(_part());

void main() {
  for (final brightness in Brightness.values) {
    for (final spec in _specs) {
      testWidgets('${spec.name} (${brightness.name}): hover leaves it as '
          'it is; press, focus and disabled show; nothing moves', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(480, 400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.alwaysTraditional;
        addTearDown(
          () => FocusManager.instance.highlightStrategy =
              FocusHighlightStrategy.automatic,
        );

        await tester.pumpWidget(_app(brightness, spec.build(true)));
        await _settle(tester);
        final idle = await _pixels(tester);
        final size = _size(tester);
        // The first thing in it that presses: its face, not its label.
        final target = find
            .descendant(
              of: find.byKey(_frame),
              matching: find.byWidgetPredicate(
                (w) => w is MouseRegion && w.cursor == SystemMouseCursors.click,
              ),
            )
            .first;
        final centre = tester.getCenter(target);

        // Only the cursor answers a pointer passing over: no lamp, legend
        // or bezel lights, and the control stays where it is.
        final mouse = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
          pointer: 1,
        );
        await mouse.addPointer(location: const Offset(1, 1));
        await mouse.moveTo(centre);
        await _settle(tester);
        expect(
          await _pixels(tester),
          idle,
          reason: '${spec.name} answered a pointer passing over it',
        );
        expect(
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
          SystemMouseCursors.click,
        );
        expect(_size(tester), size);

        // Pressed: it goes down.
        await mouse.down(centre);
        await _settle(tester);
        expect(
          await _pixels(tester),
          isNot(idle),
          reason: 'pressing it changed nothing',
        );
        expect(_size(tester), size, reason: 'pressing it moved it');
        await mouse.up();
        await mouse.moveTo(const Offset(1, 1));
        await mouse.removePointer();
        // The press may have chosen or toggled; let it settle, then idle
        // again by a fresh build.
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(_app(brightness, spec.build(true)));
        await _settle(tester);
        expect(await _pixels(tester), idle);

        // Keyboard focus keeps the control in place.
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await _settle(tester);
        expect(
          await _pixels(tester),
          isNot(idle),
          reason: 'Keyboard focus showed no light',
        );
        expect(_size(tester), size, reason: 'Keyboard focus moved it');

        // Disabled: it looks it, at the same size, and says so to the
        // pointer.
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(_app(brightness, spec.build(false)));
        await _settle(tester);
        expect(
          await _pixels(tester),
          isNot(idle),
          reason: 'disabled looks enabled',
        );
        expect(_size(tester), size, reason: 'disabling it moved it');
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets(
      'a field shows focus, and nothing under a pointer passing over, in '
      '${brightness.name}',
      (tester) async {
        tester.view.physicalSize = const Size(480, 400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        Widget field({String? error, bool enabled = true}) => SizedBox(
          width: 320,
          child: ApplianceTextField(
            labelText: 'Postcode',
            helperText: error == null ? 'As on your letters' : null,
            errorText: error,
            enabled: enabled,
          ),
        );
        await tester.pumpWidget(_app(brightness, field()));
        await _settle(tester);
        final idle = await _pixels(tester);
        final size = _size(tester);
        final mouse = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
          pointer: 1,
        );
        await mouse.addPointer(location: const Offset(1, 1));
        await mouse.moveTo(tester.getCenter(find.byType(EditableText)));
        await _settle(tester);
        expect(
          await _pixels(tester),
          idle,
          reason: 'the well answered a pointer passing over it',
        );
        expect(
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
          SystemMouseCursors.text,
        );
        await mouse.removePointer();

        await tester.showKeyboard(find.byType(EditableText));
        await _settle(tester);
        expect(await _pixels(tester), isNot(idle));
        expect(_size(tester), size);

        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _app(brightness, field(error: 'Enter a postcode')),
        );
        await _settle(tester);
        expect(await _pixels(tester), isNot(idle));
        expect(_size(tester), size, reason: 'the error message moved the page');

        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(_app(brightness, field(enabled: false)));
        await _settle(tester);
        expect(await _pixels(tester), isNot(idle));
        expect(_size(tester), size);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  for (final brightness in Brightness.values) {
    for (final spec in _specs) {
      testWidgets(
        '${spec.name} (${brightness.name}): each state matches its golden',
        (tester) async {
          tester.view.physicalSize = const Size(480 * 2, 400 * 2);
          tester.view.devicePixelRatio = 2;
          addTearDown(tester.view.reset);
          FocusManager.instance.highlightStrategy =
              FocusHighlightStrategy.alwaysTraditional;
          addTearDown(
            () => FocusManager.instance.highlightStrategy =
                FocusHighlightStrategy.automatic,
          );
          Future<void> shot(String state) => expectLater(
            find.byKey(_frame),
            matchesGoldenFile(
              'goldens/states/${_slug(spec.name)}/'
              '${state}_${brightness.name}.png',
            ),
          );

          await tester.pumpWidget(_app(brightness, spec.build(true)));
          await _settle(tester);
          await shot('rest');

          // Held by a finger, then slid off before letting go (a press that
          // leaves does not act).
          final held = await tester.startGesture(tester.getCenter(_presses()));
          await _settle(tester);
          await shot('pressed');
          await held.moveTo(const Offset(470, 390));
          await held.up();

          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(_app(brightness, spec.build(true)));
          await _settle(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await _settle(tester);
          await shot('focused');

          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(_app(brightness, spec.build(false)));
          await _settle(tester);
          await shot('disabled');
          await tester.pumpWidget(const SizedBox());
        },
        // Pixels recorded on macOS: `flutter test --exclude-tags goldens`
        // leaves them out elsewhere.
        skip: !_recorded,
        tags: const ['goldens'],
      );
    }
  }
}
