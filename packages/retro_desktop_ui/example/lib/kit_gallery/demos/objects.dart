/// What an active window opens on: an object or a big figure, with what it means.
library;

import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import '../kit.dart';
import 'papers_words.dart';

Widget kitObjectsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Objects and heroes',
  sections: [
    kitSection('A day tile', children: [kitSpecimenDayTile()]),
    kitSection('A big figure', children: [kitSpecimenBigFigure()]),
    kitSection('A hero', children: [kitSpecimenHero()]),
    kitSection('A figure hero', children: [kitSpecimenFigureHero()]),
    kitSection('A reading head', children: [kitSpecimenReadingHead()]),
    kitSection('Nothing here yet', children: [kitSpecimenEmpty()]),
  ],
);

Widget kitSpecimenDayTile() => const RetroDesktopDayTile(
  month: Text('MAR'),
  year: '2026',
  day: '14',
  weekday: Text('Saturday'),
);

Widget kitSpecimenBigFigure() =>
    const RetroDesktopBigFigure('8', unit: Text('°'));

Widget kitSpecimenHero() => Builder(
  builder: (context) => RetroDesktopHeroHeader(
    object: const RetroDesktopDayTile(
      month: Text('MAR'),
      year: '2026',
      day: '14',
      weekday: Text('Saturday'),
    ),
    eyebrow: Text('Good morning'),
    title: Text('3 left today'),
    progress: .4,
    progressLabel: context.say('2 of 5 done'),
    flag: '1 overdue',
    flagNote: 'since Thursday',
    stats: const [
      ('Open', '18', null),
      ('This week', '4', null),
      ('Next up', '14:00', null),
    ],
  ),
);

Widget kitSpecimenFigureHero() => const RetroDesktopFigureHero(
  value: '8',
  unit: Text('°'),
  title: Text('Showers'),
  subtitle: Text('Clearing by 14:00'),
  reads: [('High', '11°', null), ('Low', '4°', null), ('Rain', '6.4', 'mm')],
  summary: 'Showers ease by midday, dry until evening, then rain again.',
);

Widget kitSpecimenReadingHead() => const RetroDesktopReadingHead(
  value: '28',
  title: Text('Good'),
  subtitle: Text('Nothing to mention today.'),
);

Widget kitSpecimenEmpty() => const RetroDesktopEmpty(
  title: Text('Nothing here yet'),
  body: Text('It will show up here when the first one comes in.'),
);
