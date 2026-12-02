// sketch_ui 2.0 takes content as widgets, as Flutter's own parts do: a Text
// slot keeps Sketch's treatment (its face, its ink, its seed, its name to a
// screen reader), any other widget is laid out as given, and an Icon in an
// icon slot is redrawn in pencil. Fields take a hint widget beside hintText;
// select items, combobox and tag-input options and table cells take widgets
// in place of their words, which still sort, narrow and name.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'support/host.dart';

typedef _Book = ({String title, int pages});

TextStyle _style(WidgetTester tester, String words) =>
    tester.renderObject<RenderParagraph>(find.text(words)).text.style!;

void main() {
  testWidgets('a hint widget given as Text is drawn as hintText is', (
    tester,
  ) async {
    await pumpSketch(
      tester,
      const SketchTextField(labelText: 'Title', hintText: 'A book title'),
    );
    final at = tester.getTopLeft(find.text('A book title'));
    final ink = _style(tester, 'A book title').color;
    await pumpSketch(
      tester,
      const SketchTextField(labelText: 'Title', hint: Text('A book title')),
    );
    expect(tester.getTopLeft(find.text('A book title')), at);
    expect(_style(tester, 'A book title').color, ink);
  });

  testWidgets('a picker shows its hint widget until a value is chosen', (
    tester,
  ) async {
    await pumpSketch(
      tester,
      SketchSelect<String>(
        labelText: 'Shelf',
        hint: const Row(
          children: [SketchIcon(SketchIcons.bookOpen), Text('Pick a shelf')],
        ),
        items: const [SketchSelectItem(value: 'home', label: 'Home')],
        value: null,
        onChanged: (_) {},
      ),
    );
    expect(find.text('Pick a shelf'), findsOneWidget);
    expect(find.byType(SketchIcon), findsWidgets);
  });

  testWidgets("a select's open row shows its item's child; the label names "
      'it', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSketch(
      tester,
      SketchSelect<String>(
        hintText: 'Shelf',
        items: const [
          SketchSelectItem(
            value: 'home',
            label: 'Home',
            child: Text('Home, by the window'),
          ),
        ],
        value: null,
        onChanged: (_) {},
      ),
    );
    await tester.tap(find.text('Shelf'));
    await tester.pumpAndSettle();
    expect(find.text('Home, by the window'), findsOneWidget);
    expect(find.bySemanticsLabel('Home'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets("a combobox's rows show optionBuilder's widgets; words still "
      'narrow them', (tester) async {
    String? chosen;
    await pumpSketch(
      tester,
      SketchCombobox<String>(
        labelText: 'Genre',
        options: const ['Essay', 'Poetry'],
        optionBuilder: (context, option) => Text('~ $option'),
        onSelected: (g) => chosen = g,
      ),
    );
    await tester.enterText(find.byType(EditableText), 'po');
    await tester.pumpAndSettle();
    expect(find.text('~ Poetry'), findsOneWidget);
    expect(find.text('~ Essay'), findsNothing);
    await tester.tap(find.text('~ Poetry'));
    await tester.pumpAndSettle();
    expect(chosen, 'Poetry');
  });

  testWidgets("a tag input's rows show optionBuilder's widgets", (
    tester,
  ) async {
    await pumpSketch(
      tester,
      SketchTagInput<String>(
        labelText: 'Shelves',
        values: const [],
        options: const ['Essay', 'Poetry'],
        optionBuilder: (context, option) => Text('~ $option'),
        onChanged: (_) {},
      ),
    );
    await tester.enterText(find.byType(EditableText), 'es');
    await tester.pumpAndSettle();
    expect(find.text('~ Essay'), findsOneWidget);
  });

  testWidgets("a table's cells show cellBuilder's widgets in the cell's "
      'place; its headings stay words', (tester) async {
    await pumpSketch(
      tester,
      SketchTable(
        columns: const [
          SketchTableColumn('Book', flex: 2),
          SketchTableColumn('Pages', numeric: true),
        ],
        rows: const [
          ['Orlando', '333'],
        ],
        cellBuilder: (context, row, column) => column == 0
            ? const Text(
                'Orlando',
                style: TextStyle(fontStyle: FontStyle.italic),
              )
            : const Text('333'),
      ),
    );
    expect(find.text('Book'), findsOneWidget);
    expect(_style(tester, 'Orlando').fontStyle, FontStyle.italic);
    expect(
      tester.renderObject<RenderParagraph>(find.text('333')).textAlign,
      TextAlign.end,
    );
  });

  testWidgets("a data table's cells show cellBuilder's widgets", (
    tester,
  ) async {
    final table = SketchTableController<_Book>(
      rows: const [(title: 'Orlando', pages: 329)],
      columns: [
        SketchDataColumn(id: 'title', label: 'Title', sortKey: (b) => b.title),
      ],
    );
    addTearDown(table.dispose);
    await pumpSketch(
      tester,
      SketchDataTable<_Book>(
        controller: table,
        cell: (book, column) => book.title,
        cellBuilder: (context, book, column) =>
            Text('${book.title}, ${book.pages} pages'),
      ),
    );
    expect(find.text('Orlando, 329 pages'), findsOneWidget);
    expect(find.text('Title'), findsOneWidget);
  });

  testWidgets('an Icon in an icon slot is redrawn in pencil', (tester) async {
    await pumpSketch(
      tester,
      SketchChip(
        label: const Text('Unread'),
        icon: const Icon(SketchIcons.bookOpen),
        selected: false,
        onSelected: (_) {},
      ),
    );
    expect(find.byType(SketchIcon), findsOneWidget);
  });

  testWidgets("a Text label names its part; another widget's words are the "
      "app's to give", (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpSketch(
      tester,
      SketchChip(
        label: const Text('Unread'),
        selected: false,
        onSelected: (_) {},
      ),
    );
    expect(find.bySemanticsLabel('Unread'), findsOneWidget);
    await pumpSketch(
      tester,
      SketchChip(
        label: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [SketchIcon(SketchIcons.bookOpen), Text('Unread')],
        ),
        semanticLabel: 'Unread books',
        selected: false,
        onSelected: (_) {},
      ),
    );
    expect(find.bySemanticsLabel('Unread books'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a dialog title may be any widget', (tester) async {
    await pumpSketch(
      tester,
      const SketchDialog(
        title: Row(
          children: [SketchIcon(SketchIcons.bookOpen), Text('Remove?')],
        ),
        content: Text('Its notes go with it.'),
      ),
    );
    expect(find.text('Remove?'), findsOneWidget);
    expect(find.byType(SketchIcon), findsOneWidget);
  });
}
