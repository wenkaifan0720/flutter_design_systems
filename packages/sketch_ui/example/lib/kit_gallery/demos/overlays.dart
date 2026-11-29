import 'package:material_ui/material_ui.dart';
import 'package:sketch_ui/sketch_ui.dart';

import '../kit.dart';

/// A dialog, a sheet and a toast.
Widget kitOverlaysDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Dialogs and sheets',
  sections: const [_Overlays()],
);

class _Overlays extends StatelessWidget {
  const _Overlays();

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Laid over the page',
    note: 'Paper laid on the notebook, a darker pencil round it; the page dims under it.',
    children: [
      KitRow(
        children: [
          SketchButton(
            onPressed: () => showSketchDialog<void>(
              context: context,
              builder: (context) => SketchDialog(
                title: 'Remove “Paper Boats”?',
                content: const Text('Its notes and quotes go with it.'),
                actions: [
                  SketchButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Keep it'),
                  ),
                  SketchButton.primary(
                    isDestructiveAction: true,
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Remove'),
                  ),
                ],
              ),
            ),
            child: const Text('Dialog'),
          ),
          SketchButton(
            onPressed: () => showSketchBottomSheet<void>(
              context: context,
              title: 'Sort books by',
              builder: (context) => SketchRadioGroup<String>(
                options: const ['Recently opened', 'Title', 'Author'],
                groupValue: 'Title',
                labelOf: (v) => v,
                onChanged: (_) => Navigator.of(context).pop(),
              ),
            ),
            child: const Text('Sheet'),
          ),
          SketchButton(
            onPressed: () => showSketchToast(
              context,
              'Added to your shelf',
              actionLabel: 'Undo',
              onAction: () {},
            ),
            child: const Text('Toast'),
          ),
        ],
      ),
      const SketchDialog(
        title: 'A dialog, at rest',
        content: Text('As it stands over the page.'),
      ),
    ],
  );
}
