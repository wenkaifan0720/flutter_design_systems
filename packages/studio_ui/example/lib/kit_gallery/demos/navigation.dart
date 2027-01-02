import 'package:studio_ui/studio_ui.dart';

import '../kit.dart';

const _places = [
  StudioDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
  StudioDestination(icon: Icon(LucideIcons.libraryBig), label: Text('Library')),
  StudioDestination(icon: Icon(LucideIcons.mic), label: Text('Record')),
  StudioDestination(
    icon: Icon(LucideIcons.slidersHorizontal),
    label: Text('Settings'),
  ),
];

/// The faceplate bar, tabs, the key-bank bar, the rail and the side panel.
Widget kitNavigationDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Navigation',
  sections: [
    KitSection(
      title: 'Tabs',
      note: 'Engraved legends; the chosen one lit, a bar of light sliding under it.',
      children: [
        kitState<int>(
          0,
          (context, i, set) => StudioTabBar(
            tabs: const [Text('Notes'), Text('Chapters'), Text('Transcript')],
            selectedIndex: i,
            onChanged: set,
          ),
        ),
      ],
    ),
    KitSection(
      title: 'Key bank',
      note: 'A phone\'s places: latching keys in a recess, the chosen one in with its lamp lit.',
      children: [
        kitState<int>(
          1,
          (context, i, set) => StudioNavigationBar(
            destinations: _places,
            selectedIndex: i,
            onDestinationSelected: set,
          ),
        ),
      ],
    ),
    KitSection(
      title: 'Rail and side panel',
      note: 'From 600 px a vertical bank; from 1024 a column of keys in a recess, the chosen one latched in and lit.',
      children: [
        // Side by side where both fit; on a phone the panel stands under
        // the rail, whole (it is 248 px wide).
        kitState<int>(
          0,
          (context, i, set) => LayoutBuilder(
            builder: (context, box) {
              final rail = StudioNavigationRail(
                destinations: _places,
                selectedIndex: i,
                onDestinationSelected: set,
              );
              final panel = StudioSideNavigation(
                destinations: _places,
                selectedIndex: i,
                onDestinationSelected: set,
                header: const Text('Roomtone'),
              );
              if (box.maxWidth >=
                  StudioNavigationRail.width +
                      StudioSpacing.regular +
                      StudioSideNavigation.width) {
                return SizedBox(
                  height: 340,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      rail,
                      const SizedBox(width: StudioSpacing.regular),
                      panel,
                    ],
                  ),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 340, child: rail),
                  const SizedBox(height: StudioSpacing.regular),
                  SizedBox(height: 340, child: panel),
                ],
              );
            },
          ),
        ),
      ],
    ),
    KitSection(
      title: 'Breadcrumb',
      note: 'Where you are, as legends parted by small wedges.',
      children: [
        Builder(
          builder: (context) => StudioBreadcrumb(
            crumbs: [
              StudioCrumb(
                Text('Library'),
                onPressed: () => kitFeedback(context, 'Library'),
              ),
              StudioCrumb(
                Text('Night Desk'),
                onPressed: () => kitFeedback(context, 'Night Desk'),
              ),
              const StudioCrumb(Text('Episode 12')),
            ],
          ),
        ),
      ],
    ),
    KitSection(
      title: 'Pages and steps',
      note:
          'A readout between skip keys; lamps on an engraved line; page lamps.',
      children: [
        kitState<int>(
          3,
          (context, v, set) =>
              StudioPagination(page: v, pageCount: 12, onChanged: set),
        ),
        const StudioStepProgress(
          steps: [
            Text('Record'),
            Text('Edit'),
            Text('Master'),
            Text('Publish'),
          ],
          currentStep: 1,
        ),
        kitState<int>(
          1,
          (context, v, set) =>
              StudioPageDots(count: 4, index: v, onChanged: set),
        ),
      ],
    ),
    const KitSection(
      title: 'On this page',
      note:
          'The headings of a long page, with a lamp for the one that is read.',
      children: [_Contents()],
    ),
    KitSection(
      title: 'Menu bar',
      note: 'Legends along a strip; each opens its list under glass.',
      children: [
        Builder(
          builder: (context) => StudioMenuBar(
            menus: [
              StudioMenuBarMenu(Text('Episode'), [
                StudioMenuItem(
                  label: Text('New'),
                  shortcut: 'Ctrl N',
                  onPressed: () => kitFeedback(context, 'New episode'),
                ),
                StudioMenuItem(
                  label: Text('Import…'),
                  onPressed: () => kitFeedback(context, 'Import'),
                ),
              ]),
              StudioMenuBarMenu(Text('Edit'), [
                StudioMenuItem(
                  label: Text('Undo'),
                  shortcut: 'Ctrl Z',
                  onPressed: () => kitFeedback(context, 'Undone'),
                ),
              ]),
              StudioMenuBarMenu(Text('View'), [
                StudioMenuItem(
                  label: Text('Show levels'),
                  onPressed: () => kitFeedback(context, 'Levels'),
                ),
              ]),
            ],
          ),
        ),
      ],
    ),
  ],
);

const _guide = [
  (
    'Set the level',
    'Talk as loud as you will later. The needle may touch the red, no more.',
  ),
  (
    'Record a minute of the room',
    'Nobody talks and nobody moves. You will need it when you cut.',
  ),
  (
    'Mark as you go',
    'One press when something goes wrong. That saves an hour of listening.',
  ),
  ('Keep two copies', 'One on the machine, one in another house.'),
];

/// The headings of a long page, and which of them is read.
class _Contents extends StatelessWidget {
  const _Contents();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 300,
    child: StudioContents(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            for (final (title, text) in _guide) ...[
              StudioSectionHeader(Text(title)),
              Text(text),
              const SizedBox(height: 40),
            ],
          ],
        ),
      ),
    ),
  );
}
