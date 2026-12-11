/// What a window lists: rows that press whole, facts on leaders and figures across.
library;

import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

Widget kitRowsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Rows, facts and figures',
  sections: [
    kitSection('A list of rows', children: [kitSpecimenList()]),
    kitSection('An action row', children: [kitSpecimenActionRow()]),
    kitSection('A task', children: [kitSpecimenTaskRow()]),
    kitSection('Facts', children: [kitSpecimenFacts()]),
    kitSection('Stats', children: [kitSpecimenStats()]),
    kitSection('A dashboard figure', children: [kitSpecimenStatTile()]),
    kitSection('Messages', children: [kitSpecimenMessages()]),
    kitSection('Readings', children: [kitSpecimenReadings()]),
    kitSection('Measures', children: [kitSpecimenMeasures()]),
  ],
);

Widget kitSpecimenList() => const RetroDesktopWell(
  child: RetroDesktopList(
    share: true,
    children: [
      RetroDesktopListTile(
        title: Text('A row'),
        subtitle: Text('A line under it'),
        trailing: _Count('8'),
      ),
      RetroDesktopListTile(
        title: Text('Another row'),
        subtitle: Text('A line under it'),
        trailing: _Count('10'),
        selected: true,
      ),
    ],
  ),
);

/// A row's count at its end: the trailing size, the meta grey, under the
/// title's weight. Built in the row, so a chosen row's palette reaches it.
class _Count extends StatelessWidget {
  const _Count(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return Text(
      text,
      style: t.textTheme.meta.copyWith(color: t.colors.textSecondary),
      maxLines: 1,
      softWrap: false,
    );
  }
}

Widget kitSpecimenActionRow() => kitAction(
  'Reminder sent',
  (press) => RetroDesktopWell(
    child: RetroDesktopListTile(
      title: Text('A signature from the second'),
      subtitle: Text('Asked on Tuesday'),
      leading: const RetroDesktopMonogram('CD'),
      action: RetroDesktopButton(
        Text('Remind'),
        size: RetroDesktopButtonSize.small,
        onPressed: press,
      ),
    ),
  ),
);

Widget kitSpecimenTaskRow() => kitValue(
  <bool>[false, false, true],
  (values, change) => RetroDesktopWell(
    child: RetroDesktopList(
      share: true,
      children: [
        RetroDesktopTaskRow(
          title: Text('The first thing'),
          subtitle: Text('Today'),
          overdue: '1 day late',
          priority: 1,
          value: values[0],
          onChanged: (next) => change([...values]..[0] = next),
        ),
        RetroDesktopTaskRow(
          title: Text('The next thing'),
          subtitle: Text('Second folder'),
          time: Text('14:00'),
          bell: true,
          priority: 2,
          selected: true,
          value: values[1],
          onChanged: (next) => change([...values]..[1] = next),
        ),
        RetroDesktopTaskRow(
          title: Text('Done this morning'),
          subtitle: Text('Done 09:05'),
          priority: 3,
          value: values[2],
          onChanged: (next) => change([...values]..[2] = next),
        ),
      ],
    ),
  ),
);

Widget kitSpecimenFacts() => const KitColumn(
  gap: 12,
  children: [
    RetroDesktopDescriptionList([
      RetroDesktopFact('Folder', 'First folder'),
      RetroDesktopFact('Edited', 'Today 09:14', figures: true),
    ]),
    RetroDesktopDescriptionList([
      RetroDesktopFact('Wind', '24 km/h', icon: Icon(LucideIcons.wind)),
      RetroDesktopFact('Humidity', '81%', icon: Icon(LucideIcons.droplets)),
    ], leaders: true),
  ],
);

Widget kitSpecimenStats() => const RetroDesktopStats([
  ('Open', '18', null),
  ('Rain today', '6.4', 'mm'),
  ('Next up', '14:00', null),
]);

Widget kitSpecimenReadings() => const RetroDesktopReadings([
  ('High', '11°', null),
  ('Low', '4°', null),
  ('Rain', '6.4', 'mm'),
]);

Widget kitSpecimenMeasures() => const RetroDesktopMeasures([
  ('PM2.5', '6', 'µg/m³'),
  ('NO₂', '17', 'µg/m³'),
  ('O₃', '52', 'µg/m³'),
]);

/// A dashboard figure: its change against last month, and its week.
Widget kitSpecimenStatTile() => const RetroDesktopStat(
  label: 'Revenue',
  value: r'$12,400',
  delta: '12%',
  detail: 'vs last month',
  history: [3, 5, 4, 6, 5, 8],
  historySummary: 'rising over the week',
);

/// A short conversation: a run from Ana, then yours, read.
Widget kitSpecimenMessages() => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    RetroDesktopMessageBubble(
      text: 'Are we still on for six?',
      sender: 'Ana',
      position: RawChatRunPosition.first,
      time: DateTime(2026, 12, 10, 17, 2),
    ),
    RetroDesktopMessageBubble(
      text: 'I can bring the maps',
      sender: 'Ana',
      position: RawChatRunPosition.last,
      time: DateTime(2026, 12, 10, 17, 3),
    ),
    RetroDesktopMessageBubble(
      text: 'Yes, see you there',
      outgoing: true,
      status: RawChatStatus.read,
      time: DateTime(2026, 12, 10, 17, 5),
    ),
  ],
);
