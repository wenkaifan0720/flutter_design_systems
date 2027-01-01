/// A test for the menu of a design system's text field ([testFieldMenu]), the one with Cut, Copy and Paste.
///
/// ```dart
/// testFieldMenu(
///   app: (home) => PlannerApp(home: home),
///   field: (controller) => PlannerTextField(controller: controller),
/// );
/// ```
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'src/internal/opened.dart';

/// Tests that a right click opens the menu of a text field, and that the Menu key and Shift with F10 do so on Windows,
/// where the arrow keys and Enter then choose a command and Escape leaves the text and the selection as they were.
///
/// [app] puts a home page in the design system's app. [field] builds a text field with the controller.
void testFieldMenu({
  required Widget Function(Widget home) app,
  required Widget Function(TextEditingController controller) field,
}) {
  late TextEditingController text;
  String? copied;

  const chosen = TextEditingValue(
    text: 'Hall garden',
    selection: TextSelection(baseOffset: 5, extentOffset: 11),
  );

  EditableTextState entry(WidgetTester tester) =>
      tester.state<EditableTextState>(find.byType(EditableText).first);

  // The field with its second word selected, and what the screen says then.
  Future<List<String>> show(WidgetTester tester) async {
    copied = 'Rose';
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return switch (call.method) {
          'Clipboard.hasStrings' => {'value': copied?.isNotEmpty ?? false},
          'Clipboard.getData' => {'text': copied},
          _ => null,
        };
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    text = TextEditingController(text: chosen.text);
    addTearDown(text.dispose);
    await tester.pumpWidget(
      app(Center(child: SizedBox(width: 320, child: field(text)))),
    );
    await restOf(tester);
    await tester.tap(find.byType(EditableText).first);
    await restOf(tester);
    text.value = chosen;
    await restOf(tester);
    return _said(tester);
  }

  Future<void> key(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    bool shift = false,
  }) async {
    if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(key);
    if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await restOf(tester);
  }

  void expectClosed(WidgetTester tester, List<String> before) {
    expect(_said(tester), before, reason: 'The menu is still open.');
    expect(
      entry(tester).widget.focusNode.hasFocus,
      isTrue,
      reason: 'The field lost the focus.',
    );
  }

  testWidgets(
    "the Menu key opens a text field's menu, and the keys choose in it",
    (tester) async {
      final semantics = tester.ensureSemantics();
      final before = await show(tester);
      await key(tester, LogicalKeyboardKey.contextMenu);
      expect(
        _said(tester).length,
        greaterThan(before.length),
        reason: 'The Menu key opened nothing.',
      );
      await key(tester, LogicalKeyboardKey.enter);
      expect(
        (text.text, copied),
        ('Hall ', 'garden'),
        reason: 'Enter did not press the first command, Cut.',
      );

      text.value = chosen;
      copied = 'Rose';
      await restOf(tester);
      await key(tester, LogicalKeyboardKey.f10, shift: true);
      expect(
        _said(tester).length,
        greaterThan(before.length),
        reason: 'Shift with F10 opened nothing.',
      );
      await key(tester, LogicalKeyboardKey.arrowDown);
      await key(tester, LogicalKeyboardKey.enter);
      expect(
        (text.text, copied),
        (chosen.text, 'garden'),
        reason: 'Down and Enter did not press the second command, Copy.',
      );
      expectClosed(tester, before);
      semantics.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets("Escape closes a text field's menu and leaves the selection", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final before = await show(tester);
    await key(tester, LogicalKeyboardKey.contextMenu);
    await key(tester, LogicalKeyboardKey.arrowDown);
    expect(
      _said(tester).length,
      greaterThan(before.length),
      reason: 'The Menu key opened nothing.',
    );
    await key(tester, LogicalKeyboardKey.escape);
    expectClosed(tester, before);
    expect((text.value, copied), (chosen, 'Rose'));
    semantics.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets(
    "a right click opens a text field's menu",
    (tester) async {
      final semantics = tester.ensureSemantics();
      final before = await show(tester);
      final render = entry(tester).renderEditable;
      final word = render.localToGlobal(
        render.getLocalRectForCaret(const TextPosition(offset: 8)).center,
      );
      final mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryButton,
      );
      await mouse.addPointer(location: word);
      await mouse.down(word);
      await mouse.up();
      await restOf(tester);
      expect(
        _said(tester).length,
        greaterThan(before.length),
        reason: 'The right click opened nothing.',
      );
      await mouse.removePointer();
      final copy = _middleOf(tester, 'copy');
      expect(copy, isNotNull, reason: 'The menu has no Copy.');
      await tester.tapAt(copy!, kind: PointerDeviceKind.mouse);
      await restOf(tester);
      expect((text.text, copied), (chosen.text, 'garden'));
      expect(_said(tester), before, reason: 'The menu is still open.');
      semantics.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.linux,
      TargetPlatform.macOS,
    }),
  );
}

// What a screen reader finds on the screen, but for the text in the field.
List<String> _said(WidgetTester tester) {
  final said = <String>[];
  _visit(tester, (data, _) {
    if (data.label.isNotEmpty && !data.flagsCollection.isTextField) {
      said.add(data.label);
    }
  });
  return said;
}

// The middle of what starts with [label].
Offset? _middleOf(WidgetTester tester, String label) {
  Offset? middle;
  _visit(tester, (data, rect) {
    if (data.label.toLowerCase().startsWith(label)) middle ??= rect.center;
  });
  return middle;
}

void _visit(
  WidgetTester tester,
  void Function(SemanticsData data, Rect rect) see,
) {
  void visit(SemanticsNode node, Matrix4 above) {
    final transform = node.transform;
    final to = transform == null ? above : above.multiplied(transform);
    if (!node.isMergedIntoParent) {
      final data = node.getSemanticsData();
      if (!data.flagsCollection.isHidden) {
        see(data, MatrixUtils.transformRect(to, node.rect));
      }
    }
    node.visitChildren((child) {
      visit(child, to);
      return true;
    });
  }

  for (final view in tester.binding.renderViews) {
    final root = view.owner?.semanticsOwner?.rootSemanticsNode;
    final ratio = 1 / view.flutterView.devicePixelRatio;
    if (root != null) {
      visit(root, Matrix4.diagonal3Values(ratio, ratio, 1));
    }
  }
}
