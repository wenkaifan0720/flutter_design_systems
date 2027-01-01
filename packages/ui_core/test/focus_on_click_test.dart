// A control that asks for it takes the focus from the mouse and shows it, as on
// the desktops of Windows; no other does, and a finger changes nothing.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

const _first = ValueKey('first'), _second = ValueKey('second');

Widget _face(Key key, Set<WidgetState> states) => SizedBox(
  key: key,
  width: 80,
  height: 40,
  child: Text(states.contains(WidgetState.focused) ? 'on' : 'off'),
);

Widget _button(Key key, {bool focusOnClick = true, VoidCallback? onPressed}) =>
    RawButton(
      focusOnClick: focusOnClick,
      onPressed: onPressed ?? () {},
      builder: (context, states, _) => _face(key, states),
    );

String _shown(WidgetTester tester, Key key) => tester
    .widget<Text>(
      find.descendant(of: find.byKey(key), matching: find.byType(Text)),
    )
    .data!;

Future<void> _press(
  WidgetTester tester,
  Key key, {
  PointerDeviceKind kind = PointerDeviceKind.mouse,
  int buttons = kPrimaryButton,
}) async {
  await tester.tap(find.byKey(key), kind: kind, buttons: buttons);
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('a click gives a button the focus and shows it', (tester) async {
    await tester.pumpWidget(
      harness(Row(children: [_button(_first), _button(_second)])),
    );
    await _press(tester, _first);
    expect(_shown(tester, _first), 'on');
    await _press(tester, _second);
    expect(_shown(tester, _first), 'off');
    expect(_shown(tester, _second), 'on');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_shown(tester, _first), 'on');
  });

  testWidgets('the focus comes as the mouse goes down', (tester) async {
    await tester.pumpWidget(harness(_button(_first)));
    final mouse = await tester.startGesture(
      tester.getCenter(find.byKey(_first)),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(_shown(tester, _first), 'on');
    await mouse.up();
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('without it, a click leaves the focus where it is', (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        Row(
          children: [
            _button(_first, focusOnClick: false),
            _button(_second, focusOnClick: false),
          ],
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_shown(tester, _first), 'on');
    await _press(tester, _second);
    expect(_shown(tester, _first), 'off');
    expect(_shown(tester, _second), 'off');
    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(_shown(tester, _first), 'on');
  });

  testWidgets('a finger and the right button change nothing', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      harness(
        RawButton(
          focusOnClick: true,
          focusNode: node,
          onPressed: () {},
          builder: (context, states, _) => _face(_first, states),
        ),
      ),
    );
    await tester.tap(find.byKey(_first));
    await tester.pump(const Duration(milliseconds: 300));
    expect(node.hasFocus, isFalse);
    await _press(tester, _first, buttons: kSecondaryButton);
    expect(node.hasFocus, isFalse);
    node.requestFocus();
    await _press(tester, _first, kind: PointerDeviceKind.touch);
    expect(_shown(tester, _first), 'off');
  });

  testWidgets('a click takes the focus from a text field', (tester) async {
    final words = TextEditingController();
    final node = FocusNode();
    addTearDown(words.dispose);
    addTearDown(node.dispose);
    await tester.pumpWidget(
      harness(
        Column(
          children: [
            plainField(controller: words, focusNode: node),
            _button(_first),
          ],
        ),
      ),
    );
    node.requestFocus();
    await tester.pump();
    await _press(tester, _first);
    expect(node.hasFocus, isFalse);
    expect(_shown(tester, _first), 'on');
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

  testWidgets('a control that takes the focus after a click shows it', (
    tester,
  ) async {
    final next = FocusNode();
    addTearDown(next.dispose);
    await tester.pumpWidget(
      harness(
        Column(
          children: [
            _button(_first, onPressed: next.requestFocus),
            RawButton(
              focusOnClick: true,
              focusNode: next,
              onPressed: () {},
              builder: (context, states, _) => _face(_second, states),
            ),
          ],
        ),
      ),
    );
    await _press(tester, _first);
    expect(_shown(tester, _first), 'off');
    expect(_shown(tester, _second), 'on');
  });

  testWidgets('a click gives a radio button the focus and shows it', (
    tester,
  ) async {
    var chosen = 'Day';
    Widget radio(String value, Key key) => Builder(
      builder: (context) => RawRadioButton<String>(
        value: value,
        groupRegistry: RadioGroup.maybeOf<String>(context),
        focusOnClick: true,
        builder: (context, radio, states) => _face(key, states),
      ),
    );
    await tester.pumpWidget(
      harness(
        StatefulBuilder(
          builder: (context, setState) => RadioGroup<String>(
            groupValue: chosen,
            onChanged: (value) => setState(() => chosen = value!),
            child: RawRadioGroupTraversal<String>(
              child: Row(
                children: [radio('Day', _first), radio('Week', _second)],
              ),
            ),
          ),
        ),
      ),
    );
    await _press(tester, _second);
    expect(chosen, 'Week');
    expect(_shown(tester, _second), 'on');
    await _press(tester, _first, kind: PointerDeviceKind.touch);
    expect(chosen, 'Day');
    expect(_shown(tester, _first), 'off');
  });
}
