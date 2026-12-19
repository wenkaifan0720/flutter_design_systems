// A file upload with no files keeps its key centred down the well, with no
// empty band under it.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

void main() {
  testWidgets('the key stands in the middle of an empty well', (tester) async {
    await tester.pumpWidget(
      PolariscopeApp(
        home: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: 400,
            child: PolariscopeFileUpload(
              onPressed: () {},
              buttonLabel: 'Add files',
            ),
          ),
        ),
      ),
    );
    final well = tester.getRect(find.byType(PolariscopeFileUpload));
    final key = tester.getRect(find.byType(PolariscopeButton));
    expect(well.height, greaterThan(key.height + 32));
    expect(key.center.dy, closeTo(well.center.dy, 1));
  });
}
