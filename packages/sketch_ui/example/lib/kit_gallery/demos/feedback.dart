import 'package:material_ui/material_ui.dart';
import 'package:sketch_ui/sketch_ui.dart';

import '../kit.dart';

/// Tags and progress.
Widget kitFeedbackDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Feedback',
  sections: const [_Tags(), _Progress()],
);

class _Tags extends StatelessWidget {
  const _Tags();

  @override
  Widget build(BuildContext context) => const KitSection(
    title: 'Tags',
    note: 'Each tone has its own pip, so none rests on colour alone; a hatched band at the start.',
    children: [
      KitRow(
        children: [
          SketchTag(label: 'To read'),
          SketchTag(label: 'Reading', tone: SketchTone.info),
          SketchTag(label: 'Finished', tone: SketchTone.success),
          SketchTag(label: 'Paused', tone: SketchTone.warning),
          SketchTag(label: 'Overdue', tone: SketchTone.danger),
        ],
      ),
    ],
  );
}

class _Progress extends StatelessWidget {
  const _Progress();

  @override
  Widget build(BuildContext context) => const KitSection(
    title: 'Progress',
    children: [
      SketchProgressBar(value: 0.62, semanticLabel: 'The Salt Orchard read'),
      SketchProgressBar(value: 0.18, semanticLabel: 'Small Hours read'),
      SketchProgressBar(value: 1, semanticLabel: 'Paper Boats read'),
    ],
  );
}
