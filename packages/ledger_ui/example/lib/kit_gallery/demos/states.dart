/// What a page shows while it waits, when it fails and when it has nothing
/// ([LedgerLoadingState], [LedgerErrorState], [LedgerEmptyState]: the blank
/// ledger page, with its seal when it is empty), and the toast:
/// [LedgerToast.show] raising one live over the page, and its card
/// ([LedgerToastCard]) drawn in place.
library;

import 'package:ledger_ui/ledger_ui.dart';
import 'package:ledger_ui/ledger_host.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

Widget kitStatesDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'States & toast',
  sections: [
    kitSection(
      'Toast, raised',
      children: [
        Builder(
          builder: (context) => kitRow([
            LedgerButton(
              Text('Move to Groceries'),
              onPressed: () => LedgerToast.show(
                context,
                'Moved to Groceries',
                actionLabel: 'Undo',
                onActionPressed: () {},
              ),
            ),
            LedgerButton(
              Text('Copy card number'),
              icon: const Icon(LucideIcons.copy),
              onPressed: () => LedgerToast.show(
                context,
                'Card number copied',
                icon: const Icon(LucideIcons.copy),
              ),
            ),
          ]),
        ),
      ],
    ),
    kitSection(
      'Toast, in place',
      children: [
        // At the width a toast is raised at, never the column's: a slip, not
        // a banner.
        for (final toast in [
          kitSpecimenToastMoved(),
          kitSpecimenToastCopied(),
          kitSpecimenToastSent(),
        ])
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: LedgerChromeMetrics.toastWidth,
              ),
              child: toast,
            ),
          ),
      ],
    ),
    kitSection('Loading', children: [kitSpecimenLoadingState()]),
    kitSection('Error', children: [kitSpecimenErrorState()]),
    kitSection('Empty', children: [kitSpecimenEmptyState()]),
  ],
);

// --- Specimens --------------------------------------------------------------
// One builder per specimen in metadata.yaml. The stage (kitSpecimenStage)
// styles them; a builder never names a style.

Widget kitSpecimenToastMoved() => LedgerToastCard(
  Text('Moved to Groceries'),
  actionLabel: Text('Undo'),
  onActionPressed: () {},
);

Widget kitSpecimenToastCopied() => const LedgerToastCard(
  Text('Card number copied'),
  icon: Icon(LucideIcons.copy),
);

Widget kitSpecimenToastSent() => const LedgerToastCard(
  Text('Request sent to Jonah'),
  icon: Icon(LucideIcons.send),
);

Widget kitSpecimenLoadingState() =>
    const LedgerLoadingState(message: Text('Loading activity'));

Widget kitSpecimenErrorState() => LedgerErrorState(
  title: Text('Activity didn’t load'),
  message: Text('Check your connection and try again.'),
  onRetryPressed: () {},
);

/// The source's empty search (the sample data's search example, with the
/// Money in filter on).
Widget kitSpecimenEmptyState() => LedgerEmptyState(
  title: Text('Nothing for'),
  titleItalic: Text('“sushi”'),
  body: Text(
    'With the Money in filter on, nothing in October matches. Clear the filters to '
    'search all of it, or browse a category instead.',
  ),
  seal: const LedgerSeal(
    kicker: Text('Search'),
    value: Text('No\nentries'),
    foot: Text('October'),
    tone: LedgerSealTone.plain,
  ),
  actionLabel: Text('Clear filters'),
  actionIcon: const Icon(LucideIcons.x),
  onActionPressed: () {},
);
