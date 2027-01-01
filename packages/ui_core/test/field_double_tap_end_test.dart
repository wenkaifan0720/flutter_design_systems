import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// A double tap in a field, in the room past its last letter: an iPhone and an iPad (iOS 27.2) select the last word and show the menu.
void main() {
  late TextEditingController words;
  setUp(() => words = TextEditingController());
  tearDown(() => words.dispose());

  // Taps twice [past] letters past the start, and gives what is selected.
  Future<String> twice(
    WidgetTester t,
    String text, {
    required double past,
    int lines = 1,
    int line = 0,
    bool hidden = false,
    TextDirection way = TextDirection.ltr,
  }) async {
    words.text = text;
    await t.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        builder: (_, _) => Overlay.wrap(
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 700,
              child: RawTextField(
                controller: words,
                maxLines: lines,
                textDirection: way,
                obscureText: hidden,
              ),
            ),
          ),
        ),
      ),
    );
    final field = find.byType(EditableText),
            // The test font's letters are all as wide as high.
            letter =
            t.widget<EditableText>(field).style.fontSize ?? 14,
        at = t.getTopLeft(field) + Offset(letter * past, letter * (line + .5));
    await t.tapAt(at);
    await t.pump(const Duration(milliseconds: 50));
    await t.tapAt(at);
    await t.pumpAndSettle();
    expect(words.text, text);
    return words.selection.textInside(text);
  }

  const text = 'The quick brown fox';
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

  testWidgets('selects the last word', (t) async {
    expect(await twice(t, text, past: 30), 'fox');
    expect(
      t
          .state<EditableTextState>(find.byType(EditableText))
          .selectionOverlay
          ?.toolbarIsVisible,
      isTrue,
    );
    await t.pumpWidget(const SizedBox());
    expect(await twice(t, 'One', past: 30), 'One');
  }, variant: ios);

  testWidgets('in several lines too, and where letters run to the left', (
    t,
  ) async {
    expect(
      await twice(t, 'One\nTwo three', past: 30, lines: 3, line: 1),
      'three',
    );
    await t.pumpWidget(const SizedBox());
    expect(
      await twice(t, 'שלום עולם', past: 1, way: TextDirection.rtl),
      'עולם',
    );
  }, variant: ios);

  testWidgets('leaves out what comes after the last word', (t) async {
    for (final after in ['.', ' ', '?! ']) {
      expect(await twice(t, 'The quick fox$after', past: 30), 'fox');
      await t.pumpWidget(const SizedBox());
    }
    expect(await twice(t, '...', past: 30), '');
  }, variant: ios);

  testWidgets('on a word it selects that one', (t) async {
    expect(await twice(t, text, past: 6), 'quick');
  }, variant: ios);

  testWidgets('selects all that is hidden', (t) async {
    expect(await twice(t, text, past: 30, hidden: true), text);
  }, variant: ios);

  testWidgets('selects nothing in an empty field, or on an empty last line', (
    t,
  ) async {
    expect(await twice(t, '', past: 10), '');
    await t.pumpWidget(const SizedBox());
    expect(await twice(t, '\n', past: 10, lines: 3, line: 1), '');
  }, variant: ios);

  testWidgets('puts the caret there elsewhere', (t) async {
    expect(await twice(t, text, past: 30), '');
    expect(words.selection.isCollapsed, isTrue);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
