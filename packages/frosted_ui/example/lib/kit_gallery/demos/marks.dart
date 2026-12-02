/// The marks: [FrostedMonogram] and [FrostedIconMark] in their hues and quiet, at
/// 32, 36 and 56; [FrostedDateBlock] plain and soon; [FrostedTransactionMark]
/// by kind; [FrostedTag] in its tones, on the glass and with a figure;
/// [FrostedSwatch] before a legend's name; [FrostedPeople] of [FrostedPerson]s,
/// one chosen; and [FrostedCheckbox] at rest and kept.
library;

import 'package:frosted_ui/frosted_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

Widget kitMarksDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Marks',
  sections: [
    kitSection('Monograms', children: [kitSpecimenMonograms()]),
    kitSection('Tokens, and the quiet token', children: [kitSpecimenTokens()]),
    kitSection('Three sizes', children: [kitSpecimenMarkSizes()]),
    kitSection('Date blocks', children: [kitSpecimenDateBlocks()]),
    kitSection('Chips', children: [kitSpecimenChips()]),
    kitSection(
      'Swatches before a legend\'s names',
      children: [
        Builder(
          builder: (context) {
            final t = FrostedTheme.pageOf(context);
            // A Wrap: at large text the names take a second line.
            return Wrap(
              spacing: FrostedSpacing.s16,
              runSpacing: FrostedSpacing.s8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final (hue, name) in [
                  (t.hues.orchid, 'Groceries'),
                  (t.hues.coral, 'Dining'),
                  (t.hues.mint, 'Transport'),
                ])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: FrostedSpacing.s6,
                    children: [
                      FrostedSwatch(hue),
                      Text(name, style: t.textTheme.bodyMedium),
                    ],
                  ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: FrostedSpacing.s6,
                  children: [
                    FrostedSwatch(t.hues.seafoam, part: true),
                    Text('Left', style: t.textTheme.bodyMedium),
                  ],
                ),
              ],
            );
          },
        ),
      ],
    ),
    kitSection('Checks at rest and kept', children: [kitSpecimenCheck()]),
  ],
);

/// Three merchants in their categories' hues, and a person with none.
Widget kitSpecimenMonograms() => Builder(
  builder: (context) {
    final t = context.frostedTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: FrostedSpacing.s12,
      children: [
        FrostedMonogram('Blue Fern Café', hue: t.hues.coral),
        FrostedMonogram('Linden Court Apartments', hue: t.hues.periwinkle),
        FrostedMonogram('Cinema Lumen', hue: t.hues.lemon),
        const FrostedMonogram('Jonah Reyes'),
      ],
    );
  },
);

/// Three accounts' tokens in their hues, and the quiet token of a repeat.
Widget kitSpecimenTokens() => Builder(
  builder: (context) {
    final t = context.frostedTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: FrostedSpacing.s12,
      children: [
        FrostedIconMark(
          Icon(LucideIcons.wallet),
          hue: t.hues.cyan,
          label: 'Everyday',
        ),
        FrostedIconMark(
          Icon(LucideIcons.plane),
          hue: t.hues.sunset,
          label: 'Lisbon fund',
        ),
        FrostedIconMark(
          Icon(LucideIcons.house),
          hue: t.hues.periwinkle,
          label: 'Rent',
        ),
        const FrostedIconMark(Icon(LucideIcons.repeat), quiet: true),
      ],
    );
  },
);

/// A monogram and a token at 32, 36 and 56.
Widget kitSpecimenMarkSizes() => Builder(
  builder: (context) {
    final t = context.frostedTheme;
    // A Wrap: the marks grow with the text, and take a second line.
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: FrostedSpacing.s12,
      runSpacing: FrostedSpacing.s12,
      children: [
        for (final size in FrostedMarkSize.values) ...[
          FrostedMonogram('Blue Fern Café', hue: t.hues.coral, size: size),
          FrostedIconMark(
            Icon(LucideIcons.wallet),
            hue: t.hues.cyan,
            size: size,
          ),
        ],
      ],
    );
  },
);

/// A bill's date, and one due soon in the rent's hue.
Widget kitSpecimenDateBlocks() => Builder(
  builder: (context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: FrostedSpacing.s12,
    children: [
      FrostedDateBlock(DateTime(2026, 11, 12)),
      FrostedDateBlock(
        DateTime(2026, 11, 1),
        soon: true,
        hue: context.frostedTheme.hues.periwinkle,
      ),
    ],
  ),
);

/// Chips in every tone as the source sets them (Posted with its check,
/// On track green, Behind warm with the clock, Over budget, Frozen cold
/// with the snowflake), the card's glass pill, and one with a figure.
Widget kitSpecimenChips() => const Wrap(
  spacing: FrostedSpacing.s8,
  runSpacing: FrostedSpacing.s8,
  children: [
    FrostedTag(Text('Posted'), icon: Icon(LucideIcons.check)),
    FrostedTag(
      Text('On track'),
      icon: Icon(LucideIcons.check),
      tone: FrostedTone.success,
    ),
    FrostedTag(
      Text('Behind'),
      icon: Icon(LucideIcons.clock),
      tone: FrostedTone.warning,
    ),
    FrostedTag(Text('Over budget'), tone: FrostedTone.danger),
    FrostedTag(
      Text('Frozen'),
      icon: Icon(LucideIcons.snowflake),
      tone: FrostedTone.info,
    ),
    FrostedTag(Text('Credit'), variant: FrostedTagVariant.glass),
    FrostedTag(Text('results'), figure: '13'),
  ],
);

/// A check at rest beside its words, and one kept that only reports
/// (DERIVED: the ring at rest is drawn from the tokens).
Widget kitSpecimenCheck() => Builder(
  builder: (context) {
    final t = FrostedTheme.pageOf(context);
    return Wrap(
      spacing: FrostedSpacing.s24,
      runSpacing: FrostedSpacing.s12,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: FrostedSpacing.s8,
          children: [
            FrostedCheckbox(
              value: false,
              semanticLabel: 'Round up spare change',
              onChanged: (_) {},
            ),
            // Flexible: at large text the words wrap beside the box.
            Flexible(
              child: Text(
                'Round up spare change',
                style: t.textTheme.titleMedium,
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: FrostedSpacing.s8,
          children: [
            // A live check (a null onChanged would paint it disabled).
            FrostedCheckbox(
              value: true,
              semanticLabel: 'Rent paid',
              onChanged: (_) {},
            ),
            Flexible(child: Text('Rent paid', style: t.textTheme.titleMedium)),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: FrostedSpacing.s8,
          children: [
            FrostedCheckbox(
              value: null,
              tristate: true,
              semanticLabel: 'Some bills paid',
              onChanged: (_) {},
            ),
            Flexible(
              child: Text('Some bills paid', style: t.textTheme.titleMedium),
            ),
          ],
        ),
      ],
    );
  },
);
