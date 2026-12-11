// Cards and rows: the cut card, a hero card with hazard stripes, the label
// tab over a section, rows over a rule, tags with their marks, and corners
// cut one by one.
import 'package:ui_core/ui_core.dart';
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
            indexLabel: Text('No.'),
            titleLabel: Text('Title'),
            trailingLabel: Text('Status'),
          ),
          children: [
            CyberdeckListTile(
              index: Text('01'),
              title: const Text('The Left Hand of Darkness'),
              subtitle: const Text('Ursula K. Le Guin'),
              trailing: const CyberdeckTag(
                label: Text('Reading'),
                tone: CyberdeckTagTone.info,
              ),
              onTap: () {},
            ),
            CyberdeckListTile(
              index: Text('02'),
              title: const Text('Piranesi'),
              subtitle: const Text('Susanna Clarke'),
              selected: true,
              trailing: const Text('304 PP'),
              onTap: () {},
            ),
            CyberdeckListTile(
              index: Text('03'),
              title: const Text('Middlemarch'),
              subtitle: const Text('George Eliot'),
              trailing: const CyberdeckTag(label: Text('To read')),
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
            CyberdeckTag(label: Text('To read')),
            CyberdeckTag(label: Text('Reading'), tone: CyberdeckTagTone.info),
            CyberdeckTag(
              label: Text('Finished'),
              tone: CyberdeckTagTone.success,
            ),
            CyberdeckTag(
              label: Text('Due Fri'),
              tone: CyberdeckTagTone.warning,
            ),
            CyberdeckTag(label: Text('Overdue'), tone: CyberdeckTagTone.danger),
            CyberdeckTag(label: Text('New'), tone: CyberdeckTagTone.fill),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Accordion',
      note:
          'One cut panel, a rule between sections; one open at a time. It '
          'switches open, it does not slide.',
      children: [
        CyberdeckAccordion<String>(
          multiple: false,
          initiallyExpanded: {'meta'},
          children: [
            CyberdeckDisclosure(
              value: 'meta',
              title: Text('Metadata'),
              child: Text('ISBN 978-0-441-47812-5, 271 pages.'),
            ),
            CyberdeckDisclosure(
              value: 'loans',
              title: Text('Loans'),
              child: Text('Two out, one due Friday.'),
            ),
            CyberdeckDisclosure(
              value: 'notes',
              title: Text('Notes'),
              child: Text('Read again in winter.'),
            ),
          ],
        ),
      ],
    ),
  ],
);
