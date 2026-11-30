/// Lacquer's grouped actions: a button group, toggles, a split button, a
/// link and keys, each on brass and lacquer.
library;

import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The groups, toggles and links page.
Widget kitActionsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Groups, toggles and links',
  sections: [
    KitSection(
      title: 'Button group',
      children: [
        LacquerButtonGroup(
          items: [
            LacquerButtonGroupItem(label: 'Cover', onPressed: () {}),
            LacquerButtonGroupItem(label: 'Spine', onPressed: () {}),
            LacquerButtonGroupItem(label: 'Notes', onPressed: () {}),
          ],
        ),
        LacquerButtonGroup(
          iconsOnly: true,
          items: [
            LacquerButtonGroupItem(
              label: 'Previous chapter',
              icon: const Icon(LucideIcons.chevronsLeft),
              onPressed: () {},
            ),
            LacquerButtonGroupItem(
              label: 'Bookmark',
              icon: const Icon(LucideIcons.bookmark),
              onPressed: () {},
            ),
            LacquerButtonGroupItem(
              label: 'Next chapter',
              icon: const Icon(LucideIcons.chevronsRight),
              onPressed: () {},
            ),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Toggles',
      note: 'Each one on or off; the ones on wear the lacquer plaque.',
      children: [
        KitLive<Set<String>>(
          initial: const {'bold'},
          builder: (context, on, set) => LacquerToggleGroup<String>(
            semanticLabel: 'Note style',
            selected: on,
            onSelectionChanged: set,
            toggles: const [
              LacquerToggle(
                value: 'bold',
                label: 'Bold',
                icon: Icon(LucideIcons.bold),
              ),
              LacquerToggle(
                value: 'italic',
                label: 'Italic',
                icon: Icon(LucideIcons.italic),
              ),
              LacquerToggle(
                value: 'underline',
                label: 'Underline',
                icon: Icon(LucideIcons.underline),
              ),
            ],
          ),
        ),
        KitLive<Set<String>>(
          initial: const {'left'},
          builder: (context, on, set) => LacquerToggleGroup<String>(
            semanticLabel: 'Alignment',
            iconsOnly: true,
            multiSelectionEnabled: false,
            emptySelectionAllowed: false,
            selected: on,
            onSelectionChanged: set,
            toggles: const [
              LacquerToggle(
                value: 'left',
                label: 'Align start',
                icon: Icon(LucideIcons.textAlignStart),
              ),
              LacquerToggle(
                value: 'center',
                label: 'Centre',
                icon: Icon(LucideIcons.textAlignCenter),
              ),
              LacquerToggle(
                value: 'right',
                label: 'Align end',
                icon: Icon(LucideIcons.textAlignEnd),
              ),
            ],
          ),
        ),
      ],
    ),
    KitSection(
      title: 'Split button',
      children: [
        KitRow(
          children: [
            LacquerSplitButton.primary(
              label: 'Save',
              onPressed: () {},
              actions: [
                LacquerSplitAction(label: 'Save a copy', onPressed: () {}),
                LacquerSplitAction(label: 'Save as draft', onPressed: () {}),
              ],
            ),
            LacquerSplitButton(
              label: 'Export',
              onPressed: () {},
              actions: [
                LacquerSplitAction(label: 'As a PDF', onPressed: () {}),
                LacquerSplitAction(label: 'As plain text', onPressed: () {}),
              ],
            ),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Link and keys',
      children: [
        LacquerLink('Reading terms', onPressed: () {}),
        const KitRow(
          children: [
            LacquerKbd('⌘'),
            LacquerKbd('K'),
            LacquerKbd('Esc'),
            LacquerKbd('⇧', semanticLabel: 'Shift'),
          ],
        ),
      ],
    ),
  ],
);
