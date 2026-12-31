// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Material's TextFormField behaviour tests (material_ui 1.12.0,
// test/text_form_field_test.dart), run on RawTextFormField with the
// stand-ins in test_app.dart. Not here: what tests InputDecoration or
// InputDecorator (the design system draws the frame), Material's pixels
// and Material's theme values and widgets.

import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:ui_core/ui_core.dart';

import 'clipboard_utils.dart';
import 'editable_text_utils.dart';
import 'test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final mockClipboard = MockClipboard();
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
        SystemChannels.platform,
        mockClipboard.handleMethodCall,
      );

  setUp(() async {
    // Fill the clipboard so that the Paste option is available in the text
    // selection menu.
    await Clipboard.setData(const ClipboardData(text: 'Clipboard data'));
  });

  testWidgets(
    'can use the desktop cut/copy/paste buttons on Mac',
    (WidgetTester tester) async {
      final controller = TextEditingController(text: 'blah1 blah2');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        TestApp(
          home: TestMaterial(
            child: Center(
              child: RawTextFormField(
                builder: materialFrame,
                controller: controller,
              ),
            ),
          ),
        ),
      );

      // Initially, the menu is not shown and there is no selection.
      expect(findMenuButtons(), findsNothing);
      expect(
        controller.selection,
        const TextSelection(baseOffset: -1, extentOffset: -1),
      );

      final Offset midBlah1 = textOffsetToPosition(tester, 2);

      // Right clicking shows the menu.
      final TestGesture gesture = await tester.startGesture(
        midBlah1,
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(
        controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Cut'), findsOneWidget);
      expect(find.text('Paste'), findsOneWidget);

      // Copy the first word.
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(controller.text, 'blah1 blah2');
      expect(
        controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );
      expect(findMenuButtons(), findsNothing);

      // Paste it at the end.
      await gesture.down(textOffsetToPosition(tester, controller.text.length));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(
        controller.selection,
        const TextSelection.collapsed(
          offset: 11,
          affinity: TextAffinity.upstream,
        ),
      );
      expect(find.text('Cut'), findsNothing);
      expect(find.text('Copy'), findsNothing);
      expect(find.text('Paste'), findsOneWidget);
      await tester.tap(find.text('Paste'));
      await tester.pumpAndSettle();
      expect(controller.text, 'blah1 blah2blah1');
      expect(controller.selection, const TextSelection.collapsed(offset: 16));

      // Cut the first word.
      await gesture.down(midBlah1);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('Cut'), findsOneWidget);
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Paste'), findsOneWidget);
      expect(
        controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );
      await tester.tap(find.text('Cut'));
      await tester.pumpAndSettle();
      expect(controller.text, ' blah2blah1');
      expect(
        controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 0),
      );
      expect(findMenuButtons(), findsNothing);
    },
    variant: const TargetPlatformVariant(<TargetPlatform>{
      TargetPlatform.macOS,
    }),
    skip: kIsWeb, // [intended] we don't supply the cut/copy/paste buttons on the web.
  );

  testWidgets(
    'can use the desktop cut/copy/paste buttons on Windows and Linux',
    (WidgetTester tester) async {
      final controller = TextEditingController(text: 'blah1 blah2');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        TestApp(
          home: TestMaterial(
            child: Center(
              child: RawTextFormField(
                builder: materialFrame,
                controller: controller,
              ),
            ),
          ),
        ),
      );

      // Initially, the menu is not shown and there is no selection.
      expect(findMenuButtons(), findsNothing);
      expect(
        controller.selection,
        const TextSelection(baseOffset: -1, extentOffset: -1),
      );

      final Offset midBlah1 = textOffsetToPosition(tester, 2);

      // Right clicking shows the menu.
      TestGesture gesture = await tester.startGesture(
        midBlah1,
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await tester.pump();
      await gesture.up();
      await gesture.removePointer();
      await tester.pumpAndSettle();
      expect(controller.selection, const TextSelection.collapsed(offset: 2));
      expect(find.text('Cut'), findsNothing);
      expect(find.text('Copy'), findsNothing);
      expect(find.text('Paste'), findsOneWidget);
      expect(find.text('Select all'), findsOneWidget);

      // Double tap to select the first word, then right click to show the menu.
      final Offset startBlah1 = textOffsetToPosition(tester, 0);
      gesture = await tester.startGesture(
        startBlah1,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.down(startBlah1);
      await tester.pump();
      await gesture.up();
      await gesture.removePointer();
      await tester.pumpAndSettle();
      expect(
        controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );
      expect(find.text('Cut'), findsNothing);
      expect(find.text('Copy'), findsNothing);
      expect(find.text('Paste'), findsNothing);
      expect(find.text('Select all'), findsNothing);
      gesture = await tester.startGesture(
        midBlah1,
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await tester.pump();
      await gesture.up();
      await gesture.removePointer();
      await tester.pumpAndSettle();
      expect(
        controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );
      expect(find.text('Cut'), findsOneWidget);
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Paste'), findsOneWidget);

      // Copy the first word.
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(controller.text, 'blah1 blah2');
      expect(
        controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );
      expect(findMenuButtons(), findsNothing);

      // Paste it at the end.
      gesture = await tester.startGesture(
        textOffsetToPosition(tester, controller.text.length),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await gesture.up();
      await gesture.removePointer();
      expect(
        controller.selection,
        const TextSelection.collapsed(
          offset: 11,
          affinity: TextAffinity.upstream,
        ),
      );
      gesture = await tester.startGesture(
        textOffsetToPosition(tester, controller.text.length),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await tester.pump();
      await gesture.up();
      await gesture.removePointer();
      await tester.pumpAndSettle();
      expect(
        controller.selection,
        const TextSelection.collapsed(
          offset: 11,
          affinity: TextAffinity.upstream,
        ),
      );
      expect(find.text('Cut'), findsNothing);
      expect(find.text('Copy'), findsNothing);
      expect(find.text('Paste'), findsOneWidget);
      await tester.tap(find.text('Paste'));
      await tester.pumpAndSettle();
      expect(controller.text, 'blah1 blah2blah1');
      expect(controller.selection, const TextSelection.collapsed(offset: 16));

      // Cut the first word.
      gesture = await tester.startGesture(
        midBlah1,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 100));
      await gesture.down(startBlah1);
      await tester.pump();
      await gesture.up();
      await gesture.removePointer();
      await tester.pumpAndSettle();
      expect(
        controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );
      expect(find.text('Cut'), findsNothing);
      expect(find.text('Copy'), findsNothing);
      expect(find.text('Paste'), findsNothing);
      expect(find.text('Select all'), findsNothing);
      gesture = await tester.startGesture(
        textOffsetToPosition(tester, controller.text.length),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await tester.pump();
      await gesture.up();
      await gesture.removePointer();
      await tester.pumpAndSettle();
      expect(
        controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 5),
      );
      expect(find.text('Cut'), findsOneWidget);
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Paste'), findsOneWidget);
      await tester.tap(find.text('Cut'));
      await tester.pumpAndSettle();
      expect(controller.text, ' blah2blah1');
      expect(
        controller.selection,
        const TextSelection(baseOffset: 0, extentOffset: 0),
      );
      expect(findMenuButtons(), findsNothing);
    },
    variant: const TargetPlatformVariant(<TargetPlatform>{
      TargetPlatform.linux,
      TargetPlatform.windows,
    }),
    skip: kIsWeb, // [intended] we don't supply the cut/copy/paste buttons on the web.
  );

  testWidgets(
    '$SelectionOverlay is not leaking',
    (WidgetTester tester) async {
      final controller = TextEditingController(text: 'blah1 blah2');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        TestApp(
          home: TestMaterial(
            child: Center(
              child: RawTextField(
                builder: materialFrame,
                controller: controller,
              ),
            ),
          ),
        ),
      );

      final Offset startBlah1 = textOffsetToPosition(tester, 0);
      await tester.tapAt(startBlah1);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tapAt(startBlah1);
      await tester.pumpAndSettle();
      await tester.pump();
    },
    skip: kIsWeb, // [intended] we don't supply the cut/copy/paste buttons on the web.
  );

  testWidgets(
    'the desktop cut/copy/paste buttons are disabled for read-only obscured form fields',
    (WidgetTester tester) async {
      final controller = TextEditingController(text: 'blah1 blah2');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        TestApp(
          home: TestMaterial(
            child: Center(
              child: RawTextFormField(
                builder: materialFrame,
                readOnly: true,
                obscureText: true,
                controller: controller,
              ),
            ),
          ),
        ),
      );

      // Initially, the menu is not shown and there is no selection.
      expect(findMenuButtons(), findsNothing);
      const invalidSelection = TextSelection(baseOffset: -1, extentOffset: -1);
      expect(controller.selection, invalidSelection);

      final Offset midBlah1 = textOffsetToPosition(tester, 2);

      // Right clicking shows the menu.
      final TestGesture gesture = await tester.startGesture(
        midBlah1,
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(controller.selection, invalidSelection);
      expect(find.text('Copy'), findsNothing);
      expect(find.text('Cut'), findsNothing);
      expect(find.text('Paste'), findsNothing);
      expect(findMenuButtons(), findsNothing);
    },
    variant: TargetPlatformVariant.desktop(),
    skip: kIsWeb, // [intended] we don't supply the cut/copy/paste buttons on the web.
  );

  testWidgets(
    'the desktop cut/copy buttons are disabled for obscured form fields',
    (WidgetTester tester) async {
      final controller = TextEditingController(text: 'blah1 blah2');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        TestApp(
          home: TestMaterial(
            child: Center(
              child: RawTextFormField(
                builder: materialFrame,
                obscureText: true,
                controller: controller,
              ),
            ),
          ),
        ),
      );

      // Initially, the menu is not shown and there is no selection.
      expect(findMenuButtons(), findsNothing);
      const invalidSelection = TextSelection(baseOffset: -1, extentOffset: -1);
      expect(controller.selection, invalidSelection);

      final Offset midBlah1 = textOffsetToPosition(tester, 2);

      // Make a selection.
      await tester.tapAt(midBlah1);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
      await tester.pump();
      expect(
        controller.selection,
        const TextSelection(baseOffset: 2, extentOffset: 0),
      );

      // Right clicking shows the menu.
      final TestGesture gesture = await tester.startGesture(
        midBlah1,
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.text('Copy'), findsNothing);
      expect(find.text('Cut'), findsNothing);
      expect(find.text('Paste'), findsOneWidget);
    },
    variant: TargetPlatformVariant.desktop(),
    skip: kIsWeb, // [intended] we don't supply the cut/copy/paste buttons on the web.
  );

  testWidgets(
    'RawTextFormField accepts RawTextField.noMaxLength as value to maxLength parameter',
    (WidgetTester tester) async {
      bool asserted;
      try {
        RawTextFormField(
          builder: materialFrame,
          maxLength: RawTextField.noMaxLength,
        );
        asserted = false;
      } catch (e) {
        asserted = true;
      }
      expect(asserted, false);
    },
  );

  testWidgets('Passes textAlign to underlying RawTextField', (
    WidgetTester tester,
  ) async {
    const TextAlign alignment = TextAlign.center;

    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              textAlign: alignment,
            ),
          ),
        ),
      ),
    );

    final Finder textFieldFinder = find.byType(RawTextField);
    expect(textFieldFinder, findsOneWidget);

    final RawTextField textFieldWidget = tester.widget(textFieldFinder);
    expect(textFieldWidget.textAlign, alignment);
  });

  testWidgets('Passes scrollPhysics to underlying RawTextField', (
    WidgetTester tester,
  ) async {
    const scrollPhysics = ScrollPhysics();

    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              scrollPhysics: scrollPhysics,
            ),
          ),
        ),
      ),
    );

    final Finder textFieldFinder = find.byType(RawTextField);
    expect(textFieldFinder, findsOneWidget);

    final RawTextField textFieldWidget = tester.widget(textFieldFinder);
    expect(textFieldWidget.scrollPhysics, scrollPhysics);
  });

  testWidgets('Passes textInputAction to underlying RawTextField', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              textInputAction: TextInputAction.next,
            ),
          ),
        ),
      ),
    );

    final Finder textFieldFinder = find.byType(RawTextField);
    expect(textFieldFinder, findsOneWidget);

    final RawTextField textFieldWidget = tester.widget(textFieldFinder);
    expect(textFieldWidget.textInputAction, TextInputAction.next);
  });

  testWidgets('Passes onEditingComplete to underlying RawTextField', (
    WidgetTester tester,
  ) async {
    void onEditingComplete() {}

    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              onEditingComplete: onEditingComplete,
            ),
          ),
        ),
      ),
    );

    final Finder textFieldFinder = find.byType(RawTextField);
    expect(textFieldFinder, findsOneWidget);

    final RawTextField textFieldWidget = tester.widget(textFieldFinder);
    expect(textFieldWidget.onEditingComplete, onEditingComplete);
  });

  testWidgets('Passes cursor attributes to underlying RawTextField', (
    WidgetTester tester,
  ) async {
    const cursorWidth = 3.14;
    const cursorHeight = 6.28;
    const cursorRadius = Radius.circular(4);
    const Color cursorColor = TestColors.purple;

    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              cursorWidth: cursorWidth,
              cursorHeight: cursorHeight,
              cursorRadius: cursorRadius,
              cursorColor: cursorColor,
            ),
          ),
        ),
      ),
    );

    final Finder textFieldFinder = find.byType(RawTextField);
    expect(textFieldFinder, findsOneWidget);

    final RawTextField textFieldWidget = tester.widget(textFieldFinder);
    expect(textFieldWidget.cursorWidth, cursorWidth);
    expect(textFieldWidget.cursorHeight, cursorHeight);
    expect(textFieldWidget.cursorRadius, cursorRadius);
    expect(textFieldWidget.cursorColor, cursorColor);
  });

  testWidgets('onFieldSubmit callbacks are called', (
    WidgetTester tester,
  ) async {
    var called = false;

    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              onFieldSubmitted: (String value) {
                called = true;
              },
            ),
          ),
        ),
      ),
    );

    await tester.showKeyboard(find.byType(RawTextField));
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(called, true);
  });

  testWidgets('onChanged callbacks are called', (WidgetTester tester) async {
    late String value;

    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              onChanged: (String v) {
                value = v;
              },
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(RawTextField), 'Soup');
    await tester.pump();
    expect(value, 'Soup');
  });

  testWidgets('autovalidateMode is passed to super', (
    WidgetTester tester,
  ) async {
    var validateCalled = 0;

    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              autovalidateMode: AutovalidateMode.always,
              validator: (String? value) {
                validateCalled++;
                return null;
              },
            ),
          ),
        ),
      ),
    );

    expect(validateCalled, 1);
    await tester.enterText(find.byType(RawTextField), 'a');
    await tester.pump();
    expect(validateCalled, 2);
  });

  testWidgets('validate is called if widget is enabled', (
    WidgetTester tester,
  ) async {
    var validateCalled = 0;

    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              autovalidateMode: AutovalidateMode.always,
              validator: (String? value) {
                validateCalled += 1;
                return null;
              },
            ),
          ),
        ),
      ),
    );

    expect(validateCalled, 1);
    await tester.enterText(find.byType(RawTextField), 'a');
    await tester.pump();
    expect(validateCalled, 2);
  });

  testWidgets(
    'readonly text form field will hide cursor by default',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        TestApp(
          home: TestMaterial(
            child: Center(
              child: RawTextFormField(
                builder: materialFrame,
                initialValue: 'readonly',
                readOnly: true,
              ),
            ),
          ),
        ),
      );

      await tester.showKeyboard(find.byType(RawTextFormField));
      expect(tester.testTextInput.hasAnyClients, false);

      await tester.tap(find.byType(RawTextField));
      await tester.pump();
      expect(tester.testTextInput.hasAnyClients, false);

      await tester.longPress(find.byType(RawTextFormField));
      await tester.pump();

      // Context menu should not have paste.
      expect(find.text('Select all'), findsOneWidget);
      expect(find.text('Paste'), findsNothing);

      final EditableTextState editableTextState = tester.firstState(
        find.byType(EditableText),
      );
      final RenderEditable renderEditable = editableTextState.renderEditable;

      // Make sure it does not paint caret for a period of time.
      await tester.pump(const Duration(milliseconds: 200));
      expect(renderEditable, paintsExactlyCountTimes(#drawRect, 0));

      await tester.pump(const Duration(milliseconds: 200));
      expect(renderEditable, paintsExactlyCountTimes(#drawRect, 0));

      await tester.pump(const Duration(milliseconds: 200));
      expect(renderEditable, paintsExactlyCountTimes(#drawRect, 0));
    },
    // Its field is painted once more, on a canvas that keeps no layers.
    experimentalLeakTesting: LeakTesting.settings.withIgnored(
      classes: ['LeaderLayer'],
    ),
    skip: isBrowser,
  ); // [intended] We do not use Flutter-rendered context menu on the Web.

  testWidgets('onTap is called upon tap', (WidgetTester tester) async {
    var tapCount = 0;
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              onTap: () {
                tapCount += 1;
              },
            ),
          ),
        ),
      ),
    );

    expect(tapCount, 0);
    await tester.tap(find.byType(RawTextField));
    // Wait a bit so they're all single taps and not double taps.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byType(RawTextField));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byType(RawTextField));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tapCount, 3);
  });
  testWidgets('onTap is called upon tap', (WidgetTester tester) async {
    var tapCount = 0;
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              onTap: () {
                tapCount += 1;
              },
            ),
          ),
        ),
      ),
    );

    expect(tapCount, 0);
    await tester.tap(find.byType(RawTextField));
    // Wait a bit so they're all single taps and not double taps.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byType(RawTextField));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byType(RawTextField));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tapCount, 3);
  });

  testWidgets('onTapOutside is called upon tap outside', (
    WidgetTester tester,
  ) async {
    var tapOutsideCount = 0;
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: Column(
              children: <Widget>[
                const Text('Outside'),
                RawTextFormField(
                  builder: materialFrame,
                  autofocus: true,
                  onTapOutside: (PointerEvent event) {
                    tapOutsideCount += 1;
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(); // Wait for autofocus to take effect.

    expect(tapOutsideCount, 0);
    await tester.tap(find.byType(RawTextFormField));
    await tester.tap(find.text('Outside'));
    await tester.tap(find.text('Outside'));
    await tester.tap(find.text('Outside'));
    expect(tapOutsideCount, 3);
  });

  // Regression test for https://github.com/flutter/flutter/issues/127597.
  testWidgets(
    'The second RawTextFormField is clicked, triggers the onTapOutside callback of the previous RawTextFormField',
    (WidgetTester tester) async {
      final GlobalKey keyA = GlobalKey();
      final GlobalKey keyB = GlobalKey();
      final GlobalKey keyC = GlobalKey();
      var outsideClickA = false;
      var outsideClickB = false;
      var outsideClickC = false;
      await tester.pumpWidget(
        TestApp(
          home: Align(
            alignment: Alignment.topLeft,
            child: Column(
              children: <Widget>[
                const Text('Outside'),
                TestMaterial(
                  child: RawTextFormField(
                    builder: materialFrame,
                    key: keyA,
                    groupId: 'Group A',
                    onTapOutside: (PointerDownEvent event) {
                      outsideClickA = true;
                    },
                  ),
                ),
                TestMaterial(
                  child: RawTextFormField(
                    builder: materialFrame,
                    key: keyB,
                    groupId: 'Group B',
                    onTapOutside: (PointerDownEvent event) {
                      outsideClickB = true;
                    },
                  ),
                ),
                TestMaterial(
                  child: RawTextFormField(
                    builder: materialFrame,
                    key: keyC,
                    groupId: 'Group C',
                    onTapOutside: (PointerDownEvent event) {
                      outsideClickC = true;
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pump();

      Future<void> click(Finder finder) async {
        await tester.tap(finder);
        await tester.enterText(finder, 'Hello');
        await tester.pump();
      }

      expect(outsideClickA, false);
      expect(outsideClickB, false);
      expect(outsideClickC, false);

      await click(find.byKey(keyA));
      await tester.showKeyboard(find.byKey(keyA));
      await tester.idle();
      expect(outsideClickA, false);
      expect(outsideClickB, false);
      expect(outsideClickC, false);

      await click(find.byKey(keyB));
      expect(outsideClickA, true);
      expect(outsideClickB, false);
      expect(outsideClickC, false);

      await click(find.byKey(keyC));
      expect(outsideClickA, true);
      expect(outsideClickB, true);
      expect(outsideClickC, false);

      await tester.tap(find.text('Outside'));
      expect(outsideClickA, true);
      expect(outsideClickB, true);
      expect(outsideClickC, true);
    },
  );

  // Regression test for https://github.com/flutter/flutter/issues/54472.
  testWidgets('reset resets the text fields value to the initialValue', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              initialValue: 'initialValue',
            ),
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(RawTextFormField), 'changedValue');

    final FormFieldState<String> state = tester.state<FormFieldState<String>>(
      find.byType(RawTextFormField),
    );
    state.reset();

    expect(find.text('changedValue'), findsNothing);
    expect(find.text('initialValue'), findsOneWidget);
  });

  testWidgets(
    'reset resets the text fields value to the controller initial value',
    (WidgetTester tester) async {
      final controller = TextEditingController(text: 'initialValue');
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        TestApp(
          home: TestMaterial(
            child: Center(
              child: RawTextFormField(
                builder: materialFrame,
                controller: controller,
              ),
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(RawTextFormField), 'changedValue');

      final FormFieldState<String> state = tester.state<FormFieldState<String>>(
        find.byType(RawTextFormField),
      );
      state.reset();

      expect(find.text('changedValue'), findsNothing);
      expect(find.text('initialValue'), findsOneWidget);
    },
  );

  // Regression test for https://github.com/flutter/flutter/issues/34847.
  testWidgets(
    "didChange resets the text field's value to empty when passed null",
    (WidgetTester tester) async {
      await tester.pumpWidget(
        TestApp(
          home: TestMaterial(
            child: Center(child: RawTextFormField(builder: materialFrame)),
          ),
        ),
      );

      await tester.enterText(find.byType(RawTextFormField), 'changedValue');
      await tester.pump();
      expect(find.text('changedValue'), findsOneWidget);

      final FormFieldState<String> state = tester.state<FormFieldState<String>>(
        find.byType(RawTextFormField),
      );
      state.didChange(null);

      expect(find.text('changedValue'), findsNothing);
      expect(find.text(''), findsOneWidget);
    },
  );

  // Regression test for https://github.com/flutter/flutter/issues/34847.
  testWidgets(
    "reset resets the text field's value to empty when initialValue is null",
    (WidgetTester tester) async {
      await tester.pumpWidget(
        TestApp(
          home: TestMaterial(
            child: Center(child: RawTextFormField(builder: materialFrame)),
          ),
        ),
      );

      await tester.enterText(find.byType(RawTextFormField), 'changedValue');
      await tester.pump();
      expect(find.text('changedValue'), findsOneWidget);

      final FormFieldState<String> state = tester.state<FormFieldState<String>>(
        find.byType(RawTextFormField),
      );
      state.reset();

      expect(find.text('changedValue'), findsNothing);
      expect(find.text(''), findsOneWidget);
    },
  );

  // Regression test for https://github.com/flutter/flutter/issues/54472.
  testWidgets('didChange changes text fields value', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              initialValue: 'initialValue',
            ),
          ),
        ),
      ),
    );

    expect(find.text('initialValue'), findsOneWidget);

    final FormFieldState<String> state = tester.state<FormFieldState<String>>(
      find.byType(RawTextFormField),
    );
    state.didChange('changedValue');

    expect(find.text('initialValue'), findsNothing);
    expect(find.text('changedValue'), findsOneWidget);
  });

  testWidgets('onChanged callbacks value and FormFieldState.value are sync', (
    WidgetTester tester,
  ) async {
    var called = false;

    late FormFieldState<String> state;

    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              onChanged: (String value) {
                called = true;
                expect(value, state.value);
              },
            ),
          ),
        ),
      ),
    );

    state = tester.state<FormFieldState<String>>(find.byType(RawTextFormField));

    await tester.enterText(find.byType(RawTextField), 'Soup');

    expect(called, true);
  });

  testWidgets('autofillHints is passed to super', (WidgetTester tester) async {
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              autofillHints: const <String>[AutofillHints.countryName],
            ),
          ),
        ),
      ),
    );

    final RawTextField widget = tester.widget(find.byType(RawTextField));
    expect(
      widget.autofillHints,
      equals(const <String>[AutofillHints.countryName]),
    );
  });

  testWidgets('autovalidateMode is passed to super', (
    WidgetTester tester,
  ) async {
    var validateCalled = 0;

    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: TestScaffold(
            body: RawTextFormField(
              builder: materialFrame,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (String? value) {
                validateCalled++;
                return null;
              },
            ),
          ),
        ),
      ),
    );

    expect(validateCalled, 0);
    await tester.enterText(find.byType(RawTextField), 'a');
    await tester.pump();
    expect(validateCalled, 1);
  });

  testWidgets('textSelectionControls is passed to super', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: TestScaffold(
            body: RawTextFormField(
              builder: materialFrame,
              selectionControls: RawTextSelectionControls.platform(
                TargetPlatform.android,
              ),
            ),
          ),
        ),
      ),
    );

    final RawTextField widget = tester.widget(find.byType(RawTextField));
    expect(
      widget.selectionControls,
      equals(RawTextSelectionControls.platform(TargetPlatform.android)),
    );
  });

  testWidgets('Passes scrollController to underlying RawTextField', (
    WidgetTester tester,
  ) async {
    final scrollController = ScrollController();
    addTearDown(scrollController.dispose);

    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              scrollController: scrollController,
            ),
          ),
        ),
      ),
    );

    final Finder textFieldFinder = find.byType(RawTextField);
    expect(textFieldFinder, findsOneWidget);

    final RawTextField textFieldWidget = tester.widget(textFieldFinder);
    expect(textFieldWidget.scrollController, scrollController);
  });

  testWidgets('RawTextFormField changes mouse cursor when hovered', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: MouseRegion(
            cursor: SystemMouseCursors.forbidden,
            child: RawTextFormField(
              builder: materialFrame,
              mouseCursor: SystemMouseCursors.grab,
            ),
          ),
        ),
      ),
    );

    // Center, which is within the area
    final Offset center = tester.getCenter(find.byType(RawTextFormField));
    // Top left, which is also within the area
    final Offset edge =
        tester.getTopLeft(find.byType(RawTextFormField)) + const Offset(1, 1);

    final TestGesture gesture = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
      pointer: 1,
    );
    await gesture.addPointer(location: center);

    await tester.pump();

    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.grab,
    );

    // Test default cursor
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: MouseRegion(
            cursor: SystemMouseCursors.forbidden,
            child: RawTextFormField(builder: materialFrame),
          ),
        ),
      ),
    );

    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.text,
    );
    await gesture.moveTo(edge);
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.text,
    );
    await gesture.moveTo(center);

    // Test default cursor when disabled
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: MouseRegion(
            cursor: SystemMouseCursors.forbidden,
            child: RawTextFormField(builder: materialFrame, enabled: false),
          ),
        ),
      ),
    );

    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.basic,
    );
    await gesture.moveTo(edge);
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.basic,
    );
    await gesture.moveTo(center);
  });

  // Regression test for https://github.com/flutter/flutter/issues/101587.
  testWidgets(
    'Right clicking menu behavior',
    (WidgetTester tester) async {
      final controller = TextEditingController(text: 'blah1 blah2');
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        TestApp(
          home: TestMaterial(
            child: Center(
              child: RawTextFormField(
                builder: materialFrame,
                controller: controller,
              ),
            ),
          ),
        ),
      );

      // Initially, the menu is not shown and there is no selection.
      expect(findMenuButtons(), findsNothing);
      expect(
        controller.selection,
        const TextSelection(baseOffset: -1, extentOffset: -1),
      );

      final Offset midBlah1 = textOffsetToPosition(tester, 2);
      final Offset midBlah2 = textOffsetToPosition(tester, 8);

      // Right click the second word.
      final TestGesture gesture = await tester.startGesture(
        midBlah2,
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      switch (defaultTargetPlatform) {
        case TargetPlatform.iOS:
        case TargetPlatform.macOS:
          expect(
            controller.selection,
            const TextSelection(baseOffset: 6, extentOffset: 11),
          );
          expect(find.text('Cut'), findsOneWidget);
          expect(find.text('Copy'), findsOneWidget);
          expect(find.text('Paste'), findsOneWidget);

        case TargetPlatform.android:
        case TargetPlatform.fuchsia:
        case TargetPlatform.linux:
        case TargetPlatform.windows:
          expect(
            controller.selection,
            const TextSelection.collapsed(offset: 8),
          );
          expect(find.text('Cut'), findsNothing);
          expect(find.text('Copy'), findsNothing);
          expect(find.text('Paste'), findsOneWidget);
          expect(find.text('Select all'), findsOneWidget);
      }

      // Right click the first word.
      await gesture.down(midBlah1);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      switch (defaultTargetPlatform) {
        case TargetPlatform.iOS:
        case TargetPlatform.macOS:
          expect(
            controller.selection,
            const TextSelection(baseOffset: 0, extentOffset: 5),
          );
          expect(find.text('Cut'), findsOneWidget);
          expect(find.text('Copy'), findsOneWidget);
          expect(find.text('Paste'), findsOneWidget);

        case TargetPlatform.android:
        case TargetPlatform.fuchsia:
        case TargetPlatform.linux:
        case TargetPlatform.windows:
          expect(
            controller.selection,
            const TextSelection.collapsed(offset: 8),
          );
          expect(find.text('Cut'), findsNothing);
          expect(find.text('Copy'), findsNothing);
          expect(find.text('Paste'), findsNothing);
          expect(find.text('Select all'), findsNothing);
      }
    },
    variant: TargetPlatformVariant.all(),
    skip: kIsWeb, // [intended] we don't supply the cut/copy/paste buttons on the web.
  );

  testWidgets('magnifierConfiguration passes through to EditableText', (
    WidgetTester tester,
  ) async {
    final myTextMagnifierConfiguration = TextMagnifierConfiguration(
      magnifierBuilder:
          (
            BuildContext context,
            MagnifierController controller,
            ValueNotifier<MagnifierInfo> notifier,
          ) {
            return const Placeholder();
          },
    );

    await tester.pumpWidget(
      TestApp(
        home: TestScaffold(
          body: RawTextFormField(
            builder: materialFrame,
            magnifierConfiguration: myTextMagnifierConfiguration,
          ),
        ),
      ),
    );

    expect(find.byType(EditableText), findsOneWidget);

    final EditableText editableText = tester.widget(find.byType(EditableText));
    expect(
      editableText.magnifierConfiguration,
      equals(myTextMagnifierConfiguration),
    );
  });

  testWidgets('Passes undoController to undoController RawTextField', (
    WidgetTester tester,
  ) async {
    final undoController = UndoHistoryController(value: UndoHistoryValue.empty);
    addTearDown(undoController.dispose);

    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              undoController: undoController,
            ),
          ),
        ),
      ),
    );

    final Finder textFieldFinder = find.byType(RawTextField);
    expect(textFieldFinder, findsOneWidget);

    final RawTextField textFieldWidget = tester.widget(textFieldFinder);
    expect(textFieldWidget.undoController, undoController);
  });

  testWidgets(
    'Passes cursorOpacityAnimates to cursorOpacityAnimates RawTextField',
    (WidgetTester tester) async {
      const cursorOpacityAnimates = true;

      await tester.pumpWidget(
        TestApp(
          home: TestMaterial(
            child: Center(
              child: RawTextFormField(
                builder: materialFrame,
                cursorOpacityAnimates: cursorOpacityAnimates,
              ),
            ),
          ),
        ),
      );

      final Finder textFieldFinder = find.byType(RawTextField);
      expect(textFieldFinder, findsOneWidget);

      final RawTextField textFieldWidget = tester.widget(textFieldFinder);
      expect(textFieldWidget.cursorOpacityAnimates, cursorOpacityAnimates);
    },
  );

  testWidgets(
    'Passes contentInsertionConfiguration to contentInsertionConfiguration RawTextField',
    (WidgetTester tester) async {
      final contentInsertionConfiguration = ContentInsertionConfiguration(
        onContentInserted: (KeyboardInsertedContent value) {},
      );

      await tester.pumpWidget(
        TestApp(
          home: TestMaterial(
            child: Center(
              child: RawTextFormField(
                builder: materialFrame,
                contentInsertionConfiguration: contentInsertionConfiguration,
              ),
            ),
          ),
        ),
      );

      final Finder textFieldFinder = find.byType(RawTextField);
      expect(textFieldFinder, findsOneWidget);

      final RawTextField textFieldWidget = tester.widget(textFieldFinder);
      expect(
        textFieldWidget.contentInsertionConfiguration,
        contentInsertionConfiguration,
      );
    },
  );

  testWidgets('Passes clipBehavior to clipBehavior RawTextField', (
    WidgetTester tester,
  ) async {
    const Clip clipBehavior = Clip.antiAlias;

    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              clipBehavior: clipBehavior,
            ),
          ),
        ),
      ),
    );

    final Finder textFieldFinder = find.byType(RawTextField);
    expect(textFieldFinder, findsOneWidget);

    final RawTextField textFieldWidget = tester.widget(textFieldFinder);
    expect(textFieldWidget.clipBehavior, clipBehavior);
  });

  testWidgets('Passes canRequestFocus to canRequestFocus RawTextField', (
    WidgetTester tester,
  ) async {
    const canRequestFocus = false;

    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              canRequestFocus: canRequestFocus,
            ),
          ),
        ),
      ),
    );

    final Finder textFieldFinder = find.byType(RawTextField);
    expect(textFieldFinder, findsOneWidget);

    final RawTextField textFieldWidget = tester.widget(textFieldFinder);
    expect(textFieldWidget.canRequestFocus, canRequestFocus);
  });

  testWidgets(
    'Passes onAppPrivateCommand to onAppPrivateCommand RawTextField',
    (WidgetTester tester) async {
      void onAppPrivateCommand(String action, Map<String, dynamic> data) {}

      await tester.pumpWidget(
        TestApp(
          home: TestMaterial(
            child: Center(
              child: RawTextFormField(
                builder: materialFrame,
                onAppPrivateCommand: onAppPrivateCommand,
              ),
            ),
          ),
        ),
      );

      final Finder textFieldFinder = find.byType(RawTextField);
      expect(textFieldFinder, findsOneWidget);

      final RawTextField textFieldWidget = tester.widget(textFieldFinder);
      expect(textFieldWidget.onAppPrivateCommand, onAppPrivateCommand);
    },
  );

  testWidgets(
    'Passes selectionHeightStyle to selectionHeightStyle RawTextField',
    (WidgetTester tester) async {
      const BoxHeightStyle selectionHeightStyle = BoxHeightStyle.max;

      await tester.pumpWidget(
        TestApp(
          home: TestMaterial(
            child: Center(
              child: RawTextFormField(
                builder: materialFrame,
                selectionHeightStyle: selectionHeightStyle,
              ),
            ),
          ),
        ),
      );

      final Finder textFieldFinder = find.byType(RawTextField);
      expect(textFieldFinder, findsOneWidget);

      final RawTextField textFieldWidget = tester.widget(textFieldFinder);
      expect(textFieldWidget.selectionHeightStyle, selectionHeightStyle);
    },
  );

  testWidgets(
    'Passes selectionWidthStyle to selectionWidthStyle RawTextField',
    (WidgetTester tester) async {
      const BoxWidthStyle selectionWidthStyle = BoxWidthStyle.max;

      await tester.pumpWidget(
        TestApp(
          home: TestMaterial(
            child: Center(
              child: RawTextFormField(
                builder: materialFrame,
                selectionWidthStyle: selectionWidthStyle,
              ),
            ),
          ),
        ),
      );

      final Finder textFieldFinder = find.byType(RawTextField);
      expect(textFieldFinder, findsOneWidget);

      final RawTextField textFieldWidget = tester.widget(textFieldFinder);
      expect(textFieldWidget.selectionWidthStyle, selectionWidthStyle);
    },
  );

  testWidgets('Passes dragStartBehavior to dragStartBehavior RawTextField', (
    WidgetTester tester,
  ) async {
    const DragStartBehavior dragStartBehavior = DragStartBehavior.down;

    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              dragStartBehavior: dragStartBehavior,
            ),
          ),
        ),
      ),
    );

    final Finder textFieldFinder = find.byType(RawTextField);
    expect(textFieldFinder, findsOneWidget);

    final RawTextField textFieldWidget = tester.widget(textFieldFinder);
    expect(textFieldWidget.dragStartBehavior, dragStartBehavior);
  });

  testWidgets('Passes onTapAlwaysCalled to onTapAlwaysCalled RawTextField', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              onTapAlwaysCalled: true,
            ),
          ),
        ),
      ),
    );

    final Finder textFieldFinder = find.byType(RawTextField);
    expect(textFieldFinder, findsOneWidget);

    final RawTextField textFieldWidget = tester.widget(textFieldFinder);
    expect(textFieldWidget.onTapAlwaysCalled, isTrue);
  });

  testWidgets('Passes hintLocales to hintLocales RawTextField', (
    WidgetTester tester,
  ) async {
    const hintLocales = <Locale>[Locale('fr', 'FR')];
    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              hintLocales: hintLocales,
            ),
          ),
        ),
      ),
    );

    final RawTextField textFieldWidget = tester.widget(
      find.byType(RawTextField),
    );
    expect(textFieldWidget.hintLocales, hintLocales);
  });

  testWidgets('Passes through enableInlinePrediction to RawTextField', (
    WidgetTester tester,
  ) async {
    const enableInlinePrediction = false;

    await tester.pumpWidget(
      TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              enableInlinePrediction: enableInlinePrediction,
            ),
          ),
        ),
      ),
    );

    final Finder textFieldFinder = find.byType(RawTextField);
    expect(textFieldFinder, findsOneWidget);

    final RawTextField textFieldWidget = tester.widget(textFieldFinder);
    expect(textFieldWidget.enableInlinePrediction, enableInlinePrediction);
  });

  testWidgets('RawTextFormField onChanged is called when the form is reset', (
    WidgetTester tester,
  ) async {
    // Regression test for https://github.com/flutter/flutter/issues/123009.
    final stateKey = GlobalKey<FormFieldState<String>>();
    final formKey = GlobalKey<FormState>();
    var value = 'initialValue';

    await tester.pumpWidget(
      TestApp(
        home: TestScaffold(
          body: Form(
            key: formKey,
            child: RawTextFormField(
              builder: materialFrame,
              key: stateKey,
              initialValue: value,
              onChanged: (String newValue) {
                value = newValue;
              },
            ),
          ),
        ),
      ),
    );

    // Initial value is 'initialValue'.
    expect(stateKey.currentState!.value, 'initialValue');
    expect(value, 'initialValue');

    // Change value to 'changedValue'.
    await tester.enterText(find.byType(RawTextField), 'changedValue');
    expect(stateKey.currentState!.value, 'changedValue');
    expect(value, 'changedValue');

    // Should be back to 'initialValue' when the form is reset.
    formKey.currentState!.reset();
    await tester.pump();
    expect(stateKey.currentState!.value, 'initialValue');
    expect(value, 'initialValue');
  });

  testWidgets(
    'isValid returns false when forceErrorText is set and will change error display',
    (WidgetTester tester) async {
      final fieldKey1 = GlobalKey<FormFieldState<String>>();
      final fieldKey2 = GlobalKey<FormFieldState<String>>();
      const forceErrorText = 'Forcing error.';
      const validString = 'Valid string';
      String? validator(String? s) => s == validString ? null : 'Error text';

      await tester.pumpWidget(
        TestApp(
          home: MediaQuery(
            data: const MediaQueryData(),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: TestMaterial(
                  child: Form(
                    child: ListView(
                      children: <Widget>[
                        RawTextFormField(
                          builder: materialFrame,
                          key: fieldKey1,
                          initialValue: validString,
                          validator: validator,
                          autovalidateMode: AutovalidateMode.disabled,
                        ),
                        RawTextFormField(
                          builder: materialFrame,
                          key: fieldKey2,
                          initialValue: '',
                          forceErrorText: forceErrorText,
                          validator: validator,
                          autovalidateMode: AutovalidateMode.disabled,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      expect(fieldKey1.currentState!.isValid, isTrue);
      expect(fieldKey1.currentState!.hasError, isFalse);
      expect(fieldKey2.currentState!.isValid, isFalse);
      expect(fieldKey2.currentState!.hasError, isTrue);
    },
  );

  // Regression test for https://github.com/flutter/flutter/issues/135292.

  group('context menu', () {
    testWidgets(
      'iOS uses the system context menu by default if supported',
      (WidgetTester tester) async {
        tester.platformDispatcher.supportsShowingSystemContextMenu = true;
        addTearDown(() {
          tester.platformDispatcher.resetSupportsShowingSystemContextMenu();
          tester.view.reset();
        });

        final controller = TextEditingController(text: 'one two three');
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          // Don't wrap with the global View so that the change to
          // platformDispatcher is read.
          wrapWithView: false,
          View(
            view: tester.view,
            child: TestApp(
              home: TestMaterial(
                child: RawTextField(
                  builder: materialFrame,
                  controller: controller,
                ),
              ),
            ),
          ),
        );

        // No context menu shown.
        expect(find.byType(RawTextSelectionMenu), findsNothing);
        expect(find.byType(SystemContextMenu), findsNothing);

        // Double tap to select the first word and show the menu.
        await tester.tapAt(textOffsetToPosition(tester, 1));
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tapAt(textOffsetToPosition(tester, 1));
        await tester.pump(SelectionOverlay.fadeDuration);

        expect(find.byType(RawTextSelectionMenu), findsNothing);
        expect(find.byType(SystemContextMenu), findsOneWidget);
      },
      skip: kIsWeb, // [intended] on web the browser handles the context menu.
      variant: TargetPlatformVariant.only(TargetPlatform.iOS),
    );
  });

  testWidgets(
    'readOnly disallows SystemContextMenu',
    (WidgetTester tester) async {
      // Regression test for https://github.com/flutter/flutter/issues/170521.
      tester.platformDispatcher.supportsShowingSystemContextMenu = true;
      final controller = TextEditingController(text: 'abcdefghijklmnopqr');
      addTearDown(() {
        tester.platformDispatcher.resetSupportsShowingSystemContextMenu();
        tester.view.reset();
        controller.dispose();
      });

      var readOnly = true;
      late StateSetter setState;

      await tester.pumpWidget(
        // Don't wrap with the global View so that the change to
        // platformDispatcher is read.
        wrapWithView: false,
        View(
          view: tester.view,
          child: TestApp(
            home: TestMaterial(
              child: StatefulBuilder(
                builder: (BuildContext context, StateSetter setter) {
                  setState = setter;
                  return RawTextFormField(
                    builder: materialFrame,
                    readOnly: readOnly,
                    controller: controller,
                  );
                },
              ),
            ),
          ),
        ),
      );

      final Duration waitDuration =
          SelectionOverlay.fadeDuration > kDoubleTapTimeout
          ? SelectionOverlay.fadeDuration
          : kDoubleTapTimeout;

      // Double tap to select the text.
      await tester.tapAt(textOffsetToPosition(tester, 5));
      await tester.pump(kDoubleTapTimeout ~/ 2);
      await tester.tapAt(textOffsetToPosition(tester, 5));
      await tester.pump(waitDuration);

      // No error as in https://github.com/flutter/flutter/issues/170521.

      // The Flutter-drawn context menu is shown. The SystemContextMenu is not
      // shown because readOnly is true.
      expect(find.byType(RawTextSelectionMenu), findsOneWidget);
      expect(find.byType(SystemContextMenu), findsNothing);

      // Turn off readOnly and hide the context menu.
      setState(() {
        readOnly = false;
      });
      await tester.tap(find.text('Copy'));
      await tester.pump(waitDuration);

      expect(find.byType(RawTextSelectionMenu), findsNothing);
      expect(find.byType(SystemContextMenu), findsNothing);

      // Double tap to show the context menu again.
      await tester.tapAt(textOffsetToPosition(tester, 5));
      await tester.pump(kDoubleTapTimeout ~/ 2);
      await tester.tapAt(textOffsetToPosition(tester, 5));
      await tester.pump(waitDuration);

      // Now iOS is showing the SystemContextMenu while others continue to show
      // the Flutter-drawn context menu.
      switch (defaultTargetPlatform) {
        case TargetPlatform.iOS:
          expect(find.byType(SystemContextMenu), findsOneWidget);
        case TargetPlatform.macOS:
        case TargetPlatform.android:
        case TargetPlatform.fuchsia:
        case TargetPlatform.linux:
        case TargetPlatform.windows:
          expect(find.byType(RawTextSelectionMenu), findsOneWidget);
      }
    },
    variant: TargetPlatformVariant.all(),
    skip: kIsWeb, // [intended] on web the browser handles the context menu.
  );

  // Regression test for https://github.com/flutter/flutter/issues/176391.

  testWidgets('RawTextFormField does not crash at zero area', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = Size.zero;
    final controller = TextEditingController(text: 'X');
    addTearDown(tester.view.reset);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      TestApp(
        home: TestScaffold(
          body: Center(
            child: RawTextFormField(
              builder: materialFrame,
              controller: controller,
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(RawTextFormField)), Size.zero);
    controller.selection = const TextSelection.collapsed(offset: 0);
    await tester.pump();
  });

  // Regression test for https://github.com/flutter/flutter/issues/180056.
  testWidgets('RawTextFormField resets to initial value after setState', (
    WidgetTester tester,
  ) async {
    final formKey = GlobalKey<FormState>();
    final controller = TextEditingController(text: 'Initial Value');
    addTearDown(controller.dispose);

    late StateSetter setState;

    await tester.pumpWidget(
      TestApp(
        home: TestScaffold(
          body: StatefulBuilder(
            builder: (context, setter) {
              setState = setter;
              return Form(
                key: formKey,
                child: RawTextFormField(
                  builder: materialFrame,
                  controller: controller,
                ),
              );
            },
          ),
        ),
      ),
    );

    await tester.enterText(find.byType(RawTextFormField), 'Changed');
    await tester.pump();
    expect(controller.text, 'Changed');

    setState(() {});
    await tester.pump();

    formKey.currentState!.reset();
    await tester.pump();

    expect(controller.text, 'Initial Value');
  });

  testWidgets('spellCheckConfiguration passes through to EditableText', (
    WidgetTester tester,
  ) async {
    // Material's test passes TextField.materialMisspelledTextStyle; any style
    // stands in for it.
    final mySpellCheckConfiguration = SpellCheckConfiguration(
      spellCheckService: DefaultSpellCheckService(),
      misspelledTextStyle: const TextStyle(
        decoration: TextDecoration.underline,
        decorationColor: Color(0xFFF44336),
        decorationStyle: TextDecorationStyle.wavy,
      ),
    );

    await tester.pumpWidget(
      TestApp(
        home: TestScaffold(
          body: RawTextFormField(
            builder: materialFrame,
            spellCheckConfiguration: mySpellCheckConfiguration,
          ),
        ),
      ),
    );

    expect(find.byType(EditableText), findsOneWidget);

    final EditableText editableText = tester.widget(find.byType(EditableText));

    // Can't do equality comparison on spellCheckConfiguration itself because it
    // will have been copied.
    expect(
      editableText.spellCheckConfiguration?.spellCheckService,
      equals(mySpellCheckConfiguration.spellCheckService),
    );
    expect(
      editableText.spellCheckConfiguration?.misspelledTextStyle,
      equals(mySpellCheckConfiguration.misspelledTextStyle),
    );
  });

  testWidgets('Error color for cursor while validating', (
    WidgetTester tester,
  ) async {
    // Material's caret falls back to its error style's colour, then its
    // theme's error colour; the design system draws the error here, so with no
    // cursorErrorColor the caret keeps its own colour.
    const cursorColor = Color(0xff333333);
    const cursorErrorColor = Color(0xffbbbbbb);

    Widget buildWidget({Color? cursorErrorColor}) {
      return TestApp(
        home: TestMaterial(
          child: Center(
            child: RawTextFormField(
              builder: materialFrame,
              autovalidateMode: AutovalidateMode.always,
              cursorColor: cursorColor,
              cursorErrorColor: cursorErrorColor,
              validator: (String? value) {
                return 'Please enter value';
              },
            ),
          ),
        ),
      );
    }

    Future<void> runTest(Widget widget, {required Color expectedColor}) async {
      await tester.pumpWidget(widget);
      await tester.enterText(find.byType(RawTextField), 'a');
      await tester.pump();
      final EditableText textField = tester.widget(
        find.byType(EditableText).first,
      );
      expect(textField.cursorColor, expectedColor);
    }

    await runTest(buildWidget(), expectedColor: cursorColor);
    await runTest(
      buildWidget(cursorErrorColor: cursorErrorColor),
      expectedColor: cursorErrorColor,
    );
  });
}
