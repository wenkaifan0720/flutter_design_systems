import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A menu's words, drawn afresh each frame as it folds, are drawn again in that frame for glass that comes over them; they last the frame.
void main() {
  SceneBinding.instance;

  testWidgets(
    'glass that comes over a menu as it folds sees its words, drawn again in the same frame',
    (t) async {
      await ready(t);
      var over = false;
      await t.pumpWidget(
        stage(
          StatefulBuilder(
            builder: (context, setState) => SizedBox(
              width: 440,
              height: 480,
              child: Stack(
                children: [
                  Overlay(
                    initialEntries: [
                      OverlayEntry(
                        builder: (_) => Center(
                          child: GlassMenu(
                            semanticLabel: 'More',
                            items: [
                              GlassMenuItem(
                                label: 'Show the card',
                                onSelected: () => setState(() => over = true),
                              ),
                            ],
                            child: const SizedBox.square(dimension: 44),
                          ),
                        ),
                      ),
                    ],
                  ),
                  // A card of glass over the menu, as a sheet comes over it when a row opens one.
                  if (over)
                    const Positioned(
                      left: 60,
                      top: 120,
                      width: 320,
                      height: 240,
                      child: Glass(
                        shape: GlassShape.rounded(26),
                        child: SizedBox.expand(),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await t.tap(find.bySemanticsLabel('More'));
      await t.pumpAndSettle();
      await t.tap(find.text('Show the card'));
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 16));
        expect(t.takeException(), isNull, reason: 'frame $i');
      }
    },
  );
}
