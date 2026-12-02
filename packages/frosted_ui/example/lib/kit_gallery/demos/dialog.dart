/// [FrostedDialog]: a decision (Cancel / Freeze), a loss in the danger fill,
/// an acknowledgement with one act, and [FrostedDialog.show] raising one
/// over the app.
library;

import 'package:frosted_ui/frosted_ui.dart';

import '../kit.dart';

Widget kitDialogDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  measured: true,
  title: kitSay('Dialog'),
  sections: [
    kitSection(
      kitSay('Raised over the app'),
      children: [
        Builder(
          builder: (context) => FrostedButton(
            expand: true,
            onPressed: () => FrostedDialog.show(
              context,
              title: kitSay('Freeze this card?'),
              message: kitSay(
                'Payments stop until you unfreeze it. Subscriptions on it will fail.',
              ),
              confirmLabel: kitSay('Freeze'),
              cancelLabel: kitSay('Cancel'),
            ),
            child: Text(kitSay('Freeze card')),
          ),
        ),
        Builder(
          builder: (context) => FrostedButton.glass(
            expand: true,
            onPressed: () => FrostedDialog.show(
              context,
              title: kitSay('Delete Lisbon in May?'),
              message: kitSay('Its \$2,840.00 moves back to Everyday.'),
              confirmLabel: kitSay('Delete'),
              cancelLabel: kitSay('Keep'),
              isDestructiveAction: true,
            ),
            child: Text(kitSay('Delete goal')),
          ),
        ),
      ],
    ),
    kitSection('A decision', children: [kitSpecimenDialogConfirm()]),
    kitSection('A loss', children: [kitSpecimenDialogDanger()]),
    kitSection('An acknowledgement', children: [kitSpecimenDialogAck()]),
  ],
);

/// The Freeze sheet: Cancel on the glass beside Freeze in the ink.
Widget kitSpecimenDialogConfirm() => Center(
  child: FrostedDialog(
    title: Text(kitSay('Freeze this card?')),
    message: Text(kitSay('Payments stop until you unfreeze it.')),
    confirmLabel: Text(kitSay('Freeze')),
    cancelLabel: Text(kitSay('Cancel')),
    onConfirm: () {},
    onCancel: () {},
  ),
);

/// A loss: Delete in the danger fill beside Keep.
Widget kitSpecimenDialogDanger() => Center(
  child: FrostedDialog(
    title: Text(kitSay('Delete Lisbon in May?')),
    message: Text(kitSay('Its \$2,840.00 moves back to Everyday.')),
    confirmLabel: Text(kitSay('Delete')),
    cancelLabel: Text(kitSay('Keep')),
    isDestructiveAction: true,
    onConfirm: () {},
    onCancel: () {},
  ),
);

/// One act and nothing to decide.
Widget kitSpecimenDialogAck() => Center(
  child: FrostedDialog(
    title: Text(kitSay('Transfer sent')),
    message: Text(kitSay('\$500.00 reaches Jonah Reyes on Thursday.')),
    confirmLabel: Text(kitSay('Done')),
    onConfirm: () {},
  ),
);
