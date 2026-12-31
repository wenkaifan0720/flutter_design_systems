import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// Where a hold puts the caret in a field that hadn't the focus. On iOS 27.2 it stands where the finger is, inside the word, and the next letter
// goes in there; on a Mac the word is selected.
void main() {
  late FocusNode focus;
  late TextEditingController words;
  setUp(() {
    focus = FocusNode();
    words = TextEditingController(text: 'A straightforwardly told tale');
  });
  tearDown(() {
    focus.dispose();
    words.dispose();
  });

  Future<Offset> pump(WidgetTester t, {bool readOnly = false}) async {
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        builder: (_, _) => Overlay.wrap(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 700,
              height: 60,
              child: RawTextField(
                controller: words,
                focusNode: focus,
                readOnly: readOnly,
              ),
            ),
          ),
        ),
      ),
    );
    return t.getTopLeft(find.byType(EditableText)) + const Offset(0, 8);
  }

  // The test font's letters are all as wide as high.
  double letter(WidgetTester t) =>
      t.widget<EditableText>(find.byType(EditableText)).style.fontSize ?? 14;

  testWidgets('puts the caret at the finger, and takes it along', (t) async {
    final start = await pump(t), wide = letter(t);
    final finger = await t.startGesture(start + Offset(wide * 8, 0));
    await t.pump(const Duration(milliseconds: 600));
    expect(words.selection, const TextSelection.collapsed(offset: 8));
    expect(focus.hasFocus, isTrue);
    await finger.moveBy(Offset(wide * 4, 0));
    await t.pump();
    expect(words.selection, const TextSelection.collapsed(offset: 12));
    await finger.up();
    await t.pumpAndSettle();
    expect(words.selection, const TextSelection.collapsed(offset: 12));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('selects a word that can only be read', (t) async {
    final start = await pump(t, readOnly: true);
    await t.longPressAt(start + Offset(letter(t) * 8, 0));
    await t.pumpAndSettle();
    expect(words.selection.textInside(words.text), 'straightforwardly');
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('selects the word on a Mac', (t) async {
    final start = await pump(t);
    await t.longPressAt(start + Offset(letter(t) * 8, 0));
    await t.pumpAndSettle();
    expect(words.selection.textInside(words.text), 'straightforwardly');
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
