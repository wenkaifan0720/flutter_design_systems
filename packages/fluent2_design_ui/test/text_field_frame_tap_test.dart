// A tap anywhere on a text field focuses it with the caret where the tap
// lands, as Material's TextField does: on its label, the room round its text,
// the edge of its frame and the message under it. A tap there took the focus
// away, or asked for it and, on a desktop or the web, selected all the text.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

const _field = ValueKey('field');

final Map<String, Widget Function(TextEditingController c)> _fields = {
  'a field': (c) => Fluent2FormField(
    labelText: 'Draft title',
    child: Fluent2TextField(
      hintText: 'Title',
      controller: c,
      onChanged: (_) {},
    ),
  ),
  'a field of lines with an error': (c) => Fluent2FormField(
    labelText: 'Work note',
    validationMessage: 'Add a note',
    validationState: Fluent2ValidationState.error,
    child: Fluent2TextArea(
      hintText: 'What you did',
      invalid: true,
      controller: c,
      onChanged: (_) {},
    ),
  ),
};

Future<(Rect, Rect, FocusNode)> _pump(
  WidgetTester tester,
  Widget Function(TextEditingController c) build,
  TextEditingController controller,
) async {
  tester.view.physicalSize = const Size(800, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Fluent2App(
      home: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: SizedBox(
            width: 360,
            child: KeyedSubtree(key: _field, child: build(controller)),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final editable = find.byType(EditableText);
  return (
    tester.getRect(find.byKey(_field)),
    tester.getRect(editable),
    tester.widget<EditableText>(editable).focusNode,
  );
}

void main() {
  for (final MapEntry(key: name, value: build) in _fields.entries) {
    testWidgets(
      '$name: a tap anywhere on it focuses it with a caret, and a '
      'tap on a focused field keeps the focus',
      (tester) async {
        final controller = TextEditingController(text: 'Hello brave new world');
        addTearDown(controller.dispose);
        final (box, text, node) = await _pump(tester, build, controller);
        final kind = defaultTargetPlatform == TargetPlatform.android
            ? PointerDeviceKind.touch
            : PointerDeviceKind.mouse;
        final places = {
          'the top start corner': box.topLeft + const Offset(1, 1),
          'the top end corner': box.topRight + const Offset(-1, 1),
          'the bottom start corner': box.bottomLeft + const Offset(1, -1),
          'the bottom end corner': box.bottomRight + const Offset(-1, -1),
          'the start edge': Offset(box.left + 1, text.center.dy),
          'the end edge': Offset(box.right - 1, text.center.dy),
          'above the text': Offset(
            text.left + 10,
            math.max(box.top + 1, (box.top + text.top) / 2),
          ),
          'below the text': Offset(
            text.left + 10,
            math.min(box.bottom - 1, (text.bottom + box.bottom) / 2),
          ),
        };
        for (final MapEntry(key: place, value: at) in places.entries) {
          node.unfocus();
          controller.selection = const TextSelection.collapsed(offset: -1);
          await tester.pump(const Duration(milliseconds: 400));
          await tester.tapAt(at, kind: kind);
          await tester.pump(const Duration(milliseconds: 400));
          expect(node.hasFocus, isTrue, reason: 'a tap on $place');
          expect(
            controller.selection.isCollapsed,
            isTrue,
            reason: 'a tap on $place: ${controller.selection}',
          );
          await tester.tapAt(at, kind: kind);
          await tester.pump(const Duration(milliseconds: 400));
          expect(node.hasFocus, isTrue, reason: 'a second tap on $place');
        }
        node.unfocus();
        await tester.pumpAndSettle();
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.macOS,
      }),
    );

    testWidgets('$name: a long press above its text focuses it', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'Hello brave new world');
      addTearDown(controller.dispose);
      final (box, text, node) = await _pump(tester, build, controller);
      await tester.longPressAt(
        Offset(text.left + 10, math.max(box.top + 1, (box.top + text.top) / 2)),
      );
      await tester.pumpAndSettle();
      expect(node.hasFocus, isTrue);
      node.unfocus();
      await tester.pumpAndSettle();
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }

  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets(
      'a button in a field is pressed however long a ${kind.name} holds it',
      (tester) async {
        final controller = TextEditingController(text: 'Hello');
        addTearDown(controller.dispose);
        final pressed = <String>[];
        Widget button(String name) => Fluent2IconButton(
          const Fluent2Icon(Fluent2Icons.add),
          semanticLabel: name,
          onPressed: () => pressed.add(name),
        );
        final (box, text, node) = await _pump(
          tester,
          (c) => Fluent2FormField(
            label: Row(children: [const Text('Draft title'), button('label')]),
            child: Fluent2TextField(
              controller: c,
              onChanged: (_) {},
              trailing: button('field'),
            ),
          ),
          controller,
        );
        Future<void> hold(Offset at) async {
          final hand = await tester.startGesture(at, kind: kind);
          await tester.pump(const Duration(seconds: 1));
          await hand.up();
          await tester.pumpAndSettle();
          await hand.removePointer();
        }

        await hold(tester.getCenter(find.byType(Fluent2IconButton).first));
        await hold(tester.getCenter(find.byType(Fluent2IconButton).last));
        expect(pressed, ['label', 'field']);
        expect(node.hasFocus, isFalse);
        await hold(Offset(box.left + 2, text.center.dy));
        expect(node.hasFocus, isTrue, reason: 'beside the text');
        node.unfocus();
        await tester.pumpAndSettle();
      },
    );
  }
}
