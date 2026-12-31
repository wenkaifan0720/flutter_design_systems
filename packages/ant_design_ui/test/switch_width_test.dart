// A switch without words is as wide as its track, also where it may be wider.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final size in [AntSize.middle, AntSize.small]) {
    testWidgets('a ${size.name} switch in the middle of a page', (
      tester,
    ) async {
      await tester.pumpWidget(
        AntApp(
          home: Center(
            child: AntSwitch(value: true, size: size, onChanged: (_) {}),
          ),
        ),
      );
      expect(tester.getSize(find.byType(AntSwitch)).width, lessThan(60));
    });
  }
}
