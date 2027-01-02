/// Navigation, feedback and display parts use the same desktop chrome.
library;

import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import '../kit.dart';
// The demo art is the example's; a test or page that draws it reads it from there.
// ignore: avoid_relative_lib_imports
import '../../demo_art.dart';

Widget kitCompleteDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Navigation, feedback and display',
  sections: [
    kitSection(
      'Quiet and destructive actions',
      children: [
        kitSpecimenQuietButton(),
        kitSpecimenDangerButton(),
        kitSpecimenLink(),
      ],
    ),
    kitSection(
      'Side navigation',
      children: [kitSpecimenNavigationDrawer(), kitSpecimenNavigationRail()],
    ),
    kitSection(
      'Pages and steps',
      children: [kitSpecimenPageDots(), kitSpecimenStepProgress()],
    ),
    kitSection(
      'Feedback',
      children: [
        kitSpecimenNotice(),
        kitSpecimenBadge(),
        kitSpecimenCircularProgressIndicator(),
        kitSpecimenSkeleton(),
        kitSpecimenSuccessState(),
        kitSpecimenEmptyState(),
      ],
    ),
    kitSection(
      'Faces and pictures',
      children: [
        kitSpecimenAvatar(),
        kitSpecimenFacePile(),
        kitSpecimenPicture(),
      ],
    ),
    kitSection(
      'Surfaces and rows',
      children: [
        kitSpecimenSurface(),
        kitSpecimenCard(),
        kitSpecimenGroupedList(),
        kitSpecimenDivider(),
      ],
    ),
    kitSection(
      'Amounts and plots',
      children: [
        kitSpecimenAmount(),
        kitSpecimenMeter(),
        kitSpecimenChart(),
        kitSpecimenLineChart(),
        kitSpecimenAreaChart(),
        kitSpecimenDonutChart(),
        kitSpecimenSparkline(),
        kitSpecimenChartEmpty(),
        kitSpecimenChartLoading(),
      ],
    ),
    kitSection(
      'Ways through',
      children: [kitSpecimenBreadcrumbs(), kitSpecimenPagination()],
    ),
    kitSection('On this page', children: [const KitSpecimenContents()]),
    kitSection(
      'Ratings and files',
      children: [kitSpecimenRating(), kitSpecimenFileDrop()],
    ),
  ],
);
Widget kitSpecimenQuietButton() => kitAction(
  'More options opened',
  (press) => RetroDesktopButton.text(
    Text('More options'),
    icon: const Icon(RetroDesktopGlyphs.more),
    onPressed: press,
  ),
);
Widget kitSpecimenDangerButton() => kitAction(
  'Document deleted',
  // A plain button with the caution mark, as everywhere else: a window has one default button, and a destructive
  // action is never it.
  (press) => RetroDesktopButton(
    Text('Delete document'),
    isDestructiveAction: true,
    onPressed: press,
  ),
);
Widget kitSpecimenLink() => kitAction(
  'Guide opened',
  (press) => RetroDesktopLink(Text('Read the guide'), onPressed: press),
);
const _places = [
  RetroDesktopNavItem(
    label: 'Documents',
    short: 'Files',
    icon: Icon(RetroDesktopGlyphs.inbox),
  ),
  // The gallery's own Settings glyph: the key.
  RetroDesktopNavItem(
    label: 'Settings',
    short: 'Settings',
    icon: Icon(RetroDesktopGlyphs.key),
  ),
];
// A side navigation hugs its places: in a page of examples there is no window
// height for it to fill, and a fixed one left blank under two places.
Widget kitSpecimenNavigationDrawer() => kitValue(
  0,
  (value, change) => RetroDesktopNavigationDrawer(
    items: _places,
    selectedIndex: value,
    onDestinationSelected: change,
  ),
);
Widget kitSpecimenNavigationRail() => kitValue(
  0,
  (value, change) => RetroDesktopNavigationRail(
    items: _places,
    selectedIndex: value,
    onDestinationSelected: change,
  ),
);
Widget kitSpecimenPageDots() {
  var value = 0;
  return StatefulBuilder(
    builder: (context, change) => RetroDesktopPageDots(
      count: 4,
      selectedIndex: value,
      semanticLabel: 'Introduction',
      onChanged: (next) => change(() => value = next),
    ),
  );
}

