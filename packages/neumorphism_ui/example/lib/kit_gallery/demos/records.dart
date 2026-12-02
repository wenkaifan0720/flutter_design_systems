/// Records a page reads: a timeline, terms and details, a meter, a page's status.
library;

import 'package:neumorphism_ui/neumorphism_ui.dart';

import '../kit.dart';

Widget kitRecordsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Timelines, terms, meters and status',
  sections: kitRecordsSections(),
);

List<Widget> kitRecordsSections() => [
  kitSection(
    'What happened, and what is next',
    children: [kitSpecimenTimeline()],
  ),
  kitSection(
    'Terms and their details',
    children: [kitSpecimenDescriptionList()],
  ),
  kitSection('A reading against its limits', children: [kitSpecimenMeter()]),
  kitSection('A page that is loading', children: [kitSpecimenStatusView()]),
];

Widget kitSpecimenTimeline() => const NeumorphicTimeline(
  semanticLabel: 'Tonight',
  stops: [
    NeumorphicTimelineStop(
      time: Text('19:45'),
      title: Text('Lamps dim'),
      body: Text('The hall goes first.'),
    ),
    NeumorphicTimelineStop(
      time: Text('22:30'),
      title: Text('Lights out'),
      state: NeumorphicStepStatus.live,
    ),
    NeumorphicTimelineStop(
      time: Text('06:45'),
      title: Text('Slow dawn'),
      state: NeumorphicStepStatus.next,
    ),
  ],
);

Widget kitSpecimenDescriptionList() => const NeumorphicDescriptionList([
  NeumorphicDescription(term: Text('Lights out'), details: Text('22:30')),
  NeumorphicDescription(term: Text('Lamps'), details: Text('2')),
  NeumorphicDescription(term: Text('Warmth'), details: Text('19 degrees')),
], semanticLabel: 'Tonight');

Widget kitSpecimenMeter() => const NeumorphicMeter(
  label: Text('Hot water'),
  value: 18,
  max: 24,
  high: 20,
  valueLabel: Text('18 of 24 litres'),
);

// It takes the height its words need, so a reader's larger text never runs out of it.
Widget kitSpecimenStatusView() => const NeumorphicStatusView.loading(
  title: Text('Finding the rooms'),
  message: Text('This takes a moment.'),
);
