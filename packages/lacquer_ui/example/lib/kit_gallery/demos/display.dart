/// Lacquer's display parts: disclosure, tables, a description list, a
/// timeline, avatars, a badge, a picture, skeletons, a meter, banners, status
/// views and dividers.
library;

import 'package:material_ui/material_ui.dart';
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
              title: 'About this edition',
              initiallyExpanded: true,
              child: Text('First published by the Hogarth Press in 1928.'),
            ),
            LacquerDisclosure(
              title: 'Translations',
              subtitle: 'Eleven languages',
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
            LacquerTableColumn('Book', flex: 2),
            LacquerTableColumn('Author', flex: 2),
            LacquerTableColumn('Pages', numeric: true),
          ],
          rows: [
            ['Orlando', 'Virginia Woolf', '333'],
            ['Beloved', 'Toni Morrison', '324'],
            ['Persuasion', 'Jane Austen', '249'],
          ],
        ),
        LacquerDescriptionList(
          entries: [
            LacquerDescription('Author', 'Virginia Woolf'),
            LacquerDescription('Published', '1928'),
            LacquerDescription('Shelf', 'Reading'),
          ],
        ),
      ],
    ),
    const KitSection(
      title: 'Timeline',
      children: [
        LacquerTimeline(
          entries: [
            LacquerTimelineEntry(title: 'Started', time: 'Nov 2'),
            LacquerTimelineEntry(
              title: 'Half way',
              time: 'Nov 14',
              body: 'The great frost.',
            ),
            LacquerTimelineEntry(title: 'Finished', done: false),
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
        LacquerMeter(value: 0.62, label: 'Shelf space'),
        LacquerMeter(
          value: 0.92,
          high: 0.85,
          label: 'Storage',
          valueText: '92%',
        ),
      ],
    ),
    KitSection(
      title: 'Banners',
      children: [
        const LacquerBanner(
          title: 'New in this edition',
          message: 'Notes now follow the page you are on.',
        ),
        const LacquerBanner(title: 'Synced', tone: LacquerBannerTone.success),
        const LacquerBanner(
          title: 'Sync paused',
          message: 'Your notes save here until you are online.',
          tone: LacquerBannerTone.warning,
        ),
        LacquerBanner(
          title: "Couldn't sync",
          tone: LacquerBannerTone.danger,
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
          title: 'No books yet',
          message: 'Add the first one to start a shelf.',
          actions: [
            LacquerButton.primary(
              onPressed: () {},
              child: const Text('Add book'),
            ),
          ],
        ),
        const LacquerStatusView(
          status: LacquerStatus.loading,
          title: 'Opening the library',
        ),
        const LacquerStatusView(
          status: LacquerStatus.success,
          title: 'Moved to Finished',
        ),
        LacquerStatusView(
          status: LacquerStatus.error,
          title: "Couldn't sync",
          message: 'Check the connection and try again.',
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
