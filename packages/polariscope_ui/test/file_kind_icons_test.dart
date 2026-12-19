// A picture and a document each have a glyph of their own, apart from a
// bare file's.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

void main() {
  test('image and document stand apart from file', () {
    expect(PolariscopeIcons.image, isNot(PolariscopeIcons.file));
    expect(PolariscopeIcons.document, isNot(PolariscopeIcons.file));
    expect(PolariscopeIcons.image, isNot(PolariscopeIcons.document));
  });

  testWidgets('both draw', (tester) async {
    await tester.pumpWidget(
      const PolariscopeApp(
        home: Row(
          children: [
            PolariscopeIcon(PolariscopeIcons.image),
            PolariscopeIcon(PolariscopeIcons.document),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(PolariscopeIcon), findsNWidgets(2));
  });
}
