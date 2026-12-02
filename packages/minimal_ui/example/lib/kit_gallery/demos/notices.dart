/// What a page says beside its content: tooltips, inline alerts and an
/// action sheet.
library;

import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

Widget kitNoticesDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Tooltip, banner, action sheet',
  sections: [
    kitSection(
      'Tooltip',
      children: [
        kitSpecimenTooltipIcons(),
        kitNote('Point at a glyph, long-press it, or tab to it.'),
      ],
    ),
    kitSection(
      'Banner',
      children: [
        kitSpecimenBannerTrial(),
        _LiveBanner(),
        const MinimalBanner(
          tone: MinimalTone.destructive,
          title: Text('Sync failed'),
          message: Text('Changes stay on this device until it works again.'),
        ),
        const MinimalBanner(
          tone: MinimalTone.success,
          title: Text('Domain verified'),
        ),
      ],
    ),
    kitSection(
      'Action sheet',
      children: [
        // In a row, so the trigger hugs its label.
        Builder(
          builder: (context) => kitRow([
            MinimalButton(
              variant: MinimalButtonVariant.secondary,
              onPressed: () => showMinimalActionSheet(
                context,
                title: Text('IMG_2041.jpg'),
                actions: [
                  MinimalActionSheetAction(
                    Text('Share'),
                    icon: Icon(LucideIcons.share),
                    onPressed: () {},
                  ),
                  MinimalActionSheetAction(
                    Text('Save to files'),
                    icon: Icon(LucideIcons.download),
                    onPressed: () {},
                  ),
                  MinimalActionSheetAction(
                    Text('Delete'),
                    icon: Icon(LucideIcons.trash2),
                    destructive: true,
                    onPressed: () {},
                  ),
                ],
              ),
              child: Text('Photo actions'),
            ),
          ]),
        ),
        _Afloat(kitSpecimenActionSheet()),
      ],
    ),
  ],
);

/// The action sheet shown in place, with room for its one soft shadow
/// (about 40 px out each side and 60 below): the shadow ends before the
/// next heading and, on a page wider than a phone, inside the column, never
/// over the sidebar's rule.
class _Afloat extends StatelessWidget {
  const _Afloat(this.card);

  final Widget card;

  @override
  Widget build(BuildContext context) {
    final side = MinimalLayout.isCompact(context) ? 0.0 : MinimalSpacing.s40;
    return Padding(
      padding: EdgeInsets.fromLTRB(side, 0, side, MinimalSpacing.s48),
      child: card,
    );
  }
}

class _LiveBanner extends StatefulWidget {
  @override
  State<_LiveBanner> createState() => _LiveBannerState();
}

class _LiveBannerState extends State<_LiveBanner> {
  bool _shown = true;

  @override
  Widget build(BuildContext context) => _shown
      ? MinimalBanner(
          tone: MinimalTone.primary,
          title: Text('New: saved views'),
          message: Text('Keep a filter and a sort under a name.'),
          onDismissed: () => setState(() => _shown = false),
        )
      : MinimalButton(
          variant: MinimalButtonVariant.ghost,
          onPressed: () => setState(() => _shown = true),
          child: Text('Show the banner again'),
        );
}

// --- specimens ---------------------------------------------------------------

/// A toolbar's glyphs, each named by a tooltip.
Widget kitSpecimenTooltipIcons() => kitRow([
  MinimalTooltip(
    message: 'Archive',
    child: MinimalIconButton(
      Icon(LucideIcons.archive),
      semanticLabel: 'Archive',
      onPressed: () {},
    ),
  ),
  MinimalTooltip(
    message: 'Copy link',
    child: MinimalIconButton(
      Icon(LucideIcons.link),
      semanticLabel: 'Copy link',
      onPressed: () {},
    ),
  ),
]);

/// A trial ending, with its one action.
Widget kitSpecimenBannerTrial() => MinimalBanner(
  tone: MinimalTone.warning,
  title: Text('Your trial ends Friday'),
  message: Text('Add a card to keep your projects.'),
  actions: [
    MinimalButton(
      size: MinimalButtonSize.small,
      onPressed: () {},
      child: Text('Add card'),
    ),
  ],
  onDismissed: () {},
);

/// A photo's actions, Delete last.
Widget kitSpecimenActionSheet() => MinimalActionSheet(
  title: Text('IMG_2041.jpg'),
  onCancel: () {},
  actions: [
    MinimalActionSheetAction(
      Text('Share'),
      icon: Icon(LucideIcons.share),
      onPressed: () {},
    ),
    MinimalActionSheetAction(
      Text('Save to files'),
      icon: Icon(LucideIcons.download),
      onPressed: () {},
    ),
    MinimalActionSheetAction(
      Text('Delete'),
      icon: Icon(LucideIcons.trash2),
      destructive: true,
      onPressed: () {},
    ),
  ],
);
