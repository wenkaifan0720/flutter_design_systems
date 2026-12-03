import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// Avatars, badges, description lists, meters, the timeline, loading
/// states and the banner.
Widget kitDisplayDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Avatars, meters and status',
  sections: const [_People(), _Facts(), _Loading(), _Banner()],
);

class _People extends StatelessWidget {
  const _People();

  @override
  Widget build(BuildContext context) => const KitSection(
    title: 'Avatars and badges',
    children: [
      KitRow(
        children: [
          CarbonAvatar(name: 'Mira Okafor'),
          CarbonAvatarGroup(
            avatars: [
              CarbonAvatar(name: 'Ada Lovelace'),
              CarbonAvatar(name: 'Grace Hopper'),
              CarbonAvatar(name: 'Jonah Reyes'),
              CarbonAvatar(name: 'Lin Wei'),
              CarbonAvatar(name: 'Sam Ortiz'),
            ],
            max: 3,
          ),
          CarbonBadge(
            count: 3,
            semanticLabel: '3 new notes',
            child: CarbonIcon(CarbonIcons.notification),
          ),
        ],
      ),
    ],
  );
}

class _Facts extends StatelessWidget {
  const _Facts();

  @override
  Widget build(BuildContext context) => const KitSection(
    title: 'Description list, meter and timeline',
    children: [
      CarbonDescriptionList(
        entries: [
          CarbonDescription('Author', 'Mira Okafor'),
          CarbonDescription('Pages', '344'),
          CarbonDescription('Shelf', 'Fiction'),
        ],
      ),
      CarbonMeter(value: 0.62, label: Text('Shelf space')),
      CarbonTimeline(
        entries: [
          CarbonTimelineEntry(
            title: 'Started The Salt Orchard',
            time: 'Nov 2, 2026',
          ),
          CarbonTimelineEntry(
            title: 'Finished Paper Boats',
            time: 'Oct 28, 2026',
          ),
        ],
      ),
    ],
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const KitSection(
    title: 'Loading',
    note: "Carbon's skeleton placeholders and its loading spinner.",
    children: [
      CarbonSkeleton(width: 160),
      CarbonSkeleton(width: 240),
      KitRow(children: [CarbonSpinner()]),
    ],
  );
}

class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) => const KitSection(
    title: 'Banner',
    card: false,
    children: [
      CarbonBanner(
        title: Text('Sync is paused'),
        message: Text('Changes stay on this device.'),
        tone: CarbonTone.warning,
      ),
    ],
  );
}
