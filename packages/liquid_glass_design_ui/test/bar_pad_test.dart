import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

void main() {
  SceneBinding.instance;

  // An iPad Pro 11-inch upright, under a status bar of [top] points.
  Widget pad(double top) => MediaQuery(
    data: MediaQueryData(
      size: const Size(834, 1210),
      padding: EdgeInsets.only(top: top, bottom: 20),
    ),
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: GlassScope(
        child: ColoredBox(
          color: const Color(0xFFFFFFFF),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: GlassNavigationBar(
                  title: const Text('Places'),
                  leading: [
                    GlassButtonGroup(
                      items: [
                        GlassBarItem(
                          label: const Text('Edit'),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  for (final (top, buttons) in [(32.0, 32.0), (0.0, 10.0)]) {
    testWidgets(
      'on an iPad under a status bar of $top the buttons start at $buttons, the bar and its title moving with them',
      (t) async {
        t.view
          ..physicalSize = const Size(834, 1210)
          ..devicePixelRatio = 1;
        addTearDown(t.view.reset);
        await t.pumpWidget(pad(top));
        final group = t.getRect(find.byType(GlassButtonGroup));
        expect(group.top, buttons);
        expect(group.left, 10);
        expect(
          t.getRect(find.byType(GlassNavigationBar)).bottom - group.top,
          64,
        );
        expect(
          t.getRect(find.text('Places')).center.dy,
          closeTo(group.center.dy, 1),
        );
      },
    );
  }
}