Widget kitSpecimenStepProgress() => const RetroDesktopStepProgress(
  count: 4,
  currentStep: 1,
  name: 'Set up this computer',
);
Widget kitSpecimenNotice() => const RetroDesktopBanner(
  title: Text('Saved locally'),
  message: Text('Your changes will synchronize when you reconnect.'),
  tone: RetroDesktopTone.info,
);
Widget kitSpecimenBadge() => const RetroDesktopBadge(
  12,
  semanticLabel: '12 unread',
  child: Text('Inbox'),
);
Widget kitSpecimenCircularProgressIndicator() =>
    const RetroDesktopCircularProgressIndicator(
      semanticLabel: 'Copying',
      value: .5,
    );
Widget kitSpecimenSkeleton() =>
    const RetroDesktopSkeleton(lines: 3, semanticLabel: 'Loading documents');
Widget kitSpecimenSuccessState() => const RetroDesktopSuccessState(
  title: Text('All files copied'),
  message: Text('You can close this window.'),
);
Widget kitSpecimenEmptyState() => kitAction(
  'New document created',
  (press) => RetroDesktopEmptyState(
    title: Text('No documents yet'),
    message: Text('Create a document to get started.'),
    action: RetroDesktopButton(
      Text('New document'),
      isDefaultAction: true,
      onPressed: press,
    ),
  ),
);

Widget kitSpecimenAvatar() => const RetroDesktopAvatar('AL', name: 'Alex Lee');
Widget kitSpecimenFacePile() => const RetroDesktopAvatarGroup(
  children: [
    RetroDesktopAvatar('AL', name: 'Alex Lee'),
    RetroDesktopAvatar('MK', name: 'Morgan Kim'),
    RetroDesktopAvatar('JR', name: 'Jamie Rivera'),
  ],
);
// The application's own picture in the frame: here one of the look's pixel objects, grown by whole pixels.
Widget kitSpecimenPicture() => const RetroDesktopPicture(
  semanticLabel: 'A floppy disk',
  child: RetroDesktopObjectArt(RetroDesktopObject.floppy, fill: .6),
);
Widget kitSpecimenSurface() => kitValue(
  false,
  (value, change) => RetroDesktopSurface(
    semanticLabel: 'Open folder',
    selected: value,
    onPressed: () => change(!value),
    child: const Text('A selectable surface'),
  ),
);
Widget kitSpecimenCard() => const RetroDesktopCard(
  title: Text('Document details'),
  child: Text('A titled card holds ordinary application content.'),
);
Widget kitSpecimenGroupedList() => const RetroDesktopListSection(
  title: Text('Recent documents'),
  footer: Text('Stored on this computer'),
  children: [
    RetroDesktopListTile(title: Text('Notes'), subtitle: Text('Today')),
    RetroDesktopListTile(title: Text('Plan'), subtitle: Text('Yesterday')),
  ],
);
Widget kitSpecimenDivider() => const RetroDesktopDivider();
Widget kitSpecimenAmount() => const RetroDesktopAmount(
  '1,024',
  label: Text('Storage used'),
  unit: Text('MB'),
);
Widget kitSpecimenMeter() =>
    const RetroDesktopMeter(label: Text('Storage'), value: 64, max: 100);
