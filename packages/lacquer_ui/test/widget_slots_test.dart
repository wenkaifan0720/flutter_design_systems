// Content as widgets (2.0): a part's words take any widget. A Text keeps
// what it did in 0.3 (tracked capitals, measuring, a screen reader's
// words); any other widget is laid out as given.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/host.dart';

typedef _Book = ({String title, int pages});

TextAlign _alignOf(WidgetTester tester, String words) => tester
    .widget<RichText>(
      find.descendant(of: find.text(words), matching: find.byType(RichText)),
    )
    .textAlign;

void main() {
  testWidgets('a list tile shows any widget as its title', (tester) async {
    const star = Key('star');
    await pumpLacquer(
      tester,
      const LacquerListTile(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.star, key: star),
            Text('Orlando'),
          ],
        ),
      ),
    );
    expect(find.byKey(star), findsOneWidget);
    expect(find.text('Orlando'), findsOneWidget);
  });

  testWidgets('a Text title is what a screen reader says for a list tile', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpLacquer(
      tester,
      LacquerListTile(title: const Text('Orlando'), onTap: () {}),
    );
    expect(find.bySemanticsLabel('Orlando'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a dialog stands its words where its alignment says', (
    tester,
  ) async {
    Widget dialog(AlignmentGeometry alignment) => LacquerDialog(
      alignment: alignment,
      title: const Text('Move the book?'),
      content: const Text('It moves to Finished.'),
    );
    await pumpLacquer(tester, dialog(Alignment.center), width: 1024);
    expect(_alignOf(tester, 'Move the book?'), TextAlign.center);
    expect(_alignOf(tester, 'It moves to Finished.'), TextAlign.center);
    await pumpLacquer(
      tester,
      dialog(AlignmentDirectional.centerStart),
      width: 1024,
    );
    expect(_alignOf(tester, 'Move the book?'), TextAlign.start);
    expect(_alignOf(tester, 'It moves to Finished.'), TextAlign.start);
    await pumpLacquer(
      tester,
      dialog(AlignmentDirectional.centerEnd),
      width: 1024,
    );
    expect(_alignOf(tester, 'Move the book?'), TextAlign.end);
  });

  testWidgets("a data table's cell is any widget", (tester) async {
    final table = LacquerTableController<_Book>(
      rows: const [(title: 'Orlando', pages: 329)],
      columns: const [
        LacquerDataColumn(id: 'title', label: 'Title'),
        LacquerDataColumn(id: 'pages', label: 'Pages', numeric: true),
      ],
    );
    addTearDown(table.dispose);
    await pumpLacquer(
      tester,
      LacquerDataTable<_Book>(
        controller: table,
        cellBuilder: (context, b, column) => column == 'title'
            ? Text(b.title)
            : Icon(LucideIcons.bookOpen, key: ValueKey(b.pages)),
      ),
    );
    expect(find.text('Orlando'), findsOneWidget);
    expect(find.byKey(const ValueKey(329)), findsOneWidget);
  });

  testWidgets('a text field takes widgets for its label, hint and help', (
    tester,
  ) async {
    const label = Key('label');
    const hint = Key('hint');
    const help = Key('help');
    await pumpLacquer(
      tester,
      const LacquerTextField(
        label: Icon(LucideIcons.user, key: label),
        hint: Icon(LucideIcons.pen, key: hint),
        helper: Icon(LucideIcons.info, key: help),
      ),
    );
    expect(find.byKey(label), findsOneWidget);
    expect(find.byKey(hint), findsOneWidget);
    expect(find.byKey(help), findsOneWidget);
  });

  testWidgets('an error widget takes the help line and marks the field', (
    tester,
  ) async {
    const wrong = Key('wrong');
    await pumpLacquer(
      tester,
      const LacquerTextField(
        labelText: 'Author',
        helperText: 'As on the spine',
        error: Icon(LucideIcons.x, key: wrong),
      ),
    );
    expect(find.byKey(wrong), findsOneWidget);
    expect(find.text('As on the spine'), findsNothing);
  });

  testWidgets("a Text label names the field to a screen reader", (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpLacquer(tester, const LacquerTextField(label: Text('Author')));
    expect(find.bySemanticsLabel(RegExp('Author')), findsWidgets);
    semantics.dispose();
  });

  testWidgets('a select shows its hint widget while nothing is chosen', (
    tester,
  ) async {
    const hint = Key('hint');
    await pumpLacquer(
      tester,
      LacquerSelect<String>(
        items: const [LacquerSelectItem(value: 'a', label: Text('Fiction'))],
        value: null,
        onChanged: (_) {},
        hint: const Icon(LucideIcons.library, key: hint),
      ),
    );
    expect(find.byKey(hint), findsOneWidget);
  });

  testWidgets('a tooltip says its rich message in plain words', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpLacquer(
      tester,
      const LacquerTooltip(
        richMessage: TextSpan(
          text: 'Pages ',
          children: [
            TextSpan(
              text: 'read',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        child: Text('42'),
      ),
    );
    expect(tester.getSemantics(find.text('42')).tooltip, 'Pages read');
    semantics.dispose();
  });

  testWidgets('a tree row shows its own widget', (tester) async {
    final controller = LacquerTreeController<String>(
      roots: const ['src'],
      childrenOf: (x) => const [],
    );
    addTearDown(controller.dispose);
    await pumpLacquer(
      tester,
      SizedBox(
        height: 200,
        child: LacquerTree<String>(
          controller: controller,
          labelOf: (node) => node,
          labelBuilder: (context, node) =>
              Icon(LucideIcons.folder, key: ValueKey(node)),
        ),
      ),
    );
    expect(find.byKey(const ValueKey('src')), findsOneWidget);
  });

  testWidgets("an input group's add-on is any widget", (tester) async {
    const add = Key('add');
    await pumpLacquer(
      tester,
      const LacquerInputGroup(
        prefix: Icon(LucideIcons.link, key: add),
        suffixText: 'min',
      ),
    );
    expect(find.byKey(add), findsOneWidget);
    expect(find.text('min'), findsOneWidget);
  });
}
