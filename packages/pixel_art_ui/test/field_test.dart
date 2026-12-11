// A field's frame: its label, help and error, what a screen reader hears,
// and a form's checks.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_parts.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

Widget _host(Widget child) => PixelApp(
  home: Align(
    alignment: Alignment.topCenter,
    child: SizedBox(width: 300, child: child),
  ),
);

void main() {
  testWidgets('the label names the field and the help is its hint', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(const PixelTextField(labelText: 'Title', helperText: 'As printed')),
    );
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('As printed'), findsOneWidget);
    final node = tester.getSemantics(find.byType(EditableText));
    expect(node.label, contains('Title'));
    expect(node.hint, contains('As printed'));
    expect(find.bySemanticsLabel('Title'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('an error replaces the help, under the well and in the hint', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(
        const PixelTextField(
          labelText: 'Title',
          helperText: 'As printed',
          errorText: 'Too long',
        ),
      ),
    );
    expect(find.text('As printed'), findsNothing);
    expect(find.text('Too long'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(EditableText)).hint,
      contains('Too long'),
    );
    semantics.dispose();
  });

  testWidgets('a required field carries a star', (tester) async {
    await tester.pumpWidget(
      _host(const PixelTextField(labelText: 'Title', required: true)),
    );
    expect(find.text('Title'), findsOneWidget);
    expect(find.text(' *'), findsOneWidget);
  });

  testWidgets('a tap on the label focuses the field', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      _host(PixelTextField(labelText: 'Title', focusNode: focus)),
    );
    await tester.tap(find.text('Title'));
    await tester.pump();
    expect(focus.hasFocus, isTrue);
  });

  testWidgets('a form shows what its checks find and focuses the field', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    String? saved;
    late BuildContext inside;
    await tester.pumpWidget(
      _host(
        RawForm(
          child: Builder(
            builder: (context) {
              inside = context;
              return PixelTextField(
                labelText: 'Title',
                focusNode: focus,
                validator: (v) => (v ?? '').isEmpty ? 'Name the book' : null,
                onSaved: (v) => saved = v,
              );
            },
          ),
        ),
      ),
    );
    expect(RawForm.of(inside).submit(), isFalse);
    await tester.pump();
    await tester.pump();
    expect(find.text('Name the book'), findsOneWidget);
    expect(focus.hasFocus, isTrue);
    await tester.enterText(find.byType(EditableText), 'Dune');
    await tester.pump();
    expect(RawForm.of(inside).submit(), isTrue);
    await tester.pump();
    expect(find.text('Name the book'), findsNothing);
    expect(saved, 'Dune');
  });

  testWidgets('a select is named once, by its label', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(
        PixelSelect<int>(
          labelText: 'Shelf',
          items: const [PixelSelectItem(value: 1, label: 'Read')],
          value: 1,
          onChanged: (_) {},
        ),
      ),
    );
    expect(find.bySemanticsLabel(RegExp('Shelf')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('PixelField frames a control of its own', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _host(
        PixelField(
          labelText: 'Volume',
          errorText: 'Too loud',
          child: PixelSlider(value: 0.9, onChanged: (_) {}),
        ),
      ),
    );
    expect(find.text('Volume'), findsOneWidget);
    expect(find.text('Too loud'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Volume')), findsOneWidget);
    semantics.dispose();
  });
}
