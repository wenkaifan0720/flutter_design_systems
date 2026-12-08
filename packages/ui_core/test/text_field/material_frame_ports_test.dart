// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Material's TextField tests (material_ui 1.12.0, test/text_field_test.dart)
// left out of material_text_field_test.dart because they reach the field
// through InputDecoration's parts (a suffix button, a counter, the hint, the
// error), while what they check is the field's: here on RawTextField with a
// builder frame standing in for those parts, under Material's names.
library;

import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'semantics_tester.dart';
import 'test_app.dart';

const _errorColor = TestColors.deepPurpleAccent;

/// A page of Material's boilerplate: the field on a page of its own.
Widget _boilerplate(Widget child) => TestApp(home: TestScaffold(body: child));

/// A frame with a counter, as InputDecoration draws one: the length over
/// [RawTextFieldDetails.maxLength], in the error colour while over it.
Widget _counted(BuildContext context, RawTextFieldDetails field) => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    field.editableText,
    Text(
      '${field.currentLength}/${field.maxLength}',
      style: field.isError ? const TextStyle(color: _errorColor) : null,
    ),
  ],
);

TextEditingController _controller(WidgetTester tester, {String text = ''}) {
  final controller = TextEditingController(text: text);
  addTearDown(controller.dispose);
  return controller;
}

