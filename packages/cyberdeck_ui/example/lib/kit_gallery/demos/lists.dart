// Cards and rows: the cut card, a hero card with hazard stripes, the label
// tab over a section, rows over a rule, tags with their marks, and corners
// cut one by one.
import 'package:material_ui/material_ui.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import '../kit.dart';

/// The cards and rows page.
Widget kitListsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Cards and rows',
  sections: [
    KitSection(
      title: 'Cards',
      children: [
        const CyberdeckCard(
          hero: true,
          child: Text('Reading goal 2026: 17 of 24 books'),
        ),
        CyberdeckCard(
          onTap: () {},
          semanticLabel: 'Piranesi',
          child: const Text('Piranesi, by Susanna Clarke'),
        ),
        const CyberdeckCard(
          style: CyberdeckStyle(
            corners: WidgetStatePropertyAll(
              RawCorners(
                topStart: RawCorner.extraLarge,
                topEnd: RawCorner.extraLarge,
                bottomStart: RawCorner.none,
                bottomEnd: RawCorner.none,
              ),
            ),
          ),
          child: Text('Top corners extra large, bottom corners square.'),
        ),
      ],
    ),
    KitSection(
      title: 'Rows',
      gap: 0,
      children: [
        CyberdeckDataFrame(
          header: const CyberdeckListHeader(
            indexLabel: 'No.',
            titleLabel: 'Title',
            trailingLabel: 'Status',
          ),
          children: [
            CyberdeckListTile(
              index: '01',
              title: const Text('The Left Hand of Darkness'),
              subtitle: const Text('Ursula K. Le Guin'),
              trailing: const CyberdeckTag(
                label: 'Reading',
                tone: CyberdeckTagTone.info,
              ),
              onTap: () {},
            ),
            CyberdeckListTile(
              index: '02',
              title: const Text('Piranesi'),
              subtitle: const Text('Susanna Clarke'),
              selected: true,
              trailing: const Text('304 PP'),
              onTap: () {},
            ),
            CyberdeckListTile(
              index: '03',
              title: const Text('Middlemarch'),
              subtitle: const Text('George Eliot'),
              trailing: const CyberdeckTag(label: 'To read'),
              showRule: false,
              onTap: () {},
            ),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Tags',
      children: [
        KitRow(
          children: [
            CyberdeckTag(label: 'To read'),
            CyberdeckTag(label: 'Reading', tone: CyberdeckTagTone.info),
            CyberdeckTag(label: 'Finished', tone: CyberdeckTagTone.success),
            CyberdeckTag(label: 'Due Fri', tone: CyberdeckTagTone.warning),
            CyberdeckTag(label: 'Overdue', tone: CyberdeckTagTone.danger),
            CyberdeckTag(label: 'New', tone: CyberdeckTagTone.fill),
          ],
        ),
      ],
    ),
  ],
);
