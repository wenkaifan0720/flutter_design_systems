import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_host/ui_core_host.dart';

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
