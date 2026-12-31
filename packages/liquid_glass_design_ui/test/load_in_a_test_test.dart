@Tags(['alone'])
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// An app's own widget test that loads the glass itself. In a program of its own: once it is loaded, there is nothing to wait for.
void main() {
  testWidgets('the body of a widget test can wait for the glass, and has it', (
    t,
  ) async {
    await loadGlass();
    await t.pumpWidget(
      const GlassApp(
        home: Center(child: Glass(child: SizedBox.square(dimension: 80))),
      ),
    );
    expect(find.byType(Glass), findsOneWidget);
    expect(t.takeException(), isNull);
  }, timeout: const Timeout(Duration(seconds: 20)));
}
