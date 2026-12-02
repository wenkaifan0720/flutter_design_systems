/// What a page shows while it waits, when it fails and when it has nothing
/// ([FrostedLoadingState], [FrostedErrorState], [FrostedEmptyState] with its
/// [FrostedSpectrumArt]), and the toast: [FrostedToast.show] raising one live over
/// the page, and its slab ([FrostedSnackBar]) drawn in place.
library;

import 'package:frosted_ui/frosted_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

Widget kitStatesDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  measured: true,
  title: kitSay('States & toast'),
  sections: [
    kitSection(
      kitSay('Toast, raised'),
      children: [
        Builder(
          builder: (context) => kitRow([
            FrostedButton.glass(
              onPressed: () => FrostedToast.show(
                context,
                Text(kitSay('Moved to Groceries')),
                actionLabel: Text(kitSay('Undo')),
                onAction: () {},
              ),
              child: Text(kitSay('Move to Groceries')),
            ),
            FrostedButton.glass(
              icon: Icon(LucideIcons.copy),
              onPressed: () => FrostedToast.show(
                context,
                Text(kitSay('Card number copied')),
                icon: Icon(LucideIcons.copy),
              ),
              child: Text(kitSay('Copy card number')),
            ),
          ]),
        ),
      ],
    ),
    kitSection(
      kitSay('Toast, in place'),
      children: [
        kitSpecimenToastMoved(),
        kitSpecimenToastCopied(),
        kitSpecimenToastSent(),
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

Widget kitSpecimenToastMoved() => FrostedSnackBar(
  Text(kitSay('Moved to Groceries')),
  actionLabel: Text(kitSay('Undo')),
  onAction: () {},
);

Widget kitSpecimenToastCopied() => FrostedSnackBar(
  Text(kitSay('Card number copied')),
  icon: Icon(LucideIcons.copy),
);

Widget kitSpecimenToastSent() => FrostedSnackBar(
  Text(kitSay('Request sent to Jonah')),
  icon: Icon(FrostedGlyphs.send),
);

Widget kitSpecimenLoadingState() =>
    FrostedLoadingState(message: Text(kitSay('Loading your accounts')));

Widget kitSpecimenErrorState() => FrostedErrorState(
  title: Text(kitSay("Couldn't load your accounts")),
  message: Text(kitSay('Check your connection, then try again.')),
  onRetry: () {},
);

/// No results, as the source's search draws it: the prism over its beam
/// on a glass tile with the spectrum rim, and Clear filters.
Widget kitSpecimenEmptyState() => FrostedEmptyState(
  title: Text(kitSay('No results for “sushi”')),
  body: Text(
    kitSay(
      'Nothing in October matches the Money in filter. Clear filters to search every transaction.',
    ),
  ),
  actionLabel: Text(kitSay('Clear filters')),
  actionIcon: Icon(LucideIcons.x),
  onAction: () {},
);

/// A transfer sent.
Widget kitSpecimenStatusView() => FrostedStatusView.success(
  title: Text(kitSay('Transfer sent')),
  message: Text(kitSay(r'$500.00 to Jonah Reyes arrives Thursday.')),
);
