import 'package:appliance_ui/appliance_ui.dart';

import '../kit.dart';

/// Portholes, label plates, pictures in windows, an empty display, a
/// rating plate, a timeline.
Widget kitMediaDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Cards and media',
  sections: const [_Media()],
);

class _Media extends StatelessWidget {
  const _Media();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const KitSection(
        title: 'People and labels',
        note: 'Round portholes; label plates stuck to the panel.',
        children: [
          KitRow(
            children: [
              ApplianceAvatar(name: 'Ada Brook', size: 48),
              ApplianceAvatar(name: 'Sam Lee'),
              ApplianceAvatar(name: 'Kit', size: 28),
              ApplianceAvatarGroup(
                names: [
                  'Ada Brook',
                  'Sam Lee',
                  'Kit Ward',
                  'Jo Hart',
                  'Ravi Shah',
                ],
              ),
            ],
          ),
          KitRow(
            children: [
              ApplianceTag(Text('In stock'), tone: ApplianceTagTone.ready),
              ApplianceTag(Text('New'), tone: ApplianceTagTone.signal),
              ApplianceTag(Text('Last few'), tone: ApplianceTagTone.danger),
              ApplianceTag(Text('Discontinued')),
              ApplianceBadge(Text('3')),
            ],
          ),
        ],
      ),
      const SizedBox(height: ApplianceSpacing.extraLarge),
      const KitSection(
        title: 'Pictures',
        note: 'A picture behind a window; the window\'s floor until it comes.',
        children: [
          KitRow(
            children: [
              SizedBox(
                width: 220,
                child: ApplianceMedia(
                  semanticLabel: 'A cream kettle',
                  aspectRatio: 4 / 3,
                  placeholder: Icon(LucideIcons.cookingPot),
                ),
              ),
              SizedBox(
                width: 220,
                child: ApplianceMedia(
                  semanticLabel: 'A two-slice toaster',
                  aspectRatio: 4 / 3,
                  placeholder: Icon(LucideIcons.croissant),
                ),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: ApplianceSpacing.extraLarge),
      KitSection(
        title: 'Nothing yet',
        note: 'A dark display with only dashes lit.',
        plate: false,
        children: [
          ApplianceEmptyState(
            title: const Text('Your basket is empty'),
            message: const Text(
              'Things you add stand here until you check out.',
            ),
            action: ApplianceButton(
              onPressed: () {},
              child: const Text('Browse the shop'),
            ),
          ),
        ],
      ),
      const SizedBox(height: ApplianceSpacing.extraLarge),
      const KitSection(
        title: 'Rating plate and timeline',
        note: 'Terms over their values; lamps down a seam.',
        children: [
          ApplianceDescriptionList(
            items: [
              ('Capacity', '1.7 litres'),
              ('Power', '3 kW'),
              ('Warranty', 'Two years, parts and labour'),
            ],
          ),
          ApplianceTimeline(
            entries: [
              ApplianceTimelineEntry(
                title: Text('Ordered'),
                time: Text('Mon 09:40'),
              ),
              ApplianceTimelineEntry(
                title: Text('Packed'),
                detail: Text('At the Leith depot'),
                time: Text('Mon 14:05'),
              ),
              ApplianceTimelineEntry(
                title: Text('Out for delivery'),
                detail: Text('Due between 10:00 and 12:00'),
                time: Text('Tue 08:12'),
                state: ApplianceTimelineState.current,
              ),
              ApplianceTimelineEntry(
                title: Text('Delivered'),
                state: ApplianceTimelineState.upcoming,
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