Widget kitSpecimenChart() => const RetroDesktopBarChart(
  semanticLabel: 'Files copied each day',
  labels: ['Mon', 'Tue', 'Wed', 'Thu'],
  series: [
    RetroDesktopChartSeries('Documents', [4, 8, 6, 12]),
    RetroDesktopChartSeries('Pictures', [2, 5, 7, 9]),
  ],
);
Widget kitSpecimenLineChart() => const RetroDesktopLineChart(
  semanticLabel: 'Visits this week',
  labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
  series: [
    RetroDesktopChartSeries('This week', [12, 18, 9, 22, 17]),
    RetroDesktopChartSeries('Last week', [10, 11, 14, 13, 19]),
  ],
);
Widget kitSpecimenAreaChart() => RetroDesktopAreaChart(
  semanticLabel: 'Disk used',
  labels: const ['Jan', 'Feb', 'Mar', 'Apr', 'May'],
  format: (v) => '${v.round()} GB',
  series: const [
    RetroDesktopChartSeries('Disk used', [12, 15, 21, 24, 30]),
  ],
);
Widget kitSpecimenDonutChart() => const RetroDesktopPieChart(
  semanticLabel: 'What fills the disk',
  height: 200,
  labels: ['Documents', 'Pictures', 'Music', 'Other'],
  series: [
    RetroDesktopChartSeries('Space', [42, 30, 18, 10]),
  ],
);
Widget kitSpecimenSparkline() => const Row(
  children: [
    Expanded(child: Text('Visits')),
    RetroDesktopSparkline(
      semanticLabel: 'Visits, last seven days',
      values: [3, 5, 4, 8, 6, 9, 7],
    ),
  ],
);
Widget kitSpecimenChartEmpty() => const RetroDesktopChart(
  semanticLabel: 'Files shared',
  height: 120,
  series: [RetroDesktopChartSeries('Shared', [])],
);
Widget kitSpecimenChartLoading() => const RetroDesktopChart(
  semanticLabel: 'Files shared',
  height: 120,
  loading: true,
  series: [RetroDesktopChartSeries('Shared', [])],
);
Widget kitSpecimenBreadcrumbs() => kitAction(
  'Opened a folder',
  (press) => RetroDesktopBreadcrumb(
    items: [
      RetroDesktopBreadcrumbItem('Everything', onPressed: press),
      RetroDesktopBreadcrumbItem('Letters', onPressed: press),
      const RetroDesktopBreadcrumbItem('To the bank'),
    ],
  ),
);
Widget kitSpecimenPagination() => kitValue(
  3,
  (value, change) =>
      RetroDesktopPagination(count: 12, page: value, onChanged: change),
);
Widget kitSpecimenRating() => kitValue(
  4,
  (value, change) => RetroDesktopRating(
    semanticLabel: 'Your rating',
    value: value.toDouble(),
    onChanged: change,
  ),
);
Widget kitSpecimenFileDrop() => kitValue(
  const ['notes.txt'],
  (files, change) => RetroDesktopFileUpload(
    semanticLabel: 'Attachments',
    hint: 'Up to 10 MB each',
    files: files,
    onChoose: () => change([...files, 'file ${files.length + 1}.txt']),
    onRemove: (i) => change([...files]..removeAt(i)),
  ),
);

const _guide = [
  (
    'Put the disk in',
    'The metal side goes first. The drive hums, and the disk shows up at the right of the desk.',
  ),
  (
    'Copy your files',
    'Drag them onto the disk. A small window counts what is left.',
  ),
  ('Name the disk', 'Press on its name once, type a new one and press Return.'),
  ('Take it out', 'Drag the disk onto the bin. Nothing on it is thrown away.'),
];

/// The headings of a long page, and which of them is read.
class KitSpecimenContents extends StatelessWidget {
  const KitSpecimenContents({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 300,
    child: RetroDesktopContents(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            for (final (title, text) in _guide) ...[
              RetroDesktopSectionHeader(Text(title)),
              Text(text),
              const SizedBox(height: 40),
            ],
          ],
        ),
      ),
    ),
  );
}
