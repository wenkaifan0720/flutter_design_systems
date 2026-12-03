import 'package:carbon_ui/carbon_ui.dart';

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
    note: "Carbon's tags: 24 high, fully rounded, in Carbon's tag colours; the words always name the state.",
    children: [
      KitRow(
        children: [
          CarbonTag(label: Text('To read')),
          CarbonTag(label: Text('Reading'), tone: CarbonTone.info),
          CarbonTag(label: Text('Finished'), tone: CarbonTone.success),
          CarbonTag(label: Text('Paused'), tone: CarbonTone.warning),
          CarbonTag(label: Text('Overdue'), tone: CarbonTone.danger),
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
      CarbonProgressBar(value: 0.62, semanticLabel: 'The Salt Orchard read'),
      CarbonProgressBar(value: 0.18, semanticLabel: 'Small Hours read'),
      CarbonProgressBar(value: 1, semanticLabel: 'Paper Boats read'),
    ],
  );
}
