// Overlays: the dialog with its hazard band (red when it confirms a loss),
// the sheet from the foot, and the toast with its bar of the fill ink.
import 'package:material_ui/material_ui.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import '../kit.dart';

/// The overlays page.
Widget kitOverlaysDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Dialogs, sheets and toasts',
  sections: const [_Overlays()],
);

class _Overlays extends StatelessWidget {
  const _Overlays();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KitSection(
        title: 'Dialogs',
        children: [
          const CyberdeckDialog(
            title: 'Rename shelf',
            content: Text('The shelf keeps its books and its notes.'),
          ),
          const CyberdeckDialog(
            title: 'Delete “Piranesi”?',
            isDestructive: true,
            content: Text(
              'The book and its 3 notes leave your shelf. This can’t be undone.',
            ),
          ),
          KitRow(
            children: [
              CyberdeckButton(
                onPressed: () => showCyberdeckDialog<void>(
                  context: context,
                  builder: (context) => CyberdeckDialog(
                    title: 'Delete “Piranesi”?',
                    isDestructive: true,
                    content: const Text(
                      'The book and its 3 notes leave your shelf. This can’t be undone.',
                    ),
                    actions: [
                      CyberdeckButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                      CyberdeckButton.primary(
                        isDestructiveAction: true,
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                ),
                child: const Text('Open a dialog'),
              ),
              CyberdeckButton(
                onPressed: () => showCyberdeckBottomSheet<void>(
                  context: context,
                  title: 'Sort by',
                  builder: (context) => CyberdeckRadioGroup<String>(
                    options: const ['Title', 'Author', 'Date added'],
                    groupValue: 'Title',
                    labelOf: (s) => s,
                    onChanged: (_) => Navigator.of(context).pop(),
                  ),
                ),
                child: const Text('Open a sheet'),
              ),
              CyberdeckButton(
                onPressed: () => showCyberdeckToast(
                  context,
                  'Book deleted',
                  actionLabel: 'Undo',
                  onAction: () {},
                ),
                child: const Text('Show a toast'),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
