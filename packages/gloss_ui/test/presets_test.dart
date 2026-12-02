// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

import '../example/lib/presets/porcelain.dart';

void main() {
  for (final edition in PorcelainEdition.values) {
    for (final mode in Brightness.values) {
      testWidgets('${edition.name} paints by ${mode.name}', (tester) async {
        final theme = porcelainEdition(edition, mode);
        await tester.pumpWidget(
          GlossApp(
            theme: theme,
            darkTheme: theme,
            home: Center(
              child: GlossButton.filled(
                child: const Text('Save'),
                onPressed: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Save'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
