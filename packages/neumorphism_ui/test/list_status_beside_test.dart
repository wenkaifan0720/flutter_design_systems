// A list's statuses stand alike: at a phone's width a status that fits beside the title stays on the title's line, a
// live one with its LED as well as a plain one, so the rows of a list take one shape; at twice the text they all go
// under the words.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart' show loadNeumorphicFonts;
import 'support/plain_page.dart';

const _books = [
  ('Stoner', 'John Williams', 'Reading', true),
  ('Middlemarch', 'George Eliot', 'Done', false),
  ('Piranesi', 'Susanna Clarke', 'To read', false),
  ('A Gentleman in Moscow', 'Amor Towles', 'Reading', true),
];

Future<void> _pump(WidgetTester t, double width, double textScale) async {
  t.view.physicalSize = Size(width, 1200);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: neumorphicPages,
      debugShowCheckedModeBanner: false,
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: NeumorphicHost(child: page!),
      ),
      home: NeumorphicScaffold(
        maxWidth: 760,
        topBar: const NeumorphicAppBar(title: Text('Books')),
        body: NeumorphicListSection(
          children: [
            for (final (title, author, status, live) in _books)
              NeumorphicListTile(
                leading: NeumorphicMonogram(title.substring(0, 2)),
                title: Text(title),
                subtitle: Text(author),
                trailing: NeumorphicStatus(label: Text(status), live: live),
                action: NeumorphicIconButton(
                  const Icon(NeumorphicGlyphs.trash2),
                  semanticLabel: 'Delete $title',
                  onPressed: () {},
                ),
                onPressed: () {},
              ),
          ],
        ),
      ),
    ),
  );
  await t.pumpAndSettle();
  expect(t.takeException(), isNull);
}

void main() {
  setUpAll(loadNeumorphicFonts);

  for (final (width, scale, beside) in [
    (390.0, 1.0, true),
    (1440.0, 1.0, true),
    (390.0, 2.0, false),
  ]) {
    testWidgets(
      'every status stands ${beside ? 'beside' : 'under'} its title at ${width.toInt()}, text x$scale',
      (t) async {
        await _pump(t, width, scale);
        final statuses = find.byType(NeumorphicStatus);
        expect(statuses, findsNWidgets(_books.length));
        final ends = <double>[];
        for (var i = 0; i < _books.length; i++) {
          final status = t.getRect(statuses.at(i));
          final title = t.getRect(find.text(_books[i].$1));
          final reason = '${_books[i].$1}: ${_books[i].$3}';
          if (beside) {
            expect(status.top, lessThan(title.bottom), reason: reason);
            expect(status.left, greaterThan(title.left), reason: reason);
            ends.add(status.right);
          } else {
            expect(
              status.top,
              greaterThanOrEqualTo(title.bottom),
              reason: reason,
            );
            ends.add(status.left);
          }
        }
        // One shape: the statuses end on one line beside the words, or start on one under them.
        expect(ends.reduce(math.max) - ends.reduce(math.min), lessThan(.5));
      },
    );
  }
}
