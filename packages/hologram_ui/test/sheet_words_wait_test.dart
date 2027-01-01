// The words of a sheet in the middle of a wide window come once its panel is there, and go before it, as those of a dialog
// do. They stood above the panel while it grew and shrank.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

void main() {
  for (final (name, width) in [('a window', 1000.0), ('a phone', 400.0)]) {
    testWidgets('on $name', (tester) async {
      tester.view
        ..physicalSize = Size(width, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late BuildContext page;
      await tester.pumpWidget(
        HologramApp(
          home: Builder(
            builder: (context) {
              page = context;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      unawaited(
        showHologramBottomSheet<void>(
          context: page,
          title: const Text('Delivery note'),
          builder: (context) => const Text('Leave it at the side door.'),
        ),
      );
      final shown = find.text('Delivery note').hitTestable();
      final wide = width > 600;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 40));
      expect(find.text('Delivery note'), findsOne);
      if (wide) expect(shown, findsNothing, reason: 'as it opens');
      await tester.pumpAndSettle();
      expect(shown, findsOne);
      Navigator.of(page, rootNavigator: true).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.text('Delivery note'), findsOne);
      if (wide) expect(shown, findsNothing, reason: 'as it closes');
      await tester.pumpAndSettle();
      expect(find.text('Delivery note'), findsNothing);
    });
  }
}
