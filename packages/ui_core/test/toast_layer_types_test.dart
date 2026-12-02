// The toaster's own layer adds no widget of a public layout type: under a
// toaster, a page's own CustomSingleChildLayout (a select's list, a popover)
// stays the only one, and so the last one, with no toast, with toasts shown
// and with a part kept clear floating where they would cover it, as on 2.0.0.
// A look's tests read a select's list as the last CustomSingleChildLayout
// (minimal_ui's control_layout_test); 2.0.1's first cut placed the toasts with
// one of its own, which those reads found instead.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

final _toaster = GlobalKey<RawToasterState>();

// A list 240 by 120 at (18, 179), as a select places its list under its field.
class _UnderField extends SingleChildLayoutDelegate {
  const _UnderField();

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tight(const Size(240, 120));

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      const Offset(18, 179);

  @override
  bool shouldRelayout(_UnderField oldDelegate) => false;
}

void main() {
  for (final (name, shown, floating) in const [
    ('no toast', false, false),
    ('a toast shown', true, false),
    ('a toast over a part kept clear that floats', true, true),
  ]) {
    testWidgets("a page's own CustomSingleChildLayout stays the last one "
        'under a toaster ($name)', (tester) async {
      tester.view
        ..physicalSize = const Size(600, 1000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        harness(
          Stack(
            children: [
              if (floating)
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 1,
                  child: RawToasterKeepClear(
                    key: ValueKey('foot'),
                    child: SizedBox(height: 65),
                  ),
                ),
              const CustomSingleChildLayout(
                delegate: _UnderField(),
                child: SizedBox.expand(),
              ),
            ],
          ),
          wrap: (context, navigator) => RawToaster(
            key: _toaster,
            toastBuilder: (context, details) => SizedBox(
              key: const ValueKey('toast'),
              height: 40,
              child: Text(details.toast.message),
            ),
            child: navigator!,
          ),
        ),
      );
      if (shown) {
        _toaster.currentState!.show(
          const RawToast(message: 'Saved', duration: null),
        );
      }
      await tester.pumpAndSettle();
      expect(find.byType(CustomSingleChildLayout), findsOneWidget);
      final list = tester
          .renderObject<RenderCustomSingleChildLayoutBox>(
            find.byType(CustomSingleChildLayout).last,
          )
          .child!;
      expect(
        list.localToGlobal(Offset.zero) & list.size,
        const Rect.fromLTWH(18, 179, 240, 120),
      );
      if (floating) {
        // The toast still stands over the part it would cover.
        final foot = tester.getRect(find.byKey(const ValueKey('foot')));
        expect(
          tester.getRect(find.byKey(const ValueKey('toast'))).bottom,
          foot.top - 16,
        );
      }
    });
  }
}
