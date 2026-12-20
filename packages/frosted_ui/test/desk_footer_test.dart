// At a desk a page's footer acts keep to the page's column: on a reading page
// (maxWidth 760) the footer's slab of glass ends where the page's fields end
// and the last act stands its inset in from it, in either reading direction,
// alone, wide or in a button row, in an app shell or on a page of its own.
// The acts never stray to the window's far corner, and a wide act keeps a
// control's measure at the footer's end, not its start.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_parts.dart' show FrostedFootSlab;
import 'package:frosted_ui/frosted_ui.dart';

void _none() {}

Widget _page(Widget footer) => FrostedScaffold(
  maxWidth: 760,
  topBar: const FrostedAppBar(title: Text('New book')),
  body: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [FrostedTextFormField(labelText: 'Title')],
  ),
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
    FrostedApp(
      builder: (context, app) => Directionality(
        textDirection: direction,
        child: FrostedHost(brightness: Brightness.light, child: app!),
      ),
      home: shell
          ? FrostedAppShell(
              destinations: const [
                FrostedNavItem(Icon(FrostedGlyphs.house), Text('Books')),
                FrostedNavItem(Icon(FrostedGlyphs.add), Text('Add')),
              ],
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
    'a lone act': const FrostedButton(onPressed: _none, child: Text('Save')),
    'a wide act': const FrostedButton(
      expand: true,
      onPressed: _none,
      child: Text('Save'),
    ),
    'a button row': const FrostedButtonRow(
      children: [
        FrostedButton.glass(onPressed: _none, child: Text('Cancel')),
        FrostedButton(onPressed: _none, child: Text('Save')),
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
            final field = tester.getRect(find.byType(FrostedTextField));
            final slab = tester.getRect(find.byType(FrostedFootSlab));
            // The face (a wide act's own-size box spans the footer).
            final save = tester.getRect(
              find
                  .descendant(
                    of: find.widgetWithText(FrostedButton, 'Save'),
                    matching: find.byWidgetPredicate(
                      (w) => w.runtimeType.toString() == 'FrostedPressable',
                    ),
                  )
                  .first,
            );
            final rtl = direction == TextDirection.rtl;
            double end(Rect r) => rtl ? -r.left : r.right;
            expect(
              end(slab),
              moreOrLessEquals(end(field), epsilon: 0.5),
              reason: 'the slab ($slab) is off the field ($field)',
            );
            expect(
              end(slab) - end(save),
              moreOrLessEquals(
                FrostedChromeMetrics.footSlabInset,
                epsilon: 0.5,
              ),
              reason: 'Save ($save) is off the slab ($slab)',
            );
            if (kind == 'a wide act') {
              expect(save.width, moreOrLessEquals(320, epsilon: 0.5));
            }
          },
        );
      }
    }
  }
}
