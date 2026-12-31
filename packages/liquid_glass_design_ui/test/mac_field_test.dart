import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// With a Mac's sizes a field keeps the keyboard as AppKit's does: after a click beside it, and after Return, which chooses all its words.
// Measured on macOS 27.3. A phone's and an iPad's give it up, as Flutter's fields do in a browser and in a Mac's app.
void main() {
  SceneBinding.instance;
  const beside = Offset(500, 560);
  final words = find.byType(EditableText);
  EditableTextState editing(WidgetTester t) => t.state(words.first);
  bool typing(WidgetTester t) => editing(t).widget.focusNode.hasFocus;
  String chosen(WidgetTester t) {
    final now = editing(t).textEditingValue;
    return now.selection.isValid ? now.selection.textInside(now.text) : '';
  }

  Future<void> show(WidgetTester t, Widget child, {bool desk = true}) async {
    await ready(t, size: const Size(800, 600));
    await t.pumpWidget(
      stage(
        // As an app has them: the surface, and a page that takes the click.
        TapRegionSurface(
          child: Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: (desk ? GlassSizes.desktop : GlassSizes.touch)(
              child: Overlay.wrap(
                child: ColoredBox(
                  color: const Color(0xFFFFFFFF),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: SizedBox(width: 300, child: child),
                  ),
                ),
              ),
            ),
          ),
        ),
        size: const Size(800, 600),
      ),
    );
  }

  Future<void> click(WidgetTester t, Offset at) async {
    await t.tapAt(at, kind: PointerDeviceKind.mouse);
    await t.pumpAndSettle();
  }

  Future<void> enter(
    WidgetTester t, [
    TextInputAction action = TextInputAction.done,
  ]) async {
    await t.testTextInput.receiveAction(action);
    await t.pumpAndSettle();
  }

  final fields = <String, Widget Function(ValueChanged<String> submitted)>{
    'a field': (submitted) => GlassTextField(onSubmitted: submitted),
    'a search': (submitted) => GlassSearchField(onSubmitted: submitted),
    'a password': (submitted) => GlassPasswordField(onSubmitted: submitted),
    'a search in a bar': (submitted) => GlassNavigationBar(
      title: const Text('Trees'),
      trailing: [GlassToolbarSearch(onSubmitted: submitted)],
    ),
  };
  testWidgets(
    'a search is as high with words as without; Escape clears them and a second one leaves the field',
    (t) async {
      final told = <String>[];
      await show(t, GlassSearchField(onChanged: told.add));
      final field = find.byType(GlassSearchField);
      final empty = t.getSize(field);
      await click(t, t.getCenter(words));
      expect(t.getSize(field), empty, reason: 'with the keyboard');
      await t.enterText(words, 'Lisbon');
      await t.pumpAndSettle();
      expect(t.getSize(field), empty, reason: 'with words');
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(told, ['Lisbon', '']);
      expect(typing(t), true, reason: 'the first Escape clears it');
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      await t.pumpAndSettle();
      expect(typing(t), false, reason: 'the second one leaves it');
    },
  );

  for (final MapEntry(key: name, value: field) in fields.entries) {
    testWidgets('$name keeps the keyboard after a click beside it', (t) async {
      await show(t, field((_) {}));
      await click(t, t.getCenter(words));
      expect(typing(t), true);
      await t.enterText(words, 'Lisbon');
      await click(t, beside);
      expect(typing(t), true);
      expect(editing(t).textEditingValue.text, 'Lisbon');
    });

    testWidgets('$name keeps it after Return, all words chosen', (t) async {
      final said = <String>[];
      await show(t, field(said.add));
      await click(t, t.getCenter(words));
      await t.enterText(words, 'Lisbon');
      final before = t.testTextInput.log.length;
      await enter(t);
      expect(said, ['Lisbon']);
      expect(typing(t), true);
      expect(chosen(t), 'Lisbon');
      // The connection isn't opened anew: a browser takes the keyboard from the field then.
      expect(
        t.testTextInput.log.skip(before).map((call) => call.method),
        isNot(contains('TextInput.clearClient')),
      );
    });

    // A bar's search is of its own there: a touch on the page leaves it the keyboard.
    if (name == 'a search in a bar') continue;
    testWidgets('$name gives it up with a finger\'s sizes', (t) async {
      final said = <String>[];
      await show(t, field(said.add), desk: false);
      await click(t, t.getCenter(words));
      await t.enterText(words, 'Lisbon');
      await click(t, beside);
      expect(typing(t), false);
      await click(t, t.getCenter(words));
      await enter(t);
      expect((said.single, typing(t)), ('Lisbon', false));
    });
  }

  testWidgets('what the app does with Return goes first', (t) async {
    final other = FocusNode(), name = TextEditingController();
    addTearDown(other.dispose);
    addTearDown(name.dispose);
    await show(
      t,
      Column(
        children: [
          GlassTextField(
            controller: name,
            onSubmitted: (_) => other.requestFocus(),
          ),
          GlassTextField(focusNode: other),
        ],
      ),
    );
    await click(t, t.getCenter(words.first));
    await t.enterText(words.first, 'Ada');
    await enter(t);
    expect((typing(t), other.hasFocus), (false, true));

    // Words it changes are chosen as they are then.
    await show(
      t,
      GlassTextField(controller: name, onSubmitted: (_) => name.text = 'Eve'),
    );
    await click(t, t.getCenter(words));
    await enter(t);
    expect((typing(t), chosen(t)), (true, 'Eve'));

    // One that is asked to go on to the next still does.
    await show(
      t,
      Column(
        children: [
          const GlassTextField(textInputAction: TextInputAction.next),
          GlassTextField(focusNode: other),
        ],
      ),
    );
    await click(t, t.getCenter(words.first));
    await enter(t, TextInputAction.next);
    expect((typing(t), other.hasFocus), (false, true));
  });

  testWidgets('an app can still have a click beside it end it', (t) async {
    await show(
      t,
      Actions(
        actions: {
          EditableTextTapOutsideIntent:
              CallbackAction<EditableTextTapOutsideIntent>(
                onInvoke: (intent) => intent.focusNode.unfocus(),
              ),
        },
        child: const GlassTextField(),
      ),
    );
    await click(t, t.getCenter(words));
    expect(typing(t), true);
    await click(t, beside);
    expect(typing(t), false);
  });

  testWidgets('a message keeps it after a click beside it', (t) async {
    for (final desk in [true, false]) {
      await show(t, GlassComposer(onSend: (_) {}), desk: desk);
      await click(t, t.getCenter(words));
      await t.enterText(words, 'On my way');
      await click(t, beside);
      expect(typing(t), desk);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a click beside an open list closes it alone', (t) async {
    String? city = 'Lisbon';
    await show(
      t,
      StatefulBuilder(
        builder: (context, set) => GlassComboBox<String>(
          options: const ['Lisbon', 'Lagos', 'Porto'],
          value: city,
          onSelected: (next) => set(() => city = next),
        ),
      ),
    );
    await click(t, t.getCenter(words));
    expect(find.text('Porto'), findsOneWidget);
    await click(t, beside);
    expect(find.text('Porto'), findsNothing);
    expect(typing(t), true);
    // Another click beside it does nothing, and typing opens it again.
    await click(t, beside);
    expect(typing(t), true);
    await t.enterText(words, 'Po');
    await t.pumpAndSettle();
    await click(t, t.getCenter(find.text('Porto')));
    expect((city, typing(t)), ('Porto', true));
  });

  testWidgets('a number typed is told at a click beside it', (t) async {
    double? value = 2;
    final told = <double?>[];
    await show(
      t,
      StatefulBuilder(
        builder: (context, set) => GlassNumberField(
          value: value,
          max: 50,
          onChanged: (next) {
            told.add(next);
            set(() => value = next);
          },
        ),
      ),
    );
    await click(t, t.getCenter(words));
    await t.enterText(words, '12');
    expect(told, isEmpty);
    await click(t, beside);
    expect((told.single, typing(t)), (12.0, true));
    await t.enterText(words, '99');
    await enter(t);
    expect((told.last, typing(t), chosen(t)), (50.0, true, '50'));
  });

  testWidgets('a wrong password leaves it the keyboard', (t) async {
    var wrong = false;
    await show(
      t,
      StatefulBuilder(
        builder: (context, set) => GlassPasswordField(
          errorText: wrong ? 'Wrong password' : null,
          onChanged: (_) => set(() => wrong = false),
          onSubmitted: (_) => set(() => wrong = true),
        ),
      ),
    );
    await click(t, t.getCenter(words));
    for (var i = 0; i < 2; i++) {
      await t.enterText(words, 'secret');
      await t.pump();
      await enter(t);
      expect(find.text('Wrong password'), findsOneWidget, reason: '$i');
      expect((editing(t).textEditingValue.text, typing(t)), ('', true));
    }
  });
}
