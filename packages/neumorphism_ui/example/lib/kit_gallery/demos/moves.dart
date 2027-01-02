/// Places within a page and progress through a sequence.
library;

import 'package:neumorphism_ui/neumorphism_ui.dart';

import '../kit.dart';

Widget kitMovesDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Views and sequences',
  sections: [
    kitSection('View tabs', children: [kitSpecimenViewTabs()]),
    kitSection('Pages', children: [kitSpecimenPageDots()]),
    kitSection('Steps', children: [kitSpecimenStepProgress()]),
    kitSection('Pages of a list', children: [kitSpecimenPagination()]),
    kitSection('Where this is', children: [kitSpecimenBreadcrumbs()]),
    kitSection('On this page', children: [const KitSpecimenContents()]),
    kitSection('A strip of cards', children: [kitSpecimenCarousel()]),
  ],
);

Widget kitSpecimenViewTabs() {
  var selected = 0;
  return StatefulBuilder(
    builder: (context, setState) => NeumorphicTabBar(
      tabs: const [Text('Overview'), Text('Activity'), Text('Details')],
      selectedIndex: selected,
      onChanged: (v) => setState(() => selected = v),
    ),
  );
}

Widget kitSpecimenPageDots() {
  var selected = 1;
  return StatefulBuilder(
    builder: (context, setState) => NeumorphicPageDots(
      count: 4,
      selectedIndex: selected,
      semanticLabel: 'Introduction',
      onChanged: (v) => setState(() => selected = v),
    ),
  );
}

Widget kitSpecimenStepProgress() => const NeumorphicStepProgress(
  count: 4,
  currentStep: 1,
  name: Text('Choose a space'),
  phase: Text('Personalize your place'),
);

Widget kitSpecimenPagination() {
  var page = 4;
  return StatefulBuilder(
    builder: (context, setState) => NeumorphicPagination(
      count: 12,
      page: page,
      onChanged: (v) => setState(() => page = v),
    ),
  );
}

Widget kitSpecimenBreadcrumbs() => NeumorphicBreadcrumb(
  crumbs: [
    NeumorphicCrumb(label: Text('Home'), onPressed: () {}),
    NeumorphicCrumb(label: Text('Rooms'), onPressed: () {}),
    const NeumorphicCrumb(label: Text('Kitchen')),
  ],
);

Widget kitSpecimenCarousel() => NeumorphicCarouselView(
  semanticLabel: 'Rooms',
  height: 150,
  // The middle room first: a neighbour shows on each side and both steps are live.
  initialPage: 1,
  children: [
    kitSlide('Kitchen', '21.5° · lights on'),
    kitSlide('Hall', '19.0° · quiet'),
    kitSlide('Study', '20.5° · fan low'),
  ],
);

/// A carousel's slide: a card of the one wall, a title and a line. Tinted each with its own hue, the slides read as
/// slabs of other materials laid on the wall (muddy in dark mode).
Widget kitSlide(String title, String line) =>
    NeumorphicCard(title: Text(title), children: [Text(line)]);

const _guide = [
  (
    'Before you begin',
    'Switch the room off at the fuse box and wait until the lamps are cold.',
  ),
  (
    'Take the old switch out',
    'Two screws hold it. Note which wire sits where, or take a picture of it.',
  ),
  (
    'Put the new one in',
    'The brown wire goes to the clamp with the arrow. Press the frame on until it clicks.',
  ),
  (
    'Find it in the app',
    'Hold its key for five seconds. It blinks twice and is in the list.',
  ),
];

/// The headings of a long page, and which of them is read.
class KitSpecimenContents extends StatelessWidget {
  const KitSpecimenContents({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 300,
    child: NeumorphicContents(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            for (final (title, text) in _guide) ...[
              NeumorphicSectionHeader(title: Text(title)),
              Text(text),
              const SizedBox(height: 40),
            ],
          ],
        ),
      ),
    ),
  );
}
