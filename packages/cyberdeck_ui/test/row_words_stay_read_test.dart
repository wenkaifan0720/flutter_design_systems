// The words of a row can be read all the while it is chosen and let go again. They took the dark ink of its yellow block at
// once, and a dark row was empty until the block had come.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart' show RawPalette;

void main() {
  for (final theme in [CyberdeckThemeData.light(), CyberdeckThemeData.dark()]) {
    for (final hasAction in [false, true]) {
      testWidgets('a row ${hasAction ? 'with a button, ' : ''}in '
          '${theme.colors.brightness.name}', (tester) async {
        final chosen = ValueNotifier(false);
        addTearDown(chosen.dispose);
        await tester.pumpWidget(
          CyberdeckApp(
            theme: theme,
            home: Align(
              alignment: Alignment.topLeft,
              child: ValueListenableBuilder(
                valueListenable: chosen,
                builder: (context, on, _) => CyberdeckListTile(
                  title: const Text('Piranesi'),
                  subtitle: const Text('Susanna Clarke'),
                  selected: on,
                  onTap: () {},
                  action: hasAction
                      ? CyberdeckIconButton(
                          icon: const Icon(LucideIcons.ellipsis),
                          semanticLabel: 'Book actions',
                          onPressed: () {},
                        )
                      : null,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final page = theme.colors.background;
        // How well the words stand out from the row as it is now.
        double least() {
          final row = tester
              .widgetList<DecoratedBox>(
                find.ancestor(
                  of: find.text('Piranesi'),
                  matching: find.byType(DecoratedBox),
                ),
              )
              .map((box) => box.decoration)
              .whereType<ShapeDecoration>()
              .first;
          final ground = Color.alphaBlend(row.color!, page);
          return [
            for (final words in ['Piranesi', 'Susanna Clarke'])
              RawPalette.contrastRatio(
                Color.alphaBlend(
                  tester
                      .renderObject<RenderParagraph>(
                        find.descendant(
                          of: find.text(words),
                          matching: find.byType(RichText),
                        ),
                      )
                      .text
                      .style!
                      .color!,
                  ground,
                ),
                ground,
              ),
          ].reduce((a, b) => a < b ? a : b);
        }

        for (final on in [true, false]) {
          chosen.value = on;
          for (var i = 0; i < 16; i++) {
            await tester.pump(Duration(milliseconds: i == 0 ? 0 : 8));
            expect(least(), greaterThan(2), reason: '$on, picture $i');
          }
          await tester.pumpAndSettle();
          expect(least(), greaterThan(4.5), reason: '$on, at rest');
        }
      });
    }
  }
}