void main() {
  testWidgets('RenderEditable sets correct text editing value', (tester) async {
    final controller = _controller(tester, text: 'how are you');
    final icon = UniqueKey();
    await tester.pumpWidget(
      _boilerplate(
        RawTextField(
          controller: controller,
          builder: (context, field) => Row(
            children: [
              Expanded(child: field.editableText),
              TestButton(
                key: icon,
                onPressed: controller.clear,
                child: const SizedBox(),
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(icon));
    await tester.pump();
    expect(controller.text, '');
    expect(controller.selection, const TextSelection.collapsed(offset: 0));
  });

  testWidgets(
    'Clearing text field with suffixIcon does not cause text selection exception',
    (tester) async {
      final controller = _controller(tester, text: 'Prefilled text.');
      await tester.pumpWidget(
        _boilerplate(
          RawTextField(
            controller: controller,
            builder: (context, field) => Row(
              children: [
                Expanded(child: field.editableText),
                TestButton(
                  onPressed: controller.clear,
                  child: const SizedBox(),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TestButton));
      expect(controller.text, '');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Multiline text when wrapped in Expanded', (tester) async {
    final fieldKey = UniqueKey();
    Widget expanded({int? maxLines = 1, int? minLines, bool expands = false}) =>
        _boilerplate(
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: RawTextField(
                  key: fieldKey,
                  style: const TextStyle(color: TestColors.black, fontSize: 34),
                  maxLines: maxLines,
                  minLines: minLines,
                  expands: expands,
                  hintText: 'Placeholder',
                  // InputDecorator's stand-in: a frame laid loose in the box,
                  // as InputDecorator lays its border container.
                  builder: (context, field) => Align(
                    alignment: AlignmentDirectional.topStart,
                    child: RawTextFieldHint(
                      field: field,
                      hint: Text(field.hintText!),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

    // The frame's size, as Material's test measures the decorator's border.
    Size frame() => tester.getSize(find.byType(RawTextFieldHint));

    await tester.pumpWidget(expanded());
    // Without expands: true and maxLines: null, the field does not fill an
    // Expanded.
    final unexpanded = frame();

    // It does with expands: true and maxLines: null.
    await tester.pumpWidget(expanded(expands: true, maxLines: null));
    final grown = frame();
    expect(grown.height, greaterThan(unexpanded.height));
    expect(grown.width, unexpanded.width);

    // min/maxLines that is not null and expands: true contradict each other.
    expect(() async {
      await tester.pumpWidget(expanded(expands: true, maxLines: 4));
    }, throwsAssertionError);
    expect(() async {
      await tester.pumpWidget(
        expanded(expands: true, minLines: 1, maxLines: null),
      );
    }, throwsAssertionError);
  });

  testWidgets('Multiline text when wrapped in IntrinsicHeight', (tester) async {
    final intrinsicHeightKey = UniqueKey();
    Widget intrinsic(bool wrap) {
      final Widget field = RawTextFormField(
        style: const TextStyle(color: TestColors.black, fontSize: 34),
        maxLines: null,
        builder: (context, field) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [field.editableText, const Text('I am counter')],
        ),
      );
      return _boilerplate(
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (wrap)
              IntrinsicHeight(key: intrinsicHeightKey, child: field)
            else
              field,
          ],
        ),
      );
    }

    await tester.pumpWidget(intrinsic(false));
    expect(find.byKey(intrinsicHeightKey), findsNothing);
    final unwrapped = tester.getSize(find.byType(EditableText));

    // Wrapping in IntrinsicHeight should not affect the height of the input.
    await tester.pumpWidget(intrinsic(true));
    expect(tester.getSize(find.byType(EditableText)), unwrapped);
  });

  for (final (name, over, under) in [
    ('', '0123456789101112', '0123456789'),
    (' with surrogate pairs', '😆012345678910111', '😆012345678'),
    (' with grapheme clusters', '👨‍👩‍👦012345678910111', '👨‍👩‍👦012345678'),
  ]) {
    testWidgets(
      'maxLength shows warning when maxLengthEnforcement.none$name.',
      (tester) async {
        final controller = _controller(tester);
        await tester.pumpWidget(
          _boilerplate(
            RawTextField(
              controller: controller,
              maxLength: 10,
              maxLengthEnforcement: MaxLengthEnforcement.none,
              builder: _counted,
            ),
          ),
        );

        await tester.enterText(find.byType(EditableText), over);
        await tester.pump();
        expect(controller.text, over);
        expect(
          tester.widget<Text>(find.text('16/10')).style?.color,
          _errorColor,
        );

        await tester.enterText(find.byType(EditableText), under);
        await tester.pump();
        expect(controller.text, under);
        expect(
          tester.widget<Text>(find.text('10/10')).style?.color,
          isNot(_errorColor),
        );
      },
    );
  }

  testWidgets('Enabled TextField statesController', (
    WidgetTester tester,
  ) async {
    final textEditingController = TextEditingController(
      text: 'Atwater Peel Sherbrooke Bonaventure',
    );
    addTearDown(textEditingController.dispose);

    var count = 0;
    void valueChanged() {
      count += 1;
    }

    final statesController = WidgetStatesController();
    addTearDown(statesController.dispose);

    statesController.addListener(valueChanged);
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextField(
              statesController: statesController,
              controller: textEditingController,
            ),
          ),
        ),
      ),
    );

    final TestGesture gesture = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );
    final Offset center = tester.getCenter(find.byType(EditableText).first);
    await gesture.moveTo(center);
    await tester.pump();
    expect(statesController.value, <WidgetState>{WidgetState.hovered});
    expect(count, 1);

    await gesture.moveTo(Offset.zero);
    await tester.pump();
    expect(statesController.value, <WidgetState>{});
    expect(count, 2);

    await gesture.down(center);
    await tester.pump();
    await gesture.up();
    await tester.pump();
    expect(statesController.value, <WidgetState>{
      WidgetState.hovered,
      WidgetState.focused,
    });
    expect(count, 4); // adds hovered and pressed - two changes.

    await gesture.moveTo(Offset.zero);
    await tester.pump();
    expect(statesController.value, <WidgetState>{WidgetState.focused});
    expect(count, 5);

    await gesture.down(Offset.zero);
    await tester.pump();
    expect(statesController.value, <WidgetState>{});
    expect(count, 6);
    await gesture.up();
    await tester.pump();

    await gesture.down(center);
    await tester.pump();
    await gesture.up();
    await tester.pump();
    expect(statesController.value, <WidgetState>{
      WidgetState.hovered,
      WidgetState.focused,
    });
    expect(count, 8); // adds hovered and pressed - two changes.

    // If the text field is rebuilt disabled, then the focused state is
    // removed.
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextField(
              statesController: statesController,
              controller: textEditingController,
              enabled: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(statesController.value, <WidgetState>{
      WidgetState.hovered,
      WidgetState.disabled,
    });
    expect(count, 10); // removes focused and adds disabled - two changes.

    await gesture.moveTo(Offset.zero);
    await tester.pump();
    expect(statesController.value, <WidgetState>{WidgetState.disabled});
    expect(count, 11);

    // If the text field is rebuilt enabled and in an error state, then the error
    // state is added.
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextField(
              statesController: statesController,
              controller: textEditingController,
              errorText: 'error',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(statesController.value, <WidgetState>{WidgetState.error});
    expect(count, 13); // removes disabled and adds error - two changes.

    // If the text field is rebuilt without an error, then the error
    // state is removed.
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextField(
              statesController: statesController,
              controller: textEditingController,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(statesController.value, <WidgetState>{});
    expect(count, 14);
  });

  testWidgets('TextField hintText is not duplicated in semantics', (
    tester,
  ) async {
    final semantics = SemanticsTester(tester);
    final key = UniqueKey();
    await tester.pumpWidget(
      _boilerplate(
        RawTextFormField(
          key: key,
          hintText: 'Search Google Pay',
          builder: (context, field) =>
              RawTextFieldHint(field: field, hint: Text(field.hintText!)),
        ),
      ),
    );

    // Focused, the hint shows.
    await tester.tap(find.byKey(key));
    await tester.pumpAndSettle();

    final node = tester.getSemantics(find.byType(EditableText));
    expect(node.label, contains('Search Google Pay'));
    expect(node.hint, isEmpty);
    semantics.dispose();
  });

  // A frame with a button before and after the text, as InputDecoration's
  // prefix and suffix, shown while the field has focus.
  Widget buttons({
    required FocusNode focusNode,
    required VoidCallback onTap,
    required VoidCallback onPrefix,
    required VoidCallback onSuffix,
  }) => _boilerplate(
    RawTextField(
      focusNode: focusNode,
      onTap: onTap,
      builder: (context, field) => Row(
        children: [
          if (field.focused)
            TestButton(onPressed: onPrefix, child: const Text('prefix')),
          Expanded(child: field.editableText),
          if (field.focused)
            TestButton(onPressed: onSuffix, child: const Text('suffix')),
        ],
      ),
    ),
  );

  testWidgets(
    'TextField does not leak touch events when deadline has exceeded',
    (tester) async {
      // Regression test for https://github.com/flutter/flutter/issues/118340.
      var textFieldTapCount = 0;
      var prefixTapCount = 0;
      var suffixTapCount = 0;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        buttons(
          focusNode: focusNode,
          onTap: () => textFieldTapCount += 1,
          onPrefix: () => prefixTapCount += 1,
          onSuffix: () => suffixTapCount += 1,
        ),
      );

      // Focus to show the prefix and suffix buttons.
      focusNode.requestFocus();
      await tester.pump();

      var gesture = await tester.startGesture(
        tester.getRect(find.text('prefix')).center,
        pointer: 7,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      await gesture.up();
      expect(textFieldTapCount, 0);
      expect(prefixTapCount, 1);
      expect(suffixTapCount, 0);

      gesture = await tester.startGesture(
        tester.getRect(find.text('suffix')).center,
        pointer: 7,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      await gesture.up();
      expect(textFieldTapCount, 0);
      expect(prefixTapCount, 1);
      expect(suffixTapCount, 1);
    },
  );

  testWidgets('prefix/suffix buttons do not leak touch events', (tester) async {
    // Regression test for https://github.com/flutter/flutter/issues/39376.
    var textFieldTapCount = 0;
    var prefixTapCount = 0;
    var suffixTapCount = 0;
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      buttons(
        focusNode: focusNode,
        onTap: () => textFieldTapCount += 1,
        onPrefix: () => prefixTapCount += 1,
        onSuffix: () => suffixTapCount += 1,
      ),
    );

    // Focus to show the prefix and suffix buttons.
    focusNode.requestFocus();
    await tester.pump();

    await tester.tap(find.text('prefix'));
    expect(textFieldTapCount, 0);
    expect(prefixTapCount, 1);
    expect(suffixTapCount, 0);

    await tester.tap(find.text('suffix'));
    expect(textFieldTapCount, 0);
    expect(prefixTapCount, 1);
    expect(suffixTapCount, 1);
  });

  testWidgets('TextField changes mouse cursor when hovered', (tester) async {
    // A frame whose leading edge is not the text, as InputDecoration's icon.
    Widget field({MouseCursor? cursor, bool enabled = true}) => TestApp(
      home: TestMaterial(
        child: MouseRegion(
          cursor: SystemMouseCursors.forbidden,
          child: RawTextField(
            mouseCursor: cursor,
            enabled: enabled,
            builder: (context, field) => Row(
              children: [
                const SizedBox(width: 40, height: 40),
                Expanded(child: field.editableText),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(field(cursor: SystemMouseCursors.grab));

    final center = tester.getCenter(find.byType(RawTextField));
    final edge =
        tester.getTopLeft(find.byType(RawTextField)) + const Offset(1, 1);
    final gesture = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
      pointer: 1,
    );
    await gesture.addPointer(location: center);
    await tester.pump();
    MouseCursor? active() =>
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
    expect(active(), SystemMouseCursors.grab);

    // The default cursor, over the text and over the frame's edge.
    await tester.pumpWidget(field());
    expect(active(), SystemMouseCursors.text);
    await gesture.moveTo(edge);
    expect(active(), SystemMouseCursors.text);
    await gesture.moveTo(center);

    // Disabled.
    await tester.pumpWidget(field(enabled: false));
    expect(active(), SystemMouseCursors.basic);
    await gesture.moveTo(edge);
    expect(active(), SystemMouseCursors.basic);
    await gesture.moveTo(center);
  });

  group("the hint takes the field's lines", () {
    const longHint =
        'Enter your email Enter your email Enter your '
        'email Enter your email Enter your email Enter '
        'your email Enter your email';
    const lineHeight = 24.0;
    Widget hinted({int? maxLines = 1}) => _boilerplate(
      RawTextField(
        maxLines: maxLines,
        hintText: longHint,
        builder: (context, field) =>
            RawTextFieldHint(field: field, hint: Text(field.hintText!)),
      ),
    );

    testWidgets(
      'infinite multi-line text hint text is not ellipsized by default',
      (tester) async {
        await tester.pumpWidget(hinted(maxLines: null));
        final paragraph = tester.renderObject<RenderParagraph>(
          find.text(longHint),
        );
        expect(paragraph.maxLines, isNull);
        expect(paragraph.overflow, isNot(TextOverflow.ellipsis));
        expect(paragraph.size.height, greaterThan(lineHeight * 2));
      },
    );

    testWidgets('non-infinite multi-line hint text is  ellipsized by default', (
      tester,
    ) async {
      await tester.pumpWidget(hinted(maxLines: 2));
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text(longHint),
      );
      expect(paragraph.maxLines, 2);
      expect(paragraph.overflow, TextOverflow.ellipsis);
      expect(
        paragraph.size.height,
        lessThan(lineHeight * 2 + precisionErrorTolerance),
      );
    });

    testWidgets('Multiline hint text will wrap up to maxLines', (tester) async {
      const placeholder = 'Placeholder';
      const multiline =
          "Here's a text, which is more than one line, to demonstrate the "
          'multiple line hint text';
      Widget field(int? maxLines, String hint) => _boilerplate(
        RawTextField(
          style: const TextStyle(color: TestColors.black, fontSize: 34),
          maxLines: maxLines,
          hintText: hint,
          builder: (context, field) =>
              RawTextFieldHint(field: field, hint: Text(field.hintText!)),
        ),
      );
      await tester.pumpWidget(field(null, placeholder));
      final oneLine = tester.getSize(find.text(placeholder));

      await tester.pumpWidget(field(3, multiline));
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text(multiline),
      );
      expect(paragraph.maxLines, 3);
      expect(paragraph.size.width, greaterThanOrEqualTo(oneLine.width));
      expect(paragraph.size.height, greaterThanOrEqualTo(oneLine.height));
    });

    testWidgets("a hint's own maxLines wins", (tester) async {
      await tester.pumpWidget(
        _boilerplate(
          RawTextField(
            maxLines: 3,
            hintText: longHint,
            builder: (context, field) => RawTextFieldHint(
              field: field,
              hint: Text(field.hintText!, maxLines: 1),
            ),
          ),
        ),
      );
      final paragraph = tester.renderObject<RenderParagraph>(
        find.text(longHint),
      );
      expect(paragraph.maxLines, 1);
    });
  });
}
