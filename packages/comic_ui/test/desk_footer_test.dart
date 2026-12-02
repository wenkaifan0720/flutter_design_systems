// At a desk a page's footer act keeps to the page's column: on a form (maxWidth 640) the Save key ends where the
// page's field ends, in either reading direction, alone or in a row of buttons, in an app shell or on a page of its
// own. It never strays to the window's far corner.
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

void _none() {}

Widget _page(Widget footer) => ComicScaffold(
  maxWidth: 640,
  topBar: const ComicAppBar(title: Text('New book')),
  body: const ComicColumn(children: [ComicTextField(labelText: 'Title')]),
  footer: footer,
);

Future<void> _pump(
  WidgetTester tester,
  Widget footer, {
  required TextDirection direction,
  required bool shell,
}) async {
  tester.view.physicalSize = const Size(1440, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, app) => Directionality(
        textDirection: direction,
        child: ComicHost(brightness: Brightness.light, child: app!),
      ),
      home: shell
          ? ComicAppShell.branches(
              brand: 'Shelf',
              destinations: const [
                ComicNavItem(
                  label: 'Books',
                  short: 'Books',
                  icon: Icon(ComicGlyphs.book),
                ),
                ComicNavItem(
                  label: 'Add',
                  short: 'Add',
                  icon: Icon(ComicGlyphs.add),
                ),
              ],
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              branches: [
                (context) => _page(footer),
                (context) => _page(footer),
              ],
            )
          : _page(footer),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final footers = <String, Widget>{
    'a lone act': const ComicButton.filled(
      onPressed: _none,
      child: Text('Save'),
    ),
    'a row of buttons': const Row(
      mainAxisAlignment: MainAxisAlignment.end,
      spacing: ComicSpace.close,
      children: [
        ComicButton(onPressed: _none, child: Text('Cancel')),
        ComicButton.filled(onPressed: _none, child: Text('Save')),
      ],
    ),
  };
  for (final shell in [false, true]) {
    for (final MapEntry(key: kind, value: footer) in footers.entries) {
      for (final direction in TextDirection.values) {
        testWidgets(
          '${shell ? 'in the app shell' : 'on a page of its own'}, '
          "$kind ends where the page's field ends at 1440 (${direction.name})",
          (tester) async {
            await _pump(tester, footer, direction: direction, shell: shell);
            final field = tester.getRect(find.byType(ComicTextField));
            // Comic letters a button in capitals, as drawn.
            final save = tester.getRect(
              find.widgetWithText(ComicButton, 'SAVE').first,
            );
            final rtl = direction == TextDirection.rtl;
            double end(Rect r) => rtl ? -r.left : r.right;
            expect(
              end(save),
              moreOrLessEquals(end(field), epsilon: 0.5),
              reason: 'Save ($save) is off the field ($field)',
            );
          },
        );
      }
    }
  }
}
