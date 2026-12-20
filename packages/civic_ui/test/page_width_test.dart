// A service sets the width of the frame its masthead and its pages share:
// both start where it starts and end where it ends.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _service({double? pageWidth}) => CivicApp(
  home: CivicScaffold(
    pageWidth: pageWidth,
    topBar: const CivicTopBar(title: Text('Permits')),
    body: const CivicPageBody(
      title: Text('Your permits'),
      children: [Text('Nothing due')],
    ),
  ),
);

void main() {
  testWidgets("a scaffold's page width is its masthead's and its page's", (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1440, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (frame, start) in [(null, 240.0), (1200.0, 120.0)]) {
      await tester.pumpWidget(_service(pageWidth: frame));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Permits')).dx, start);
      expect(tester.getTopLeft(find.text('Your permits')).dx, start);
    }
  });
}
