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
            LacquerCrumb(label: Text('Library'), onPressed: () {}),
            LacquerCrumb(label: Text('Poetry'), onPressed: () {}),
            const LacquerCrumb(label: Text('Ariel')),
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
          steps: [Text('Book'), Text('Shelf'), Text('Reminder')],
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
    const _Contents(),
    KitSection(
      title: 'Menu bar',
      note: 'For a desk: Down opens a menu, the arrows move along the bar.',
      children: [
        LacquerMenuBar(
          menus: [
            LacquerMenuBarMenu(
              label: Text('Book'),
              items: [
                LacquerMenuItem(
                  label: Text('New book'),
                  icon: const Icon(LucideIcons.plus),
                  shortcut: '⌘N',
                  onPressed: () {},
                ),
                LacquerMenuItem(label: Text('Shelve'), onPressed: () {}),
                LacquerMenuItem(
                  label: Text('Remove'),
                  isDestructiveAction: true,
                  onPressed: () {},
                ),
              ],
            ),
            LacquerMenuBarMenu(
              label: Text('View'),
              items: [
                LacquerMenuItem(label: Text('By title'), onPressed: () {}),
                LacquerMenuItem(label: Text('By author'), onPressed: () {}),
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
    label: Text('New book'),
    group: 'Books',
    icon: const Icon(LucideIcons.plus),
    shortcut: '⌘N',
    onPressed: () {},
  ),
  LacquerCommand(
    label: Text('Shelve'),
    group: 'Books',
    icon: const Icon(LucideIcons.bookMarked),
    keywords: const ['file', 'move'],
    onPressed: () {},
  ),
  LacquerCommand(
    label: Text('Settings'),
    group: 'Go to',
    icon: const Icon(LucideIcons.settings),
    onPressed: () {},
  ),
];

const _guide = [
  (
    'Borrow',
    'Four books at a time, for a month each. Ask for more at the desk.',
  ),
  (
    'Keep it longer',
    'Twice, unless somebody waits for it. The list of your books says so.',
  ),
  (
    'Read here',
    'The long room is open until ten in the evening. The lamps are yours to move.',
  ),
  (
    'Give a book',
    'We take books in good condition on the first Monday of each month.',
  ),
];

/// The headings of a long page, and which of them is read.
class _Contents extends StatelessWidget {
  const _Contents();

  @override
  Widget build(BuildContext context) {
    final t = LacquerTheme.of(context).textTheme;
    return KitSection(
      title: 'On this page',
      children: [
        SizedBox(
          height: 300,
          child: LacquerContents(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  for (final (title, text) in _guide) ...[
                    RawContentsHeading(
                      label: title,
                      child: Text(title, style: t.heading),
                    ),
                    Text(text, style: t.body),
                    const SizedBox(height: 40),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
