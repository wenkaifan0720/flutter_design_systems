/// Lacquer's overlays: the dialog in the theme's frame, the sheet rising
/// from the foot (the dialog on a desk), the side sheet, the action sheet
/// and the toast.
library;

import 'package:material_ui/material_ui.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The overlays page.
Widget kitOverlaysDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Dialogs, sheets and toasts',
  sections: [
    const KitSection(title: 'Open one', children: [_Openers()]),
    KitSection(
      title: 'A dialog, at rest',
      children: [
        Center(
          child: LacquerDialog(
            title: 'Remove “Orlando”?',
            content: const Text(
              'Its progress and its notes leave the library with it.',
            ),
            actions: [
              LacquerButton(onPressed: () {}, child: const Text('Keep')),
              LacquerButton.primary(
                isDestructiveAction: true,
                onPressed: () {},
                child: const Text('Remove'),
              ),
            ],
          ),
        ),
      ],
    ),
  ],
);

class _Openers extends StatelessWidget {
  const _Openers();

  @override
  Widget build(BuildContext context) => KitRow(
    children: [
      LacquerButton(
        onPressed: () => showLacquerDialog<void>(
          context: context,
          builder: (context) => LacquerDialog(
            title: 'Finished “Orlando”?',
            content: const Text('It moves to the Finished shelf.'),
            actions: [
              LacquerButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Not yet'),
              ),
              LacquerButton.primary(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Finished'),
              ),
            ],
          ),
        ),
        child: const Text('Dialog'),
      ),
      LacquerButton(
        onPressed: () => showLacquerBottomSheet<void>(
          context: context,
          title: 'Move to shelf',
          builder: (context) => LacquerRadioGroup<String>(
            semanticLabel: 'Shelf',
            options: const ['Reading', 'Finished', 'Wishlist'],
            groupValue: 'Reading',
            labelOf: (s) => s,
            onChanged: (_) => Navigator.of(context).pop(),
          ),
        ),
        child: const Text('Sheet'),
      ),
      LacquerButton(
        onPressed: () => showLacquerSideSheet<void>(
          context: context,
          title: 'Filters',
          builder: (context) => LacquerRadioGroup<String>(
            semanticLabel: 'Shelf',
            options: const ['All', 'Reading', 'Finished'],
            groupValue: 'All',
            labelOf: (s) => s,
            onChanged: (_) {},
          ),
          footer: [
            LacquerButton.primary(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Show books'),
            ),
          ],
        ),
        child: const Text('Side sheet'),
      ),
      LacquerButton(
        onPressed: () => showLacquerActionSheet<String>(
          context: context,
          title: 'Orlando',
          message: 'Virginia Woolf, 1928',
          actions: const [
            LacquerSheetAction(
              label: 'Share',
              value: 'share',
              icon: LucideIcons.share2,
            ),
            LacquerSheetAction(
              label: 'Move to shelf',
              value: 'move',
              icon: LucideIcons.bookMarked,
            ),
            LacquerSheetAction(
              label: 'Remove',
              value: 'remove',
              icon: LucideIcons.trash2,
              isDestructiveAction: true,
            ),
          ],
        ),
        child: const Text('Action sheet'),
      ),
      LacquerButton(
        icon: const Icon(LucideIcons.bell),
        onPressed: () => showLacquerToast(
          context,
          'Page 198 of 304',
          title: 'Progress saved',
          actionLabel: 'Undo',
          onAction: () {},
        ),
        child: const Text('Toast'),
      ),
    ],
  );
}
