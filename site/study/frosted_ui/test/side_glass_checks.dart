import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_frosted/stint_frosted.dart';

import '../../stint_core/test/support/screen.dart';

// The column at the side blurs a photograph, so that its words read. Over the
// look's own light there is nothing to blur, and none is paid for.
void main() {
  for (final (width, column, name) in [
    (1440.0, 256.0, 'list'),
    (834.0, 76.0, 'rail'),
  ]) {
    for (final (behind, blurs) in [
      ('photo', isTrue),
      ('dawn', isFalse),
      ('wash', isFalse),
      ('plain', isFalse),
    ]) {
      testWidgets('the $name over $behind', (tester) async {
        final studio = StudioTester(
          (launch, repository) => LookAdjustments(
            values: {'behind': behind},
            child: StintFrosted(launch: launch, repository: repository),
          ),
          loadFonts: frostedLoadFonts,
        );
        await studio.open(tester, 'page=today', width: width);
        // As high as the window, at its edge.
        final blurred = find.byType(BackdropFilter).evaluate().where((e) {
          final box = tester.getRect(find.byElementPredicate((o) => o == e));
          return box.left == 0 && box.width == column && box.height == 874;
        });
        expect(blurred.isNotEmpty, blurs);
      });
    }
  }
}
