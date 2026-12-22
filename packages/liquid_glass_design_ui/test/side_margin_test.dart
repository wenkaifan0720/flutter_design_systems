import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

void main() {
  SceneBinding.instance;

  void screen(WidgetTester t, double width) {
    t.view
      ..physicalSize = Size(width, 874)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  // How far a part stands from the sides of a screen [width] wide.
  (double, double) sides(WidgetTester t, Finder part, double width) {
    final r = t.getRect(part);
    return (r.left, width - r.right);
  }

  // The card of the [i]th section, without its margin.
  Finder card(int i) => find
      .descendant(
        of: find.byType(GlassListSection).at(i),
        matching: find.byType(Column),
      )
      .first;

  for (final (width, margin) in [
    (375.0, 16.0),
    (402.0, 16.0),
    (414.0, 20.0),
    (420.0, 20.0),
    (440.0, 20.0),
  ]) {
    testWidgets(
      'cards, bar buttons and the large title keep $margin points from the sides of a phone $width wide',
      (t) async {
        screen(t, width);
        await t.pumpWidget(
          stage(
            size: Size(width, 874),
            Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: GlassNavigationBar(
                    title: const Text('Places'),
                    large: true,
                    leading: [
                      GlassButtonGroup(
                        items: [GlassBarItem.back(onPressed: () {})],
                      ),
                    ],
                    trailing: [
                      GlassButtonGroup(
                        items: [
                          GlassBarItem(
                            label: const Text('Done'),
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Positioned(
                  top: 200,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      GlassListSection(
                        children: [GlassListRow(title: Text('Wi-Fi'))],
                      ),
                      GlassDescriptionList(
                        items: [
                          GlassDescription(
                            term: Text('Length'),
                            detail: Text('5.8 km'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
        expect(sides(t, card(0), width), (margin, margin));
        expect(sides(t, card(1), width), (margin, margin));
        final groups = find.byType(GlassButtonGroup);
        expect(t.getRect(groups.first).left, margin);
        expect(width - t.getRect(groups.last).right, margin);
        final titles = find.text('Places');
        final large = [
          for (var i = 0; i < titles.evaluate().length; i++)
            t.getRect(titles.at(i)).left,
        ].reduce((a, b) => a < b ? a : b);
        expect(large, margin);
      },
    );
  }

  testWidgets('a page stands its own parts in line with them', (t) async {
    for (final (width, margin) in [(402.0, 16.0), (440.0, 20.0)]) {
      screen(t, width);
      await t.pumpWidget(
        stage(
          size: Size(width, 874),
          SizedBox(
            width: width,
            child: Builder(
              builder: (context) => Padding(
                padding: GlassListSection.marginOf(context).copyWith(top: 8),
                child: const GlassSearchField(),
              ),
            ),
          ),
        ),
      );
      expect(sides(t, find.byType(GlassSearchField), width), (margin, margin));
    }
  });

  testWidgets('a margin given is kept at any width', (t) async {
    screen(t, 402);
    await t.pumpWidget(
      stage(
        size: const Size(402, 874),
        const SizedBox(
          width: 402,
          child: GlassListSection(
            margin: EdgeInsets.symmetric(horizontal: 30),
            children: [GlassListRow(title: Text('Wi-Fi'))],
          ),
        ),
      ),
    );
    expect(sides(t, card(0), 402), (30.0, 30.0));
  });
}
