import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// An iPad's search field in the bar (iPadOS 27.2): 44 high, as the bar's keys, where one at the foot of a screen is 48.
void main() {
  Future<void> pump(WidgetTester t, Widget child) async {
    t.view
      ..physicalSize = const Size(1376, 1032)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(1376, 1032)),
          child: GlassScope(child: child),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets(
    'in a bar a search field is as high as its buttons; elsewhere 48',
    (t) async {
      await pump(
        t,
        Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: GlassNavigationBar(
                title: const Text('Tasks'),
                trailing: [
                  GlassButtonGroup(
                    items: [
                      GlassBarItem(
                        icon: const SizedBox.square(dimension: 24),
                        semanticLabel: 'New',
                        onPressed: () {},
                      ),
                    ],
                  ),
                  const SizedBox(width: 240, child: GlassSearchField()),
                ],
              ),
            ),
          ],
        ),
      );
      final field = t.getRect(find.byType(GlassSearchField)),
          key = t.getRect(find.byType(GlassButtonGroup));
      expect(field.height, 44);
      expect(field.top, key.top);
      await pump(
        t,
        const Align(
          alignment: Alignment.bottomCenter,
          child: GlassSearchField(),
        ),
      );
      expect(t.getSize(find.byType(GlassSearchField)).height, 48);
    },
  );
}
