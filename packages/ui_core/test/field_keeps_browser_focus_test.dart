// While a screen reader is on, a press beside a field takes the keyboard from the
// browser's own field. The engine gives it back when it hears of the field again.
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/web_semantics.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  tearDown(() => RawWebSemantics.onWeb = false);

  for (final onWeb in [true, false]) {
    testWidgets('after a press beside it the page hears of the field again '
        '(${onWeb ? 'browser' : 'elsewhere'})', (t) async {
      RawWebSemantics.onWeb = onWeb;
      final semantics = t.ensureSemantics();
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(size: Size(800, 600)),
            child: Overlay.wrap(
              child: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: 200,
                  child: RawTextField(
                    focusNode: focus,
                    hintText: 'Name',
                    onTapOutside: (_) {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      String heard() => t
          .getSemantics(find.byType(EditableText))
          .getSemanticsData()
          .increasedValue;
      final first = heard();
      Future<void> press() async {
        final press = await t.startGesture(
          const Offset(600, 400),
          kind: PointerDeviceKind.mouse,
        );
        await t.pump();
        await press.up();
      }

      // Without the focus it has no keyboard to keep.
      await press();
      await t.pump();
      expect(heard(), first);
      focus.requestFocus();
      await t.pump();
      final held = await t.startGesture(
        const Offset(600, 400),
        kind: PointerDeviceKind.mouse,
      );
      // Not before the browser has moved the keyboard.
      await t.pump(const Duration(milliseconds: 1));
      await t.pump(const Duration(milliseconds: 1));
      expect(heard(), onWeb ? isNot(first) : first);
      expect(focus.hasFocus, isTrue);
      await held.up();
      await t.pumpAndSettle(const Duration(milliseconds: 1));
      semantics.dispose();
    });
  }
}
