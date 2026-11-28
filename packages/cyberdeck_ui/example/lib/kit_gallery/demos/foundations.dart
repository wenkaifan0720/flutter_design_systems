// Foundations: the inks of the palette by night and by day, the type, and
// the cut at each step.
import 'package:material_ui/material_ui.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import '../kit.dart';

/// The foundations page.
Widget kitFoundationsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Inks, type and the cut',
  sections: const [_Foundations()],
);

class _Foundations extends StatelessWidget {
  const _Foundations();

  @override
  Widget build(BuildContext context) {
    final theme = context.cyberdeckTheme;
    final c = theme.colors;
    final t = theme.textTheme;
    Widget ink(String name, Color color) => SizedBox(
      width: 112,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: color,
              border: Border.all(color: c.rule),
            ),
          ),
          const SizedBox(height: 4),
          Text(name, style: t.mono),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KitSection(
          title: 'Inks',
          note: 'Fill for the main action and a selection; line for outlines and focus; mark for charts.',
          children: [
            KitRow(
              children: [
                ink('fill', c.fill),
                ink('line', c.line),
                ink('mark', c.mark),
                ink('ground', c.ground),
                ink('surface', c.surface),
                ink('ink', c.ink),
                ink('danger', c.danger),
                ink('success', c.success),
                ink('warning', c.warning),
                ink('info', c.info),
              ],
            ),
          ],
        ),
        KitSection(
          title: 'Type',
          children: [
            Text('SHELF', style: t.display),
            Text('ADD BOOK', style: t.headline),
            Text('€12,480.55', style: t.figure),
            Text('The Left Hand of Darkness', style: t.heading),
            Text(
              'Winter on Gethen. Genly Ai and Estraven cross the Gobrin ice; the friendship is the book.',
              style: t.body,
            ),
            Text('SAVE BOOK', style: t.label),
            Text('FIELD LABEL', style: t.caption),
            Text('SH-2041 · 10:42', style: t.mono),
          ],
        ),
        KitSection(
          title: 'The cut',
          note: 'One 45° bevel per part, sized to it: 4, 6, 10, 16 and 18.',
          children: [
            KitRow(
              children: [
                for (final (name, step) in const [
                  ('XS 4', RawCorner.extraSmall),
                  ('S 6', RawCorner.small),
                  ('M 10', RawCorner.medium),
                  ('L 16', RawCorner.large),
                  ('XL 18', RawCorner.extraLarge),
                ])
                  SizedBox(
                    width: 96,
                    height: 72,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        color: c.surface,
                        shape: theme.shapeScheme.corners.border(
                          step,
                          side: BorderSide(color: c.edge),
                        ),
                      ),
                      child: Center(child: Text(name, style: t.mono)),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
