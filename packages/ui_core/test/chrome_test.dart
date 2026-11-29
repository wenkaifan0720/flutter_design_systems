import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/host.dart';

Widget _app(Widget home) => MaterialApp(home: home);

int _groundReads = 0;

class _GroundReader extends StatelessWidget {
  const _GroundReader();

  @override
  Widget build(BuildContext context) {
    _groundReads++;
    return Text(
      ChromeGround.of(context).name,
      textDirection: TextDirection.ltr,
    );
  }
}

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

  testWidgets('a page reads the nearest ChromeGroundScope, the surface '
      'without one, and hears a change of ground', (tester) async {
    _groundReads = 0;
    await tester.pumpWidget(const _GroundReader());
    expect(find.text('surface'), findsOneWidget);
    expect(
      ChromeGroundScope.maybeOf(tester.element(find.byType(_GroundReader))),
      isNull,
    );
    var ground = ChromeGround.media;
    late StateSetter setGround;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          setGround = setState;
          return ChromeGroundScope(
            ground: ground,
            child: const _GroundReader(),
          );
        },
      ),
    );
    expect(find.text('media'), findsOneWidget);
    final reads = _groundReads;
    setGround(() {}); // a new scope on the same ground
    await tester.pump();
    expect(_groundReads, reads, reason: 'the same ground is no change');
    setGround(() => ground = ChromeGround.surface);
    await tester.pump();
    expect(find.text('surface'), findsOneWidget);
    expect(_groundReads, reads + 1);
  });

  test('each preview presentation names its platform', () {
    expect(PreviewPlatform.values, <PreviewPlatform>[
      PreviewPlatform.android,
      PreviewPlatform.ios,
    ]);
    expect(PreviewPlatform.android.targetPlatform, TargetPlatform.android);
    expect(PreviewPlatform.ios.targetPlatform, TargetPlatform.iOS);
  });

  test('the shell\'s data defaults', () {
    const tab = NavTab(icon: Icons.home, label: 'Home', location: '/home');
    expect(tab.selectedIcon, isNull);
    expect(tab.key, isNull);
    final action = ShellAction(icon: Icons.add, onPressed: (_) {});
    expect(action.accent, isFalse);
    expect(action.label, isNull);
    expect(action.key, isNull);
  });
}
