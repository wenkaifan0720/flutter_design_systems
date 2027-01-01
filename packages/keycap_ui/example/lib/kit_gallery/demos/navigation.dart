import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The places, by width: a row at a phone's foot, a rail, a side column.
Widget kitNavigationDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Navigation',
  sections: [
    const _Bars(),
    const _Contents(),
    ...kitSpecimens(const [
      'Breadcrumb',
      'Pagination',
      'StepProgress',
      'PageDots',
      'MenuBar',
      'Command',
    ]),
  ],
);

const _places = [
  KeycapDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
  KeycapDestination(icon: Icon(LucideIcons.notebookText), label: Text('Notes')),
  KeycapDestination(icon: Icon(LucideIcons.folder), label: Text('Folders')),
  KeycapDestination(icon: Icon(LucideIcons.settings), label: Text('Settings')),
];

class _Bars extends StatefulWidget {
  const _Bars();

  @override
  State<_Bars> createState() => _BarsState();
}

class _BarsState extends State<_Bars> {
  int _at = 1;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KitSection(
        title: 'Top bar',
        well: false,
        children: [
          KeycapAppBar(
            title: Text('Garden'),
            onBack: () {},
            actions: [
              KeycapIconButton(
                icon: const Icon(LucideIcons.share2),
                semanticLabel: 'Share',
                onPressed: () {},
                style: const KeycapStyle(
                  minimumSize: WidgetStatePropertyAll(
                    Size.square(KeycapAppBar.keySide),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: KeycapSpacing.extraLarge),
      KitSection(
        title: 'Places at a phone\'s foot',
        note: 'The current place a modifier key latched under its legend.',
        well: false,
        children: [
          MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: KeycapNavigationBar(
              destinations: _places,
              selectedIndex: _at,
              onDestinationSelected: (i) => setState(() => _at = i),
            ),
          ),
        ],
      ),
      const SizedBox(height: KeycapSpacing.extraLarge),
      KitSection(
        title: 'Rail and side column',
        well: false,
        children: [
          SizedBox(
            height: 340,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  removeBottom: true,
                  child: KeycapNavigationRail(
                    destinations: _places,
                    selectedIndex: _at,
                    onDestinationSelected: (i) => setState(() => _at = i),
                  ),
                ),
                const SizedBox(width: KeycapSpacing.large),
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    removeBottom: true,
                    child: KeycapSideNavigation(
                      destinations: _places,
                      selectedIndex: _at,
                      onDestinationSelected: (i) => setState(() => _at = i),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );
}

const _guide = [
  (
    'Write',
    'Start anywhere; a note needs no title. It is saved while you type.',
  ),
  (
    'Find it again',
    'Search looks at every word of every note, and at the folders too.',
  ),
  (
    'Folders',
    'A note can lie in one folder only. Use a tag for what belongs to several.',
  ),
  (
    'Keys',
    'Every command has a shortcut. Hold the command key to see them all.',
  ),
];

/// The headings of a long page, and which of them is read.
class _Contents extends StatelessWidget {
  const _Contents();

  @override
  Widget build(BuildContext context) {
    final t = KeycapTheme.of(context).textTheme;
    return KitSection(
      title: 'On this page',
      well: false,
      children: [
        SizedBox(
          height: 300,
          child: KeycapContents(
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
