import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// What a field asks of an on-screen keyboard, where the app says nothing: a capital to begin a sentence with where plain words are typed, and
// on an iPhone and an iPad the grey Return.
void main() {
  Future<Map<String, dynamic>> asked(WidgetTester t, Widget field) async {
    await t.pumpWidget(
      GlassApp(
        home: Center(child: SizedBox(width: 300, child: field)),
      ),
    );
    await t.tap(find.byType(EditableText));
    await t.pump();
    final args = t.testTextInput.setClientArgs!;
    await t.pumpWidget(const SizedBox());
    await t.pumpAndSettle();
    return args;
  }

  Future<String> capitals(WidgetTester t, Widget field) async =>
      (await asked(t, field))['textCapitalization'] as String;
  Future<String> key(WidgetTester t, Widget field) async =>
      (await asked(t, field))['inputAction'] as String;

  testWidgets('plain words begin with a capital', (t) async {
    for (final field in const [
      GlassTextField(),
      GlassTextField(keyboardType: TextInputType.text),
      GlassTextField(maxLines: 4),
      GlassTextField(autofillHints: [AutofillHints.givenName]),
      GlassTextField(autofillHints: [AutofillHints.addressCity]),
      // As the searches of Apple's apps.
      GlassSearchField(),
      GlassCommandPalette(commands: []),
    ]) {
      expect(await capitals(t, field), 'TextCapitalization.sentences');
    }
  });

  testWidgets('addresses, numbers, passwords and names of accounts do not', (
    t,
  ) async {
    for (final field in const [
      GlassTextField(keyboardType: TextInputType.emailAddress),
      GlassTextField(keyboardType: TextInputType.url),
      GlassTextField(keyboardType: TextInputType.number),
      GlassTextField(keyboardType: TextInputType.phone),
      GlassTextField(keyboardType: TextInputType.visiblePassword),
      GlassTextField(obscureText: true),
      GlassPasswordField(),
      GlassTextField(autofillHints: [AutofillHints.email]),
      GlassTextField(autofillHints: [AutofillHints.username]),
      GlassTextField(
        autofillHints: [AutofillHints.name, AutofillHints.newUsername],
      ),
      GlassTextField(autofillHints: [AutofillHints.oneTimeCode]),
    ]) {
      expect(await capitals(t, field), 'TextCapitalization.none');
    }
  });

  testWidgets("the app's own word on capitals goes", (t) async {
    expect(
      await capitals(
        t,
        const GlassTextField(textCapitalization: TextCapitalization.none),
      ),
      'TextCapitalization.none',
    );
    expect(
      await capitals(
        t,
        const GlassTextField(
          keyboardType: TextInputType.name,
          textCapitalization: TextCapitalization.words,
        ),
      ),
      'TextCapitalization.words',
    );
    for (final field in const [
      GlassSearchField(textCapitalization: TextCapitalization.none),
      GlassCommandPalette(
        commands: [],
        textCapitalization: TextCapitalization.none,
      ),
    ]) {
      expect(await capitals(t, field), 'TextCapitalization.none');
    }
  });

  testWidgets('Return is the grey one on an iPhone', (t) async {
    expect(await key(t, const GlassTextField()), 'TextInputAction.newline');
    expect(await key(t, const GlassPasswordField()), 'TextInputAction.newline');
    expect(
      await key(t, const GlassTextField(textInputAction: TextInputAction.done)),
      'TextInputAction.done',
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets("and Android's tick on Android", (t) async {
    expect(await key(t, const GlassTextField()), 'TextInputAction.done');
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('the grey Return ends typing too', (t) async {
    final sent = <String>[];
    await t.pumpWidget(
      GlassApp(
        home: Center(
          child: SizedBox(
            width: 300,
            child: GlassTextField(onSubmitted: sent.add),
          ),
        ),
      ),
    );
    await t.enterText(find.byType(EditableText), 'Milk');
    // An iPhone says that Return was pressed and puts a line's end into the words.
    await t.testTextInput.receiveAction(TextInputAction.newline);
    t.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'Milk\n',
        selection: TextSelection.collapsed(offset: 5),
      ),
    );
    await t.pump();
    final field = t.widget<EditableText>(find.byType(EditableText));
    expect(sent, ['Milk']);
    expect(field.controller.text, 'Milk');
    expect(field.focusNode.hasFocus, isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets(
    "a keyboard's Return in such a field presses the sheet's button",
    (t) async {
      var saved = 0;
      await t.pumpWidget(
        GlassApp(
          home: GlassSheet(
            open: true,
            onOpenChanged: (_) {},
            content: (_) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const GlassTextField(),
                GlassButton(
                  isDefaultAction: true,
                  onPressed: () => saved++,
                  child: const Text('Save'),
                ),
              ],
            ),
            child: const SizedBox.expand(),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.byType(EditableText));
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(saved, 1);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
