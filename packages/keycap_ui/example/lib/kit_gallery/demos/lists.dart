import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// Wells: groups of rows, cards.
Widget kitListsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Lists and cards',
  sections: [
    const _Groups(),
    const _Cards(),
    ...kitSpecimens(const [
      'Disclosure',
      'Table',
      'DataTable',
      'ScrollArea',
      'Resizable',
      'CarouselView',
      'ReorderableListView',
      'SwipeActions',
      'RefreshIndicator',
      'TreeView',
      'Timeline',
    ]),
  ],
);

class _Groups extends StatefulWidget {
  const _Groups();

  @override
  State<_Groups> createState() => _GroupsState();
}

class _GroupsState extends State<_Groups> {
  bool _pin = true;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KeycapListGroup(
        header: Text('Recent'),
        footer: Text('Notes you edited in the last week.'),
        children: [
          KeycapListTile(
            title: Text('Talk for the allotment society'),
            subtitle: Text('Start with the frost of 3 November'),
            trailingText: Text('10 min'),
            showChevron: false,
            onTap: () {},
          ),
          KeycapListTile(
            title: Text('Monday stand-up'),
            subtitle: Text('Search results ship behind the flag'),
            trailingText: Text('09:40'),
            selected: true,
            showChevron: false,
            onTap: () {},
          ),
          KeycapListTile(
            leading: const Icon(LucideIcons.folder),
            title: Text('Garden'),
            trailingText: Text('2'),
            onTap: () {},
          ),
          KeycapListTile(
            leading: const Icon(LucideIcons.fileType),
            title: Text('Export as'),
            value: Text('Markdown'),
            onTap: () {},
          ),
          KeycapSwitchListTile(
            leading: const Icon(LucideIcons.pin),
            title: Text('Pin to Home'),
            value: _pin,
            onChanged: (v) => setState(() => _pin = v),
          ),
          KeycapListTile(
            leading: const Icon(LucideIcons.trash2),
            title: Text('Empty Recently deleted'),
            isDestructiveAction: true,
            showChevron: false,
            onTap: () {},
          ),
          const KeycapListTile(
            title: Text('Disabled'),
            subtitle: Text('Not now'),
            enabled: false,
          ),
        ],
      ),
    ],
  );
}

class _Cards extends StatelessWidget {
  const _Cards();

  @override
  Widget build(BuildContext context) {
    final t = context.keycapTheme.textTheme;
    return KitSection(
      title: 'Cards',
      note:
          'A card is a well too: what is raised is pressed, what is sunk '
          'is read.',
      well: false,
      children: [
        KeycapCard(
          onTap: () {},
          semanticLabel: 'Roast squash soup',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Roast squash soup', style: t.heading),
              const SizedBox(height: KeycapSpacing.tight),
              Text(
                'One squash, two onions, a thumb of ginger.',
                style: t.secondary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
