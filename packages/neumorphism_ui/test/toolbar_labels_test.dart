// A toolbar's buttons know the room of the line: a label stands on one line
// where the line has room for it, whatever the button's width alone would
// take.
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

const _glyph = IconData(0xe900);
const _acts = ['Edit', 'Move to project', 'Duplicate entry', 'Delete'];

void main() {
  setUpAll(neumorphicLoadFonts);

  for (final direction in TextDirection.values) {
    for (final width in const [390.0, 820.0, 1440.0]) {
      testWidgets('a label on one line, $width wide, ${direction.name}', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 844);
        addTearDown(tester.view.reset);
        for (final scale in const [1.0, 2.0]) {
          var hidden = const <int>[];
          await tester.pumpWidget(
            NeumorphicApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: Directionality(textDirection: direction, child: child!),
              ),
              home: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: NeumorphicToolbar(
                    overflowBuilder: (context, folded) {
                      hidden = folded;
                      return NeumorphicIconButton(
                        const Icon(_glyph),
                        semanticLabel: 'More',
                        onPressed: () {},
                      );
                    },
                    children: [
                      for (final act in _acts)
                        NeumorphicButton(
                          icon: const Icon(_glyph),
                          onPressed: () {},
                          child: Text(act),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(hidden.length, lessThan(_acts.length));
          for (final (i, act) in _acts.indexed) {
            if (hidden.contains(i)) continue;
            final label = tester.renderObject<RenderParagraph>(
              find.descendant(
                of: find.text(act),
                matching: find.byType(RichText),
              ),
            );
            expect(
              label.size.width,
              greaterThanOrEqualTo(
                label.getMaxIntrinsicWidth(double.infinity) - .5,
              ),
              reason: '$act at $scale',
            );
          }
        }
      });
    }
  }
}
