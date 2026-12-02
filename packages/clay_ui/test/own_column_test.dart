// A page held to a column of its own (`ClayScreen.maxWidth`) holds its
// whole screen to it: the back ball starts where the body starts, the bar's
// last key ends where the body ends, a large title and what stands under
// the bar keep to the body, and the footer, which toasts keep clear of,
// stands on the same column, right to left too. The bar had stood on the
// 1080 page column, so at 1440 its last key stood about 350 px past a 640
// wide body.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

Finder _face(Finder of) =>
    find.descendant(of: of, matching: find.byType(ClaySurface)).first;

const _title = 'Middlemarch, A Study of Provincial Life in Eight Books';
const _under = Key('under');

void main() {
  for (final width in [1000.0, 1440.0]) {
    for (final direction in TextDirection.values) {
      testWidgets('the bar and the footer keep to the reading column at '
          '${width.round()} (${direction.name})', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 900);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, app) => ClayTheme(
              data: ClayThemeData.clay(Brightness.light),
              child: app!,
            ),
            home: Directionality(
              textDirection: direction,
              child: ClayScaffold(
                destinations: const [
                  ClayDestination(
                    icon: Icon(IconData(0xe000)),
                    label: Text('Books'),
                  ),
                  ClayDestination(
                    icon: Icon(IconData(0xe001)),
                    label: Text('Add'),
                  ),
                ],
                onDestinationSelected: (_) {},
                body: ClayScreen(
                  maxWidth: ClayMetrics.readingWidth,
                  topBar: ClayTopBar(
                    title: const Text(_title),
                    large: true,
                    onBack: () {},
                    actions: [
                      ClayIconButton.plain(
                        onPressed: () {},
                        icon: const Icon(IconData(0xe003)),
                        tooltip: 'Delete',
                      ),
                    ],
                    bottom: const SizedBox(key: _under, height: 8),
                  ),
                  body: const ClayGroup(
                    children: [ClayListTile(title: Text('George Eliot'))],
                  ),
                  footer: ClayButton.filled(
                    onPressed: () {},
                    child: const Text('Save'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final body = tester.getRect(_face(find.byType(ClayGroup)));
        final ball = tester.getRect(_face(find.byType(ClayIconButton).first));
        final action = tester.getRect(_face(find.byType(ClayIconButton).last));
        final under = tester.getRect(find.byKey(_under));
        final key = tester.getRect(_face(find.byType(ClayButton)));
        final rtl = direction == TextDirection.rtl;
        double start(Rect r) => rtl ? r.right : r.left;
        double end(Rect r) => rtl ? r.left : r.right;
        expect(body.width, lessThanOrEqualTo(ClayMetrics.readingWidth + 0.5));
        expect(body.width, greaterThan(ClayMetrics.readingWidth - 0.5));
        expect(
          start(ball),
          moreOrLessEquals(start(body), epsilon: 0.5),
          reason: 'the back ball ($ball) is off the body ($body)',
        );
        expect(
          end(action),
          moreOrLessEquals(end(body), epsilon: 0.5),
          reason: "the bar's last key ($action) is off the body ($body)",
        );
        expect(
          [start(under), end(under)],
          [
            moreOrLessEquals(start(body), epsilon: 0.5),
            moreOrLessEquals(end(body), epsilon: 0.5),
          ],
          reason: 'what stands under the bar ($under) is off the body ($body)',
        );
        expect(
          start(key),
          moreOrLessEquals(start(body), epsilon: 0.5),
          reason: 'the footer ($key) is off the body ($body)',
        );
        // Every line of the title, the large one under a desk's width too,
        // within the body's column.
        for (final title in tester.widgetList(find.text(_title))) {
          final r = tester.getRect(find.byWidget(title));
          expect(r.left, greaterThanOrEqualTo(body.left - 0.5));
          expect(r.right, lessThanOrEqualTo(body.right + 0.5));
        }
        // The footer is kept clear of toasts on the same column.
        final kept = tester.getRect(
          find.descendant(
            of: find.byType(ClayScreen),
            matching: find.byWidgetPredicate(
              (w) => w.runtimeType.toString() == 'RawToasterKeepClear',
            ),
          ),
        );
        final margin = (start(key) - (rtl ? kept.right : kept.left)).abs();
        expect(
          kept.width,
          moreOrLessEquals(body.width + 2 * margin, epsilon: 0.5),
          reason: 'the footer is kept clear ($kept) off the body ($body)',
        );
      });
    }
  }

  testWidgets('with no width of its own a page keeps the page column', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, app) =>
            ClayTheme(data: ClayThemeData.clay(Brightness.light), child: app!),
        home: const ClayScreen(
          topBar: ClayTopBar(title: Text('Books')),
          body: ClayGroup(children: [ClayListTile(title: Text('Middlemarch'))]),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getRect(_face(find.byType(ClayGroup))).width,
      moreOrLessEquals(ClayMetrics.pageWidth, epsilon: 0.5),
    );
  });
}
