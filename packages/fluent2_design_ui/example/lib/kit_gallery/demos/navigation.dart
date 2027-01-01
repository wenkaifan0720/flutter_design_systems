/// Ways through an app past its tab bar and nav pane: the rail on a wide
/// window, a list's pages, a setup's steps, a tour's dots, the desktop's
/// menu bar and the command box.
library;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import '../kit.dart';

Widget kitNavigationDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Rail, pages, steps & commands',
  sections: [
    kitSection('The app\'s shell', children: [kitSpecimenAppShell()]),
    kitSection(
      'The window\'s title bar',
      children: [kitSpecimenTitleBar(), kitSpecimenTitleBar(search: true)],
    ),
    kitSection('Navigation rail', children: [kitSpecimenNavigationRail()]),
    kitSection(
      'Nav pane beside the page',
      children: [
        kitSpecimenNavPaneBeside(),
        kitSpecimenNavPaneBeside(media: true),
      ],
    ),
    kitSection('Pages of results', children: [kitSpecimenPagination()]),
    kitSection('Steps', children: [kitSpecimenStepProgress()]),
    kitSection('Page dots', children: [kitSpecimenPageDots()]),
    kitSection('Contents of a page', children: [kitSpecimenContents()]),
  ],
);

/// The app's frame: the places in a tab bar on a phone, the rail from 640
/// and the pane from 1024, the page beside them.
Widget kitSpecimenAppShell() {
  var at = 0;
  return StatefulBuilder(
    builder: (context, set) => SizedBox(
      height: 360,
      child: Fluent2AppShell(
        header: const Text('Northwind'),
        destinations: kitTabs,
        selectedIndex: at,
        onDestinationSelected: (i) => set(() => at = i),
        // The page's main action: a floating button over the tab bar's page
        // on a phone, a button at the head of the rail or pane wider.
        action: Fluent2ShellAction(
          icon: const Fluent2Icon(Fluent2Icons.edit),
          label: 'New message',
          onPressed: (_) {},
        ),
        body: Fluent2Scaffold(
          topBar: Fluent2AppBar(title: Text(kitTabs[at].label)),
          body: const SizedBox(height: 120),
        ),
      ),
    ),
  );
}

/// The title bar of a window on Windows: with a name alone, or with [search]
/// and the account, for which a phone is too narrow.
Widget kitSpecimenTitleBar({bool search = false}) {
  var maximized = false;
  return StatefulBuilder(
    builder: (context, set) => LayoutBuilder(
      builder: (context, box) {
        final more = search && box.maxWidth >= 480;
        return Fluent2TitleBar(
          icon: const Fluent2Icon(Fluent2Icons.mail),
          title: const Text('Northwind'),
          onBack: search ? () {} : null,
          content: more ? Fluent2SearchBox(onChanged: (_) {}) : null,
          actions: [if (more) const Fluent2Avatar(name: 'Ada Lovelace')],
          onMove: () {},
          onMinimize: () {},
          onMaximize: () => set(() => maximized = !maximized),
          maximized: maximized,
          onClose: () {},
        );
      },
    ),
  );
}

Widget kitSpecimenNavigationRail() {
  var at = 1;
  return StatefulBuilder(
    builder: (context, set) => SizedBox(
      height: 320,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Fluent2NavigationRail(
            semanticLabel: 'Northwind',
            items: kitTabs,
            selectedIndex: at,
            onDestinationSelected: (i) => set(() => at = i),
          ),
          Expanded(
            child: Center(
              child: Builder(
                builder: (context) {
                  final t = context.fluent2Theme;
                  return Text(
                    kitTabs[at].label,
                    style: t.subtitle1.c(t.textPrimary),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The desktop's frame as the shell draws it: the nav pane at the start on
/// the ground and the page beside it on the content layer (folded to its
/// glyphs where the room is narrow). With [media], the pane of a media tab:
/// on the media ground, solid.
Widget kitSpecimenNavPaneBeside({bool media = false}) {
  var at = 0;
  return StatefulBuilder(
    builder: (context, set) => LayoutBuilder(
      builder: (context, box) {
        final pane = Fluent2NavigationDrawer(
          items: kitTabs,
          selectedIndex: at,
          onDestinationSelected: (i) => set(() => at = i),
          brand: Text('Northwind'),
          collapsed: box.maxWidth < 560,
          solid: media,
        );
        return SizedBox(
          height: 320,
          child: Fluent2Beside(
            pane: media ? Fluent2MediaBackground(child: pane) : pane,
            child: Center(
              child: Builder(
                builder: (context) {
                  final t = context.fluent2Theme;
                  return Text(
                    kitTabs[at].label,
                    style: t.subtitle1.c(t.textPrimary),
                  );
                },
              ),
            ),
          ),
        );
      },
    ),
  );
}

Widget kitSpecimenPagination() {
  var page = 3;
  return StatefulBuilder(
    builder: (context, set) => Fluent2Pagination(
      semanticLabel: 'Files',
      page: page,
      pages: 12,
      onChanged: (p) => set(() => page = p),
    ),
  );
}

Widget kitSpecimenStepProgress() => const Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: Fluent2Spacing.l,
  children: [
    Fluent2StepProgress(
      count: 4,
      currentStep: 1,
      name: 'Choose a plan',
      phase: Text('Setup'),
    ),
    Fluent2StepProgress(count: 4, currentStep: 3, name: 'Invite your team'),
  ],
);

Widget kitSpecimenPageDots() {
  var at = 1;
  return StatefulBuilder(
    builder: (context, set) => Fluent2PageDots(
      count: 4,
      selectedIndex: at,
      semanticLabel: 'Tour, page ${at + 1} of 4',
      onChanged: (i) => set(() => at = i),
    ),
  );
}

const _rules = [
  (
    'Opening hours',
    'From nine to seven, and on Saturdays to one. The box by the door takes '
        'books at night too.',
  ),
  (
    'Loans',
    'Eight books for four weeks. A film or a game is yours for one. You can '
        'keep a book for longer as long as nobody waits for it.',
  ),
  (
    'Late books',
    'We write two days before a book is due. After that it is ten cents a day, '
        'and never more than the price of the book.',
  ),
  (
    'Rooms',
    'The two rooms under the roof are free for groups of up to eight. Ask at '
        'the desk, or book one from your account.',
  ),
];

/// The house rules of a library with their contents.
Widget kitSpecimenContents() => SizedBox(
  height: 300,
  child: Fluent2Contents(
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          for (final (title, text) in _rules) ...[
            Fluent2SectionHeader(Text(title)),
            Text(text),
            const SizedBox(height: 40),
          ],
        ],
      ),
    ),
  ),
);
