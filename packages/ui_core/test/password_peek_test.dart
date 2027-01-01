import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  late TextEditingController text;
  late FocusNode field, other;

  setUp(() {
    text = TextEditingController();
    field = FocusNode();
    other = FocusNode();
  });
  tearDown(() {
    text.dispose();
    field.dispose();
    other.dispose();
  });

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    harness(
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RawPasswordReveal.peek(
              textController: text,
              focusNode: field,
              builder: (context, password) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  plainField(
                    controller: text,
                    focusNode: field,
                    obscureText: password.obscured,
                  ),
                  if (password.hasButton)
                    RawPasswordPeek(
                      password: password,
                      child: RawButton(
                        onPressed: () {},
                        minimumSize: const Size(48, 48),
                        builder: (context, states, _) => const Text('eye'),
                      ),
                    ),
                ],
              ),
            ),
            Focus(
              focusNode: other,
              child: const SizedBox(width: 20, height: 20),
            ),
          ],
        ),
      ),
    ),
  );

  bool isShown(WidgetTester tester) =>
      !tester.widget<EditableText>(find.byType(EditableText)).obscureText;

  Future<void> type(WidgetTester tester, String value) async {
    field.requestFocus();
    await tester.pump();
    await tester.enterText(find.byType(EditableText), value);
    await tester.pump();
  }

  testWidgets('the button comes with the first letter and goes with the last', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('eye'), findsNothing);
    field.requestFocus();
    await tester.pump();
    expect(find.text('eye'), findsNothing, reason: 'nothing to show yet');
    await type(tester, 's');
    expect(find.text('eye'), findsOneWidget);
    await type(tester, 'secret');
    expect(find.text('eye'), findsOneWidget);
    await type(tester, '');
    expect(find.text('eye'), findsNothing);
  });

  testWidgets('a password that was already there has no button until it is '
      'typed anew', (tester) async {
    text.text = 'secret';
    await pump(tester);
    await type(tester, 'secrets');
    expect(find.text('eye'), findsNothing);
    await type(tester, '');
    await type(tester, 'n');
    expect(find.text('eye'), findsOneWidget);

    other.requestFocus();
    await tester.pump();
    await tester.pump();
    expect(find.text('eye'), findsNothing, reason: 'the focus left');
    field.requestFocus();
    await tester.pump();
    expect(find.text('eye'), findsNothing, reason: 'and came back');
    await type(tester, 'ne');
    expect(find.text('eye'), findsNothing);
  });

  for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
    testWidgets('it shows while the button is held, with a ${kind.name}', (
      tester,
    ) async {
      await pump(tester);
      await type(tester, 'secret');
      final eye = tester.getCenter(find.text('eye'));
      final hand = await tester.startGesture(eye, kind: kind);
      await tester.pump();
      expect(isShown(tester), isTrue);
      await tester.pump(const Duration(seconds: 2));
      expect(isShown(tester), isTrue, reason: 'for as long as it is held');
      await hand.up();
      await tester.pump();
      expect(isShown(tester), isFalse);
      expect(field.hasPrimaryFocus, isTrue);

      // A quick press leaves nothing shown either.
      await tester.tapAt(eye, kind: kind);
      await tester.pump();
      expect(isShown(tester), isFalse);
      await hand.removePointer();
    });
  }

  testWidgets('it hides when the pointer leaves the button or is taken away', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, 'secret');
    final eye = tester.getCenter(find.text('eye'));
    var hand = await tester.startGesture(eye);
    await hand.moveBy(const Offset(3, 3));
    await tester.pump();
    expect(isShown(tester), isTrue, reason: 'still on the button');
    await hand.moveBy(const Offset(0, 80));
    await tester.pump();
    expect(isShown(tester), isFalse);
    await hand.up();

    hand = await tester.startGesture(eye);
    await tester.pump();
    expect(isShown(tester), isTrue);
    await hand.cancel();
    await tester.pump();
    expect(isShown(tester), isFalse);
  });

  testWidgets('the secondary mouse button shows nothing', (tester) async {
    await pump(tester);
    await type(tester, 'secret');
    final hand = await tester.startGesture(
      tester.getCenter(find.text('eye')),
      kind: PointerDeviceKind.mouse,
      buttons: kSecondaryButton,
    );
    await tester.pump();
    expect(isShown(tester), isFalse);
    await hand.up();
    await hand.removePointer();
  });

  testWidgets('Alt+F8 shows it while it is held, and F8 alone does not', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, 'secret');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.f8);
    await tester.pump();
    expect(isShown(tester), isFalse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.f8);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.f8);
    await tester.pump();
    expect(isShown(tester), isTrue);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.f8);
    await tester.pump();
    expect(isShown(tester), isTrue);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.f8);
    await tester.pump();
    expect(isShown(tester), isFalse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
  });

  testWidgets('Alt+F8 shows no password that was already there', (
    tester,
  ) async {
    text.text = 'secret';
    await pump(tester);
    field.requestFocus();
    await tester.pump();
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.f8);
    await tester.pump();
    expect(isShown(tester), isFalse);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.f8);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
  });

  testWidgets('a button of the app\'s own shows none that was already there', (
    tester,
  ) async {
    text.text = 'secret';
    late RawPasswordDetails details;
    await tester.pumpWidget(
      harness(
        RawPasswordReveal.peek(
          textController: text,
          focusNode: field,
          builder: (context, password) {
            details = password;
            return plainField(controller: text, focusNode: field);
          },
        ),
      ),
    );
    field.requestFocus();
    await tester.pump();
    details.toggle();
    await tester.pump();
    expect(details.obscured, isTrue);
  });

  testWidgets('a screen reader shows it until more is typed', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(tester);
    await type(tester, 'secret');
    final button = find.semantics.byLabel('Show password');
    expect(
      button,
      isSemantics(
        isButton: true,
        hasTapAction: true,
        hasSelectedState: true,
        isSelected: false,
      ),
    );
    tester.semantics.tap(button);
    await tester.pump();
    expect(isShown(tester), isTrue);
    expect(find.semantics.byLabel('Hide password'), findsOne);

    await type(tester, 'secrets');
    expect(isShown(tester), isFalse);

    tester.semantics.tap(find.semantics.byLabel('Show password'));
    await tester.pump();
    other.requestFocus();
    await tester.pump();
    await tester.pump();
    expect(isShown(tester), isFalse, reason: 'the focus left');
    semantics.dispose();
  });

  testWidgets('typing while the button is held hides nothing', (tester) async {
    await pump(tester);
    await type(tester, 'secret');
    final hand = await tester.startGesture(tester.getCenter(find.text('eye')));
    await tester.pump();
    tester.testTextInput.enterText('secrets');
    await tester.pump();
    expect(isShown(tester), isTrue);
    tester.testTextInput.enterText('');
    await tester.pump();
    expect(isShown(tester), isFalse, reason: 'nothing is left to show');
    await hand.up();
  });

  testWidgets('the button is no Tab stop', (tester) async {
    await pump(tester);
    await type(tester, 'secret');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(other.hasPrimaryFocus, isTrue);
  });

  testWidgets('another password field keeps its button as it is', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        Center(
          child: RawPasswordReveal(
            builder: (context, password) {
              expect(password.hasButton, isTrue);
              return RawPasswordPeek(
                password: password,
                child: RawButton(
                  onPressed: password.toggle,
                  builder: (context, states, _) =>
                      Text(password.obscured ? 'hidden' : 'shown'),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('hidden'));
    await tester.pump();
    expect(find.text('shown'), findsOneWidget);
  });
}
