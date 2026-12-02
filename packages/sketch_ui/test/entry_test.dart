// What each entry field does: the text area, the search, the password,
// the add-ons, the code, the number, the combobox, the tags and the file
// drop, and the spinner.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_parts.dart' show SketchFieldBox;
import 'package:sketch_ui/sketch_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/host.dart';

void main() {
  testWidgets('a text area grows as its words run on', (tester) async {
    final words = TextEditingController();
    addTearDown(words.dispose);
    await pumpSketch(
      tester,
      SketchTextField(
        labelText: 'Note',
        controller: words,
        minLines: 2,
        maxLines: null,
      ),
    );
    final before = tester.getSize(find.byType(SketchTextField)).height;
    await tester.enterText(find.byType(EditableText), 'one\ntwo\nthree\nfour');
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(SketchTextField)).height,
      greaterThan(before),
    );
  });

  testWidgets('a search shows its clear key once it holds words', (
    tester,
  ) async {
    final heard = <String>[];
    await pumpSketch(tester, SketchSearchField(onChanged: heard.add));
    expect(find.byIcon(LucideIcons.x), findsNothing);
    expect(find.bySemanticsLabel('Search'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'Woolf');
    await tester.pumpAndSettle();
    expect(find.byIcon(LucideIcons.x), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.x));
    await tester.pumpAndSettle();
    expect(heard.last, '');
    expect(find.byIcon(LucideIcons.x), findsNothing);
  });

  testWidgets('a password hides until its key shows it', (tester) async {
    await pumpSketch(tester, const SketchPasswordField(labelText: 'Password'));
    EditableText input() =>
        tester.widget<EditableText>(find.byType(EditableText));
    expect(input().obscureText, isTrue);
    expect(find.bySemanticsLabel('Show password'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.eye));
    await tester.pumpAndSettle();
    expect(input().obscureText, isFalse);
    expect(find.bySemanticsLabel('Hide password'), findsOneWidget);
  });

  testWidgets('a field with add-ons shows them and takes words', (
    tester,
  ) async {
    final heard = <String>[];
    await pumpSketch(
      tester,
      SketchInputGroup(
        labelText: 'Goal',
        prefixText: 'about',
        suffixText: 'pages',
        onChanged: heard.add,
      ),
    );
    expect(find.text('about'), findsOneWidget);
    expect(find.text('pages'), findsOneWidget);
    await tester.tap(find.text('pages'));
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
      isTrue,
    );
    await tester.enterText(find.byType(EditableText), '40');
    expect(heard.last, '40');
  });

  testWidgets('a code calls back once every well is filled', (tester) async {
    String? code;
    await pumpSketch(
      tester,
      SketchOtpField(length: 4, onCompleted: (c) => code = c),
    );
    await tester.enterText(find.byType(EditableText), '2718');
    await tester.pumpAndSettle();
    expect(code, '2718');
    expect(find.text('7'), findsOneWidget);
  });

  testWidgets('a wrong code draws every well in the danger ink', (
    tester,
  ) async {
    await pumpSketch(tester, const SketchOtpField(errorText: 'Wrong code'));
    expect(
      find.byWidgetPredicate((w) => w is SketchFieldBox && w.isError),
      findsNWidgets(6),
    );
    // What is wrong stands under the boxes, as under every field.
    expect(find.text('Wrong code'), findsOneWidget);
  });

  testWidgets('a number steps with its keys and stops at its bounds', (
    tester,
  ) async {
    double? value = 9;
    await pumpSketch(
      tester,
      StatefulBuilder(
        builder: (context, set) => SketchNumberField(
          value: value,
          min: 1,
          max: 10,
          semanticLabel: 'Pages',
          onChanged: (v) => set(() => value = v),
        ),
      ),
    );
    await tester.tap(find.byIcon(LucideIcons.plus));
    await tester.pumpAndSettle();
    expect(value, 10);
    await tester.tap(find.byIcon(LucideIcons.plus));
    await tester.pumpAndSettle();
    expect(value, 10);
    await tester.tap(find.byIcon(LucideIcons.minus));
    await tester.pumpAndSettle();
    expect(value, 9);
  });

  testWidgets('a combobox filters its options and takes the one tapped', (
    tester,
  ) async {
    String? chosen;
    await pumpSketch(
      tester,
      SketchCombobox<String>(
        labelText: 'Genre',
        options: const ['Essay', 'Fiction', 'Poetry'],
        onSelected: (g) => chosen = g,
      ),
    );
    await tester.enterText(find.byType(EditableText), 'po');
    await tester.pumpAndSettle();
    expect(find.text('Poetry'), findsOneWidget);
    expect(find.text('Essay'), findsNothing);
    await tester.tap(find.text('Poetry'));
    await tester.pumpAndSettle();
    expect(chosen, 'Poetry');
  });

  testWidgets('a combobox says when nothing matches', (tester) async {
    await pumpSketch(
      tester,
      const SketchCombobox<String>(options: ['Essay', 'Fiction']),
    );
    await tester.enterText(find.byType(EditableText), 'zz');
    await tester.pumpAndSettle();
    expect(find.text('No results'), findsOneWidget);
  });

  testWidgets('tags are made with Enter and removed with their key', (
    tester,
  ) async {
    var tags = <String>['Poetry'];
    await pumpSketch(
      tester,
      StatefulBuilder(
        builder: (context, set) => SketchTagInput<String>(
          labelText: 'Shelves',
          values: tags,
          onCreate: (text) => text,
          onChanged: (next) => set(() => tags = next),
        ),
      ),
    );
    await tester.enterText(find.byType(EditableText), 'Essays');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(tags, ['Poetry', 'Essays']);
    await tester.tap(find.bySemanticsLabel(RegExp(r'Poetry$')).last);
    await tester.pumpAndSettle();
    expect(tags, ['Essays']);
  });

  testWidgets('a file drop opens the picker and removes a file', (
    tester,
  ) async {
    var chose = 0;
    int? removed;
    await pumpSketch(
      tester,
      SketchFileUpload(
        labelText: 'Cover',
        message: const Text('A JPEG, up to 5 MB'),
        buttonLabel: const Text('Choose a file'),
        files: const ['cover.jpg'],
        onPressed: () => chose++,
        onRemoved: (i) => removed = i,
      ),
    );
    await tester.tap(find.byType(SketchButton));
    expect(chose, 1);
    await tester.tap(find.byIcon(LucideIcons.x));
    expect(removed, 0);
  });

  testWidgets('a spinner says it is loading, or how far it is', (tester) async {
    await pumpSketch(
      tester,
      const Column(
        children: [
          SketchSpinner(),
          SketchSpinner(value: 0.4, semanticLabel: 'Uploading'),
        ],
      ),
      settle: false,
    );
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Uploading')).value,
      '40%',
    );
  });
}
