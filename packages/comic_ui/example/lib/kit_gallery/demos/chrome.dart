/// The screen and its bars, the picture and the states a page can be in.
library;

import 'package:comic_ui/comic_ui.dart';

import '../kit.dart';
import 'controls.dart' show kitSpecimenButton;
// The demo art is the example's; a test or page that draws it reads it from there.
// ignore: avoid_relative_lib_imports
import '../../demo_art.dart';

Widget kitChromeDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Screen, bars and pictures',
  sections: [
    kitSection('The top bar', children: [kitSpecimenTopBar()]),
    kitSection('The app\'s frame', children: [kitSpecimenAppShell()]),
    kitSection('The tab bar', children: [kitSpecimenTabBar()]),
    kitSection('On this page', children: [kitSpecimenContents()]),
    kitSection('The name', children: [kitSpecimenLogo()]),
    kitSection('A group', children: [kitSpecimenGroupChip()]),
    kitSection('A picture, in its fallback', children: [kitSpecimenPhoto()]),
    kitSection('A picture card', children: [kitSpecimenPictureCard()]),
    kitSection('Loading', children: [kitSpecimenLoadingState()]),
    kitSection('An error', children: [kitSpecimenErrorState()]),
    kitSection('The plain button', children: [kitSpecimenButton()]),
  ],
);

Widget kitSpecimenTopBar() => Builder(
  builder: (context) => ComicAppBar(title: Text(kitSay(context, 'A page'))),
);

Widget kitSpecimenTabBar() => kitState(
  0,
  (context, value, change) => ComicNavigationBar(
    destinations: kitTabs(context),
    selectedIndex: value,
    onDestinationSelected: change,
  ),
);

Widget kitSpecimenAppShell() => kitState(
  0,
  // As a phone shows it: the shell picks its places by its own width, and a column this narrow gets the tab bar.
  (context, value, change) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: SizedBox(
      width: 390,
      height: 360,
      child: ComicAppShell(
        brand: kitSay(context, 'Huzzah!'),
        destinations: kitTabs(context),
        selectedIndex: value,
        onDestinationSelected: change,
        action: ComicAppAction(
          icon: Icon(ComicGlyphs.plus),
          label: kitSay(context, 'New'),
          onPressed: () => kitFeedback(context, kitSay(context, 'New')),
        ),
        body: ComicScaffold(
          topBar: ComicAppBar(title: Text(kitTabs(context)[value].label)),
          body: ComicPanel(
            caption: Text(kitSay(context, 'A panel')),
            child: ComicKvRow(
              Text(kitSay(context, 'A label')),
              Text(kitSay(context, 'A value')),
              isFirst: true,
            ),
          ),
        ),
      ),
    ),
  ),
);

Widget kitSpecimenLogo() =>
    Builder(builder: (context) => ComicLogo(kitSay(context, 'Huzzah!')));

Widget kitSpecimenGroupChip() => Builder(
  builder: (context) => ComicGroupChip(
    kitSay(context, 'Our six'),
    people: const [
      ComicPerson(initials: 'AB', size: 26),
      ComicPerson(initials: 'CD', size: 26, fillIndex: 1),
    ],
    onPressed: () =>
        kitFeedback(context, kitSay(context, 'Our six, all of them.')),
  ),
);

Widget kitSpecimenPhoto() =>
    const ComicMedia(aspect: 16 / 9, semanticLabel: 'A picture');

Widget kitSpecimenPictureCard() => Builder(
  builder: (context) => ComicRow(
    spans: [6, 6],
    children: [
      ComicPictureCard(
        placeholder: ComicArtBand(leading: ComicMark(ComicMarks.mug)),
        title: Text(kitSay(context, 'A piece')),
        subtitle: Text(kitSay(context, 'A kind')),
        figure: Text('42'),
      ),
      ComicPictureCard(
        placeholder: ComicArtBand(
          background: 4,
          leading: ComicMark(ComicMarks.peak),
        ),
        title: Text(kitSay(context, 'Another')),
        subtitle: Text(kitSay(context, 'A kind')),
        figure: Text('38'),
      ),
    ],
  ),
);

Widget kitSpecimenLoadingState() =>
    const SizedBox(height: 140, child: ComicLoadingState());

Widget kitSpecimenErrorState() => Builder(
  builder: (context) => Builder(
    builder: (context) => ComicErrorState(
      title: Text(kitSay(context, 'That did not load')),
      message: Text(kitSay(context, 'Check the line and try again.')),
      onRetry: () => kitFeedback(context, kitSay(context, 'Trying again.')),
    ),
  ),
);

Widget kitSpecimenScreen() => Builder(
  builder: (context) => ComicScaffold(
    topBar: ComicAppBar(title: Text('A page')),
    body: ComicSections(
      children: [
        ComicPanel(
          caption: Text(kitSay(context, 'A panel')),
          child: ComicKvRow(
            Text(kitSay(context, 'A label')),
            Text(kitSay(context, 'A value')),
            isFirst: true,
          ),
        ),
      ],
    ),
  ),
);

const _guide = [
  (
    'The city',
    'It has nine bridges and one of them is not on any map. This is where it starts.',
  ),
  ('The courier', 'She is never late. Today she is, and nobody knows why.'),
  ('The letter', 'It is addressed to somebody who will be born next year.'),
  ('The ninth bridge', 'Four pages without a word. Look at the water.'),
];

/// The headings of a long page, and which of them is read.
Widget kitSpecimenContents() => Builder(
  builder: (context) {
    final t = context.comicTheme.type;
    return SizedBox(
      height: 300,
      child: ComicContents(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              for (final (title, text) in _guide) ...[
                RawContentsHeading(
                  label: kitSay(context, title),
                  child: Text(kitSay(context, title), style: t.title),
                ),
                Text(kitSay(context, text), style: t.body),
                const SizedBox(height: 40),
              ],
            ],
          ),
        ),
      ),
    );
  },
);
