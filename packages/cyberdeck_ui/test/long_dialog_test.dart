// A dialog or a sheet longer than the window keeps its title and actions in
// view and scrolls its content, by a phone and on a desk.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

final _lines = [for (var i = 0; i < 80; i++) Text('line $i of the log')];

Widget _app(void Function(BuildContext context) open) => CyberdeckApp(
  debugShowCheckedModeBanner: false,
  home: Builder(
    builder: (context) => Center(
      child: CyberdeckButton(
        onPressed: () => open(context),
        child: const Text('open'),
      ),
    ),
  ),
);

double _extent(WidgetTester tester) => tester
    .stateList<ScrollableState>(find.byType(Scrollable))
    .map((s) => s.position.maxScrollExtent)
    .fold(0, (a, b) => a > b ? a : b);

void main() {
  for (final size in const [Size(390, 700), Size(900, 600)]) {
    testWidgets('a long dialog scrolls its content at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          (context) => showCyberdeckDialog<void>(
            context: context,
            builder: (context) => CyberdeckDialog(
              title: const Text('Log'),
              content: SingleChildScrollView(child: Column(children: _lines)),
              actions: [
                CyberdeckButton(
                  key: const Key('close'),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.byType(CyberdeckButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_extent(tester), greaterThan(0));
      final close = tester.getRect(find.byKey(const Key('close')));
      expect(close.bottom, lessThanOrEqualTo(size.height));
    });

    testWidgets('a long sheet scrolls at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          (context) => showCyberdeckBottomSheet<void>(
            context: context,
            title: const Text('Log'),
            builder: (context) =>
                SingleChildScrollView(child: Column(children: _lines)),
          ),
        ),
      );
      await tester.tap(find.byType(CyberdeckButton));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_extent(tester), greaterThan(0));
    });
  }
}
