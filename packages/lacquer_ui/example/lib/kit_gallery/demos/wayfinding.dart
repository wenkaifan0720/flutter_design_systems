/// Lacquer's wayfinding: breadcrumbs, pagination, steps, page dots, the
/// menu bar and the command palette.
library;

import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The breadcrumbs, pages and commands page.
Widget kitWayfindingDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Breadcrumbs, pages and commands',
  sections: [
    KitSection(
      title: 'Breadcrumb',
      children: [
        LacquerBreadcrumb(
          crumbs: [
            LacquerCrumb(label: 'Library', onPressed: () {}),
            LacquerCrumb(label: 'Poetry', onPressed: () {}),
            const LacquerCrumb(label: 'Ariel'),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Pagination',
      children: [
        KitLive<int>(
          initial: 4,
          builder: (context, p, set) =>
              LacquerPagination(page: p, pageCount: 12, onPageChanged: set),
        ),
      ],
    ),
    const KitSection(
      title: 'Steps',
      children: [
        LacquerStepProgress(
          steps: ['Book', 'Shelf', 'Reminder'],
          currentStep: 1,
        ),
      ],
    ),
    KitSection(
      title: 'Page dots',
      children: [
        KitLive<int>(
          initial: 0,
          builder: (context, p, set) =>
              LacquerPageDots(pageCount: 4, page: p, onPageChanged: set),
        ),
      ],
    ),
    KitSection(
      title: 'Menu bar',
      note: 'For a desk: Down opens a menu, the arrows move along the bar.',
      children: [
        LacquerMenuBar(
          menus: [
            LacquerMenuBarMenu(
              label: 'Book',
              items: [
                LacquerMenuItem(
                  label: 'New book',
                  icon: const Icon(LucideIcons.plus),
                  shortcut: '⌘N',
                  onPressed: () {},
                ),
                LacquerMenuItem(label: 'Shelve', onPressed: () {}),
                LacquerMenuItem(
                  label: 'Remove',
                  isDestructiveAction: true,
                  onPressed: () {},
                ),
              ],
            ),
            LacquerMenuBarMenu(
              label: 'View',
              items: [
                LacquerMenuItem(label: 'By title', onPressed: () {}),
                LacquerMenuItem(label: 'By author', onPressed: () {}),
              ],
            ),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Command palette',
      children: [
        Builder(
          builder: (context) => LacquerButton(
            icon: const Icon(LucideIcons.command),
            onPressed: () =>
                showLacquerCommandPalette(context, commands: _commands),
            child: const Text('Open the palette'),
          ),
        ),
        SizedBox(
          height: 300,
          child: LacquerCommandPalette(commands: _commands),
        ),
      ],
    ),
  ],
);

final _commands = [
  LacquerCommand(
    label: 'New book',
    group: 'Books',
    icon: const Icon(LucideIcons.plus),
    shortcut: '⌘N',
    onPressed: () {},
  ),
  LacquerCommand(
    label: 'Shelve',
    group: 'Books',
    icon: const Icon(LucideIcons.bookMarked),
    keywords: const ['file', 'move'],
    onPressed: () {},
  ),
  LacquerCommand(
    label: 'Settings',
    group: 'Go to',
    icon: const Icon(LucideIcons.settings),
    onPressed: () {},
  ),
];
