import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_parts.dart';

import 'support/directional_page.dart';

void main() {
  for (final axis in Axis.values) {
    testWidgets(
      'a ${axis.name} list fades where it is cut off, and has no layer '
      'of its own where it fits',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        Future<void> show(double length) async {
          await tester.pumpWidget(
            directionalPage(
              Center(
                child: SizedBox.square(
                  dimension: 200,
                  child: MinimalEdgeFade(
                    axis: axis,
                    child: SingleChildScrollView(
                      controller: controller,
                      scrollDirection: axis,
                      child: SizedBox.square(dimension: length),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
        }

        Iterable<ShaderMaskLayer> fades() =>
            tester.layers.whereType<ShaderMaskLayer>();

        await show(200);
        expect(fades(), isEmpty);

        await show(500);
        expect(fades(), hasLength(1));
        controller.jumpTo(120);
        await tester.pump();
        expect(fades(), hasLength(1));

        // The list is the same one after the fade went.
        await show(200);
        await tester.pump();
        expect(fades(), isEmpty);
        await show(500);
        expect(controller.positions, hasLength(1));
        expect(fades(), hasLength(1));
      },
    );
  }
}
