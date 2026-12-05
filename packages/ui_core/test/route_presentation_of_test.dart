// RawRoutePresentation.of on Flutter's own routes: a root, a page pushed over
// it, a sheet on the same navigator, and a published presentation.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

Widget _app(Widget home) => MaterialApp(home: home);

void main() {
  group('RawRoutePresentation.of', () {
    testWidgets('is root outside any route', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Text('Alone'),
        ),
      );
      expect(
        RawRoutePresentation.of(tester.element(find.text('Alone'))),
        RawRoutePresentation.root,
      );
    });

    testWidgets('reads root for a first route and pushed for one pushed '
        'over another', (tester) async {
      await tester.pumpWidget(_app(const Text('Root')));
      final root = tester.element(find.text('Root'));
      expect(RawRoutePresentation.of(root), RawRoutePresentation.root);

      Navigator.of(root)
          .push(MaterialPageRoute<void>(builder: (_) => const Text('Pushed')));
      await tester.pumpAndSettle();
      expect(
        RawRoutePresentation.of(tester.element(find.text('Pushed'))),
        RawRoutePresentation.pushed,
      );
    });

    testWidgets('keeps a root a root under a sheet on the same navigator, '
        'though the navigator can pop', (tester) async {
      await tester.pumpWidget(_app(const Text('Root')));
      final root = tester.element(find.text('Root'));
      Navigator.of(root).push(
        RawDialogRoute<void>(
          pageBuilder: (_, _, _) => const RawRoutePresentationScope(
            presentation: RawRoutePresentation.sheet,
            child: Text('Sheet'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(Navigator.of(root).canPop(), isTrue);
      expect(RawRoutePresentation.of(root), RawRoutePresentation.root);
      expect(
        RawRoutePresentation.of(tester.element(find.text('Sheet'))),
        RawRoutePresentation.sheet,
      );
    });

    testWidgets('a published presentation wins over the route\'s position', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          const RawRoutePresentationScope(
            presentation: RawRoutePresentation.pushed,
            child: Text('Published'),
          ),
        ),
      );
      expect(
        RawRoutePresentation.of(tester.element(find.text('Published'))),
        RawRoutePresentation.pushed,
      );
      expect(
        RawRoutePresentationScope.maybeOf(
          tester.element(find.text('Published')),
        ),
        RawRoutePresentation.pushed,
      );
    });

    testWidgets('a reader rebuilds when the published presentation changes', (
      tester,
    ) async {
      final seen = <RawRoutePresentation>[];
      Widget scoped(RawRoutePresentation presentation) => Directionality(
        textDirection: TextDirection.ltr,
        child: RawRoutePresentationScope(
          presentation: presentation,
          child: Builder(
            builder: (context) {
              seen.add(RawRoutePresentation.of(context));
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpWidget(scoped(RawRoutePresentation.root));
      await tester.pumpWidget(scoped(RawRoutePresentation.sheet));
      expect(seen, <RawRoutePresentation>[
        RawRoutePresentation.root,
        RawRoutePresentation.sheet,
      ]);
    });
  });
}
