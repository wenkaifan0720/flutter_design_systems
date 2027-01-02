/// A test that a page keeps what is in it when its window gets wider or narrower
/// ([testPageKeepsState]).
///
/// ```dart
/// testPageKeepsState(
///   app: (home) => PlannerApp(home: home),
///   pages: {
///     'a page with a top bar': (body) => PlannerPage(
///       topBar: const PlannerTopBar(title: Text('New task')),
///       body: body,
///     ),
///   },
/// );
/// ```
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that a page keeps the state of its body when its window gets wider or
/// narrower, as when a tablet is turned: what somebody typed, and what they
/// opened.
///
/// [app] puts a page in the design system's app. Each of [pages] builds one around
/// the body that it gets, such as a page with a top bar, or the frame of an app
/// whose navigation is a bar on a phone and a sidebar on a computer. A body that
/// is at another place in the tree at another width begins anew there: give it a
/// [GlobalKey], or build the tree the same at all widths.
void testPageKeepsState({
  required Widget Function(Widget home) app,
  required Map<String, Widget Function(Widget body)> pages,
}) {
  for (final MapEntry(key: name, value: page) in pages.entries) {
    testWidgets('$name keeps its state at another width', (tester) async {
      tester.view
        ..physicalSize = const Size(834, 1194)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app(page(const _Body())));
      await tester.pumpAndSettle();
      final state = tester.state(find.byType(_Body));
      // A tablet, a window on a computer, a phone, and back.
      for (final size in const [
        Size(1194, 834),
        Size(1920, 1080),
        Size(700, 900),
        Size(390, 844),
        Size(844, 390),
        Size(834, 1194),
      ]) {
        tester.view.physicalSize = size;
        await tester.pumpAndSettle();
        expect(
          tester.state(find.byType(_Body)),
          same(state),
          reason:
              'At ${size.width} wide the body began anew: what somebody typed '
              'in it is gone.',
        );
      }
    });
  }
}

class _Body extends StatefulWidget {
  const _Body();

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  @override
  Widget build(BuildContext context) => const SizedBox(height: 200);
}
