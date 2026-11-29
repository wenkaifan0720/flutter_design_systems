import 'package:material_ui/material_ui.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// Text fields: a label in the hand, help, an error, a glyph, many lines.
Widget kitFieldsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Text fields',
  sections: const [_Fields()],
);

class _Fields extends StatelessWidget {
  const _Fields();

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Fields',
    note:
        'A box drawn round paper pressed in. After a key, a zigzag is '
        'scribbled under the label; an error draws the box twice in the '
        'danger ink.',
    gap: SketchSpacing.large,
    children: [
      SketchTextField(
        labelText: 'Title',
        hintText: 'The Salt Orchard',
        onChanged: (_) {},
      ),
      SketchTextField(
        labelText: 'Author',
        helperText: 'Leave it empty if you don’t know yet',
        onChanged: (_) {},
      ),
      SketchTextField(
        labelText: 'Pages',
        errorText: 'How many pages? A number above 0',
        onChanged: (_) {},
      ),
      SketchTextField(
        semanticLabel: 'Search books',
        hintText: 'Search books',
        leading: const Icon(LucideIcons.search),
        onChanged: (_) {},
      ),
      SketchTextField(
        labelText: 'Note',
        hintText: 'What stayed with you?',
        maxLines: 4,
        minLines: 3,
        onChanged: (_) {},
      ),
      const SketchTextField(
        labelText: 'Shelf',
        hintText: 'Kitchen',
        enabled: false,
      ),
    ],
  );
}
