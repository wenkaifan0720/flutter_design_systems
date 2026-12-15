import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/src/material/moulding.dart';
import 'package:polariscope_ui/src/material/surface.dart';
import 'package:ui_core/ui_core.dart';

import 'support.dart';

void main() {
  // A moulded surface in a popover is solid: a tap on it, even on a blank
  // stretch, is a tap inside, so a popover that takes two taps (a day, then
  // OK) stays open.
  for (final blank in [false, true]) {
    testWidgets('a tap on a moulded popover stays inside it (blank: $blank)', (
      tester,
    ) async {
      final reasons = <RawOpenChangeReason>[];
      await tester.pumpWidget(
        host(
          RawPopover(
            onOpenChangeRequested: (r) {
              reasons.add(r.reason);
              return true;
            },
            anchorBuilder: (context, anchor) => GestureDetector(
              onTap: anchor.toggle,
              child: const SizedBox(
                width: 100,
                height: 40,
                child: Text('anchor'),
              ),
            ),
            overlayBuilder: (context, info) => Moulding(
              mould: const Mould(
                ground: Color(0xFF222222),
                radius: 12,
                plate: true,
              ),
              child: SizedBox(
                width: 200,
                height: 200,
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: GestureDetector(
                    onTap: () {},
                    child: const Text('inside'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('anchor'));
      await tester.pumpAndSettle();
      final inside = find.text('inside');
      await tester.tapAt(
        blank
            ? tester.getTopLeft(inside) + const Offset(150, 150)
            : tester.getCenter(inside),
      );
      await tester.pumpAndSettle();
      expect(reasons, [RawOpenChangeReason.anchor]);
      expect(inside, findsOneWidget);
    });
  }
}
