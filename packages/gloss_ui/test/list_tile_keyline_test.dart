// A row keeps its start keyline at every text size, as a Material ListTile
// does: its leading glyph, its title and its subtitle stand where they stand
// at 100%, left to right and right to left, on a phone and on a desk. When the
// part at its end no longer fits beside the words, it takes a line of its own
// under them at the row's end; it never pushes the words toward the end.
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

const _books = [
  ('Pride and Prejudice', 'Jane Austen', 'Done'),
  ('Middlemarch', 'George Eliot', 'Reading'),
  (
    'The Strange Case of Dr Jekyll and Mr Hyde',
    'Robert Louis Stevenson',
    'To read',
  ),
];
const _titles = [
  'Pride and Prejudice',
  'Middlemarch',
  'The Strange Case of Dr Jekyll and Mr Hyde',
  'Reminders',
];

Widget _app(double scale, TextDirection direction) => MaterialApp(
  builder: (context, app) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)),
    child: GlossHost(
      child: Directionality(textDirection: direction, child: app!),
    ),
  ),
  home: SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: GlossWell(
      children: [
        for (final (title, author, status) in _books)
          GlossListTile(
            leading: Icon(LucideIcons.book, key: ValueKey('glyph $title')),
            title: Text(title),
            subtitle: Text(author),
            trailing: GlossTag(Text(status), key: ValueKey('end $title')),
            onTap: () {},
          ),
        GlossListTile(
          leading: const Icon(
            LucideIcons.bell,
            key: ValueKey('glyph Reminders'),
          ),
          title: const Text('Reminders'),
          trailing: GlossSwitch(
            key: const ValueKey('end Reminders'),
            value: true,
            onChanged: (value) {},
          ),
        ),
      ],
    ),
  ),
);

// Where each part of each row stands, measured from the row's start (its
// left, right to left its right) and, for the end part, from its end.
Map<String, double> _edges(WidgetTester tester, bool rtl) {
  double fromStart(Rect row, Rect r) =>
      rtl ? row.right - r.right : r.left - row.left;
  double fromEnd(Rect row, Rect r) =>
      rtl ? r.left - row.left : row.right - r.right;
  final edges = <String, double>{};
  for (final title in _titles) {
    final row = tester.getRect(
      find.ancestor(of: find.text(title), matching: find.byType(GlossListTile)),
    );
    final glyph = tester.getRect(find.byKey(ValueKey('glyph $title')));
    final words = tester.getRect(find.text(title));
    final end = tester.getRect(find.byKey(ValueKey('end $title')));
    edges['$title: glyph'] = fromStart(row, glyph);
    edges['$title: title'] = fromStart(row, words);
    for (final (author, book) in [for (final b in _books) (b.$2, b.$1)]) {
      if (book == title) {
        edges['$title: subtitle'] = fromStart(
          row,
          tester.getRect(find.text(author)),
        );
      }
    }
    edges['$title: end'] = fromEnd(row, end);
    // The end part never stands over the words.
    for (final r in [glyph, words]) {
      expect(
        end.overlaps(r.deflate(0.5)),
        isFalse,
        reason: '$title: its end part stands clear of its words',
      );
    }
    expect(end.top, greaterThanOrEqualTo(row.top - 0.5), reason: title);
    expect(end.bottom, lessThanOrEqualTo(row.bottom + 0.5), reason: title);
  }
  return edges;
}

void main() {
  setUpAll(glossLoadFonts);

  for (final width in [390.0, 1440.0]) {
    for (final direction in TextDirection.values) {
      final rtl = direction == TextDirection.rtl;
      for (final scale in [1.3, 1.6, 2.0]) {
        testWidgets('a row keeps its start keyline at x$scale as at x1 '
            '(${width.round()} wide, ${direction.name})', (tester) async {
          tester.view.physicalSize = Size(width, 2400);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(_app(1, direction));
          await tester.pumpAndSettle();
          final at1 = _edges(tester, rtl);
          await tester.pumpWidget(_app(scale, direction));
          await tester.pumpAndSettle();
          final at = _edges(tester, rtl);
          for (final MapEntry(:key, :value) in at1.entries) {
            expect(
              at[key],
              moreOrLessEquals(value, epsilon: 0.5),
              reason: '$key at x$scale (x1: $value)',
            );
          }
        });
      }
    }
  }
}
