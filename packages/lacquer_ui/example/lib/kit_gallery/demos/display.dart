/// Lacquer's display parts: disclosure, tables, a description list, a
/// timeline, avatars, a badge, a picture, skeletons, a meter, banners, status
/// views and dividers.
library;

import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The disclosure, tables and status page.
Widget kitDisplayDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Disclosure, tables and status',
  sections: [
    const KitSection(
      title: 'Disclosure',
      children: [
        LacquerDisclosureGroup(
          children: [
            LacquerDisclosure(
              title: Text('About this edition'),
              initiallyExpanded: true,
              child: Text('First published by the Hogarth Press in 1928.'),
            ),
            LacquerDisclosure(
              title: Text('Translations'),
              subtitle: Text('Eleven languages'),
              child: Text('French, German, Italian, Japanese and seven more.'),
            ),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Table and description list',
      children: [
        LacquerTable(
          columns: [
            LacquerTableColumn(Text('Book'), flex: 2),
            LacquerTableColumn(Text('Author'), flex: 2),
            LacquerTableColumn(Text('Pages'), numeric: true),
          ],
          rows: [
            [Text('Orlando'), Text('Virginia Woolf'), Text('333')],
            [Text('Beloved'), Text('Toni Morrison'), Text('324')],
            [Text('Persuasion'), Text('Jane Austen'), Text('249')],
          ],
        ),
        LacquerDescriptionList(
          entries: [
            LacquerDescription(Text('Author'), Text('Virginia Woolf')),
            LacquerDescription(Text('Published'), Text('1928')),
            LacquerDescription(Text('Shelf'), Text('Reading')),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Timeline',
      children: [
        LacquerTimeline(
          entries: [
            LacquerTimelineEntry(title: Text('Started'), time: Text('Nov 2')),
            LacquerTimelineEntry(
              title: Text('Half way'),
              time: Text('Nov 14'),
              body: Text('The great frost.'),
            ),
            LacquerTimelineEntry(title: Text('Finished'), done: false),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'People and counts',
      children: [
        const KitRow(
          children: [
            LacquerAvatar(name: 'Virginia Woolf'),
            LacquerAvatar(name: 'Toni Morrison', size: 48),
            LacquerAvatarGroup(
              max: 3,
              avatars: [
                LacquerAvatar(name: 'Jane Austen'),
                LacquerAvatar(name: 'James Baldwin'),
                LacquerAvatar(name: 'Toni Morrison'),
                LacquerAvatar(name: 'Virginia Woolf'),
                LacquerAvatar(name: 'Zadie Smith'),
              ],
            ),
          ],
        ),
        KitRow(
          children: [
            LacquerBadge(
              count: 3,
              semanticLabel: '3 new notes',
              child: LacquerIconButton(
                icon: const Icon(LucideIcons.bell),
                semanticLabel: 'Notes',
                onPressed: () {},
              ),
            ),
            const LacquerBadge(count: 120),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Picture and skeleton',
      children: [
        SizedBox(
          width: 220,
          child: LacquerMedia(
            image: null,
            semanticLabel: 'The cover of Orlando',
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LacquerSkeleton(width: 240),
            SizedBox(height: LacquerSpacing.small),
            LacquerSkeleton(width: 180),
            SizedBox(height: LacquerSpacing.small),
            LacquerSkeleton(width: 120, height: 12),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Meter',
      maxWidth: 400,
      children: [
        LacquerMeter(value: 0.62, label: Text('Shelf space')),
        LacquerMeter(
          value: 0.92,
          high: 0.85,
          label: Text('Storage'),
          valueText: '92%',
        ),
      ],
    ),
    KitSection(
      title: 'Banners',
      children: [
        const LacquerBanner(
          title: Text('New in this edition'),
          message: Text('Notes now follow the page you are on.'),
        ),
        const LacquerBanner(title: Text('Synced'), tone: LacquerTone.success),
        const LacquerBanner(
          title: Text('Sync paused'),
          message: Text('Your notes save here until you are online.'),
          tone: LacquerTone.warning,
        ),
        LacquerBanner(
          title: Text("Couldn't sync"),
          tone: LacquerTone.danger,
          actions: [
            LacquerButton(onPressed: () {}, child: const Text('Try again')),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Status views',
      children: [
        LacquerStatusView(
          status: LacquerStatus.empty,
          title: Text('No books yet'),
          message: Text('Add the first one to start a shelf.'),
          actions: [
            LacquerButton.primary(
              onPressed: () {},
              child: const Text('Add book'),
            ),
          ],
        ),
        const LacquerStatusView(
          status: LacquerStatus.loading,
          title: Text('Opening the library'),
        ),
        const LacquerStatusView(
          status: LacquerStatus.success,
          title: Text('Moved to Finished'),
        ),
        LacquerStatusView(
          status: LacquerStatus.error,
          title: Text("Couldn't sync"),
          message: Text('Check the connection and try again.'),
          actions: [
            LacquerButton(onPressed: () {}, child: const Text('Try again')),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Dividers',
      children: [
        LacquerDivider(),
        LacquerDivider(ornament: true),
        SizedBox(
          height: 40,
          child: Row(
            children: [
              Text('Pages'),
              SizedBox(width: LacquerSpacing.medium),
              LacquerDivider(axis: Axis.vertical),
              SizedBox(width: LacquerSpacing.medium),
              Text('Minutes'),
            ],
          ),
        ),
      ],
    ),
  ],
);
