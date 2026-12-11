/// [FrostedButtonGroup] and [FrostedKbd]: acts that belong together, and
/// the keys that reach them.
library;

import 'package:frosted_ui/frosted_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

Widget kitActionsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  measured: true,
  title: 'Button group & keys',
  sections: [
    kitSection(
      'Button group',
      children: [
        kitRow([
          FrostedButtonGroup(
            semanticLabel: 'History',
            items: [
              FrostedButtonGroupItem(
                label: Text('Undo'),
                icon: Icon(FrostedGlyphs.undo),
                showLabel: false,
                onPressed: () {},
              ),
              FrostedButtonGroupItem(
                label: Text('Redo'),
                icon: Icon(FrostedGlyphs.redo),
                showLabel: false,
                onPressed: () {},
              ),
            ],
          ),
          KitHeld<int>(
            0,
            (i, set) => FrostedButtonGroup(
              semanticLabel: 'View',
              items: [
                for (final (n, word) in const ['Day', 'Week', 'Month'].indexed)
                  FrostedButtonGroupItem(
                    label: Text(word),
                    selected: i == n,
                    onPressed: () => set(n),
                  ),
              ],
            ),
          ),
        ]),
      ],
    ),
    kitSection(
      'Toolbar',
      children: [
        KitHeld<Set<int>>(
          const {0},
          (on, set) => FrostedButtonGroup(
            semanticLabel: 'Text formatting',
            items: [
              for (final (n, (word, glyph)) in const [
                ('Bold', LucideIcons.bold),
                ('Italic', LucideIcons.italic),
                ('Underline', LucideIcons.underline),
              ].indexed)
                FrostedButtonGroupItem(
                  label: Text(word),
                  icon: Icon(glyph),
                  showLabel: false,
                  selected: on.contains(n),
                  onPressed: () =>
                      set(on.contains(n) ? ({...on}..remove(n)) : {...on, n}),
                ),
              FrostedButtonGroupItem(
                label: const Text('Clear'),
                onPressed: () => set(const {}),
              ),
            ],
          ),
        ),
      ],
    ),
    kitSection(
      'Keys',
      children: [
        kitRow(const [
          FrostedKbd('Esc'),
          FrostedKbd.combo(['⌘', 'K'], semanticsLabel: 'Command K'),
          FrostedKbd.combo(['Ctrl', 'Shift', 'P']),
        ]),
      ],
    ),
  ],
);

/// Undo and redo, joined: a toolbar's pair of glyph buttons.
Widget kitSpecimenButtonGroup() => Center(
  heightFactor: 1,
  child: FrostedButtonGroup(
    items: [
      FrostedButtonGroupItem(
        label: Text('Undo'),
        icon: Icon(FrostedGlyphs.undo),
        showLabel: false,
        onPressed: () {},
      ),
      FrostedButtonGroupItem(
        label: Text('Redo'),
        icon: Icon(FrostedGlyphs.redo),
        showLabel: false,
        onPressed: () {},
      ),
    ],
  ),
);

/// A shortcut's keys, as a menu or a tooltip names them.
Widget kitSpecimenKbd() => const Center(
  heightFactor: 1,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 4,
    children: [FrostedKbd('⌘'), FrostedKbd('K')],
  ),
);
