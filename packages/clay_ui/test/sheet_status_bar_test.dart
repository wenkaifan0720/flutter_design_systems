// A sheet keeps clear of a phone's status bar over the keyboard, and leaves no more room than that: its slab's foot
// stands a corner's height below the screen's, or below the keyboard's top.
import 'dart:async';

import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final keyboard in [328.0, 440.0]) {
    testWidgets('a long sheet over a keyboard of $keyboard', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(402, 874)
        ..padding = const FakeViewPadding(top: 62)
        ..viewPadding = const FakeViewPadding(top: 62, bottom: 34)
        ..viewInsets = FakeViewPadding(bottom: keyboard);
      addTearDown(tester.view.reset);
      late BuildContext page;
      await tester.pumpWidget(
        ClayApp(
          home: Builder(
            builder: (context) {
              page = context;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      unawaited(
        showClayBottomSheet<void>(
          context: page,
          title: 'New task',
          builder: (_) => const SizedBox(height: 900, child: Text('The form')),
        ),
      );
      await tester.pumpAndSettle();
      // Under everything on it, the slab comes first.
      final slab = tester.getRect(find.byType(ClaySurface).first);
      expect(slab.top, moreOrLessEquals(62));
    });
  }
}
