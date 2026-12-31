// Tab goes through what scrolls in a dialog and in a sheet before it goes to the button below it.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

void main() {
  late Map<String, FocusNode> nodes;

  setUp(() => nodes = {});
  tearDown(() {
    for (final node in nodes.values) {
      node.dispose();
    }
  });

  Widget stop(String name) => Focus(
    focusNode: nodes[name] ??= FocusNode(debugLabel: name),
    child: SizedBox(height: 40, child: Text(name)),
  );

  // Twelve lines, most of them out of sight, and a button below them.
  Widget long(String name) => Column(
    children: [
      Expanded(
        child: SingleChildScrollView(
          child: Column(
            children: [
              for (var i = 0; i < 12; i++) ...[
                stop('$name$i'),
                SizedBox(height: i == 3 ? 700 : 10),
              ],
            ],
          ),
        ),
      ),
      stop('$name button'),
    ],
  );

  List<String> way(String name) => [
    for (var i = 0; i < 12; i++) '$name$i',
    '$name button',
  ];

  Future<void> expectTab(WidgetTester tester, List<String> way) async {
    nodes[way.first]!.requestFocus();
    await tester.pumpAndSettle();
    final gone = [way.first];
    for (var i = 1; i < way.length; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      gone.add(
        nodes.entries
                .where((entry) => entry.value.hasPrimaryFocus)
                .firstOrNull
                ?.key ??
            'elsewhere',
      );
    }
    expect(gone, way);
  }

  final open = <String, Future<void> Function(BuildContext, Widget)>{
    'a dialog': (context, page) => showRetroDesktopDialog<void>(
      context,
      builder: (context) =>
          Center(child: SizedBox(width: 300, height: 300, child: page)),
    ),
    'a sheet': (context, page) => showRetroDesktopBottomSheet<void>(
      context,
      builder: (context) =>
          RetroDesktopBottomSheet(child: SizedBox(height: 300, child: page)),
    ),
  };
  for (final MapEntry(key: name, value: show) in open.entries) {
    for (final window in [const Size(402, 874), const Size(1280, 800)]) {
      testWidgets('Tab in $name, ${window.width.round()} wide', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = window;
        addTearDown(tester.view.reset);
        late BuildContext page;
        await tester.pumpWidget(
          RetroDesktopApp(
            home: Builder(
              builder: (context) {
                page = context;
                return const SizedBox();
              },
            ),
          ),
        );
        show(page, long('line ')).ignore();
        await tester.pumpAndSettle();
        await expectTab(tester, way('line '));
      });
    }
  }
}
