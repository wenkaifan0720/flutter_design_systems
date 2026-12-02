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
            LacquerButtonGroupItem(label: Text('Cover'), onPressed: () {}),
            LacquerButtonGroupItem(label: Text('Spine'), onPressed: () {}),
            LacquerButtonGroupItem(label: Text('Notes'), onPressed: () {}),
          ],
        ),
        LacquerButtonGroup(
          iconsOnly: true,
          items: [
            LacquerButtonGroupItem(
              label: Text('Previous chapter'),
              icon: const Icon(LucideIcons.chevronsLeft),
              onPressed: () {},
            ),
            LacquerButtonGroupItem(
              label: Text('Bookmark'),
              icon: const Icon(LucideIcons.bookmark),
              onPressed: () {},
            ),
            LacquerButtonGroupItem(
              label: Text('Next chapter'),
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
                label: Text('Bold'),
                icon: Icon(LucideIcons.bold),
              ),
              LacquerToggle(
                value: 'italic',
                label: Text('Italic'),
                icon: Icon(LucideIcons.italic),
              ),
              LacquerToggle(
                value: 'underline',
                label: Text('Underline'),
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
                label: Text('Align start'),
                icon: Icon(LucideIcons.textAlignStart),
              ),
              LacquerToggle(
                value: 'center',
                label: Text('Centre'),
                icon: Icon(LucideIcons.textAlignCenter),
              ),
              LacquerToggle(
                value: 'right',
                label: Text('Align end'),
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
              label: Text('Save'),
              onPressed: () {},
              actions: [
                LacquerSplitAction(label: 'Save a copy', onPressed: () {}),
                LacquerSplitAction(label: 'Save as draft', onPressed: () {}),
              ],
            ),
            LacquerSplitButton(
              label: Text('Export'),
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
        LacquerLink(Text('Reading terms'), onPressed: () {}),
        const KitRow(
          children: [
            LacquerKbd(Text('⌘')),
            LacquerKbd(Text('K')),
            LacquerKbd(Text('Esc')),
            LacquerKbd(Text('⇧'), semanticLabel: 'Shift'),
          ],
        ),
      ],
    ),
  ],
);
