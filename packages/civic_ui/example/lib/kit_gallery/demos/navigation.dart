// The navigation: the bar along a phone's foot, the side navigation from
// 600 wide, and the tabs.
import 'package:civic_ui/civic_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

const _places = [
  CivicNavigationDestination(icon: Icon(LucideIcons.house), label: 'Home'),
  CivicNavigationDestination(
    icon: Icon(LucideIcons.fileText),
    label: 'Applications',
  ),
  CivicNavigationDestination(icon: Icon(LucideIcons.search), label: 'Search'),
  CivicNavigationDestination(
    icon: Icon(LucideIcons.circleUser),
    label: 'Account',
  ),
];

Widget kitNavigationDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Navigation & tabs',
  intro:
      'The places of a service, always named in words. The current one is '
      'in bold ink with a bar in the action colour; the rest are links.',
  sections: const [_Bar(), _Side(), _Tabs(), _Trail(), _Contents()],
);

/// Four destinations with the second destination selected.
Widget kitSpecimenNavigationBar() => CivicNavigationBar(
  destinations: _places,
  selectedIndex: 1,
  onDestinationSelected: (_) {},
);

class _Bar extends StatefulWidget {
  const _Bar();

  @override
  State<_Bar> createState() => _BarState();
}

class _BarState extends State<_Bar> {
  int _index = 1;

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Navigation bar',
    caption: 'Along the foot of a phone.',
    children: [
      CivicNavigationBar(
        destinations: _places,
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
      ),
    ],
  );
}

class _Side extends StatefulWidget {
  const _Side();

  @override
  State<_Side> createState() => _SideState();
}

class _SideState extends State<_Side> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Side navigation',
    caption: 'Down the start of the page from 600 wide.',
    children: [
      SizedBox(
        height: 300,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: CivicSideNavigation(
            destinations: _places,
            selectedIndex: _index,
            onDestinationSelected: (i) => setState(() => _index = i),
          ),
        ),
      ),
    ],
  );
}

class _Tabs extends StatefulWidget {
  const _Tabs();

  @override
  State<_Tabs> createState() => _TabsState();
}

class _TabsState extends State<_Tabs> {
  int _index = 0;

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Tabs',
    caption: 'Views of one thing.',
    children: [
      CivicTabBar(
        tabs: const [
          CivicTab(label: Text('Details')),
          CivicTab(label: Text('Documents')),
          CivicTab(label: Text('History')),
        ],
        selectedIndex: _index,
        onTap: (i) => setState(() => _index = i),
      ),
      Text(
        const [
          'Resident permit for Zone B, sent on 3 November.',
          'Proof of address: tenancy agreement, PDF.',
          'Sent 3 November. In review 4 November.',
        ][_index],
      ),
    ],
  );
}

class _Trail extends StatelessWidget {
  const _Trail();

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Breadcrumbs',
    caption: 'Where a page sits, above its heading.',
    children: [
      CivicBreadcrumbs(
        items: [
          CivicBreadcrumb(
            label: 'Home',
            onPressed: () {},
            url: Uri.parse('/overview'),
          ),
          CivicBreadcrumb(
            label: 'Parking permits',
            onPressed: () {},
            url: Uri.parse('/start'),
          ),
          const CivicBreadcrumb(label: 'Resident permit'),
        ],
      ),
    ],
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

class _Contents extends StatelessWidget {
  const _Contents();

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'In-page navigation',
    caption: 'The headings of a long page, and which of them is read.',
    children: [
      SizedBox(
        height: 300,
        child: CivicInPageNavigation(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                for (final (title, text) in _rules) ...[
                  CivicSectionHeader(title: Text(title)),
                  Text(text),
                  const SizedBox(height: 40),
                ],
              ],
            ),
          ),
        ),
      ),
    ],
  );
}
