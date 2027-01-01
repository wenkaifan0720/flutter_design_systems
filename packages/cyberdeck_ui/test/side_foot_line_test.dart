// The line at the foot of the side column stands there alone: what the app puts
// at its foot isn't crossed by it.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  for (final footer in const [null, Text('Maya Reed')]) {
    testWidgets(
      footer == null
          ? 'a side column has a line at its foot'
          : "a side column's footer has no line across it",
      (tester) async {
        tester.view
          ..physicalSize = const Size(1440, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          CyberdeckApp(
            home: CyberdeckScaffold(
              destinations: const [
                CyberdeckDestination(
                  icon: Icon(LucideIcons.house),
                  label: Text('Today'),
                ),
                CyberdeckDestination(
                  icon: Icon(LucideIcons.clock),
                  label: Text('Time'),
                ),
              ],
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              sideFooter: footer,
              body: const SizedBox.expand(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        const line = Rect.fromLTRB(16, 874, 240, 875);
        final drawsLine = paints
          ..something(
            (method, arguments) =>
                method == #drawRect && arguments.first == line,
          );
        expect(
          tester.allRenderObjects.whereType<RenderCustomPaint>().where(
            (paint) => paint.size == const Size(256, 900),
          ),
          contains(footer == null ? drawsLine : isNot(drawsLine)),
        );
      },
    );
  }
}
