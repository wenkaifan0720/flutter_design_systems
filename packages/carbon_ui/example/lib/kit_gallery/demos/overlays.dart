import 'package:carbon_ui/carbon_ui.dart';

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
    note: "Carbon's modal: layer-01 over the overlay token, square, its buttons full-bleed at its foot.",
    children: [
      KitRow(
        children: [
          CarbonButton(
            onPressed: () => showCarbonDialog<void>(
              context: context,
              builder: (context) => CarbonDialog(
                title: Text('Remove “Paper Boats”?'),
                content: const Text('Its notes and quotes go with it.'),
                actions: [
                  CarbonButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Keep it'),
                  ),
                  CarbonButton.primary(
                    isDestructiveAction: true,
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Remove'),
                  ),
                ],
              ),
            ),
            child: const Text('Dialog'),
          ),
          CarbonButton(
            onPressed: () => showCarbonBottomSheet<void>(
              context: context,
              title: Text('Sort books by'),
              builder: (context) => CarbonRadioGroup<String>(
                options: const ['Recently opened', 'Title', 'Author'],
                groupValue: 'Title',
                labelOf: (v) => v,
                onChanged: (_) => Navigator.of(context).pop(),
              ),
            ),
            child: const Text('Sheet'),
          ),
          CarbonButton(
            onPressed: () => showCarbonToast(
              context,
              'Added to your shelf',
              actionLabel: 'Undo',
              onAction: () {},
            ),
            child: const Text('Toast'),
          ),
        ],
      ),
      const CarbonDialog(
        title: Text('A dialog, at rest'),
        content: Text('As it stands over the page.'),
      ),
    ],
  );
}
