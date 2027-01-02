import 'package:flutter/services.dart';
import 'package:appliance_ui/appliance_ui.dart';

import '../kit.dart';

/// Navigation: the top bar and the three ways round by width.
Widget kitNavigationDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Navigation',
  sections: const [_Navigation(), _Wayfinding(), _Contents()],
);

const _places = [
  ApplianceDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
  ApplianceDestination(icon: Icon(LucideIcons.layoutGrid), label: Text('Shop')),
  ApplianceDestination(
    icon: Icon(LucideIcons.shoppingBasket),
    label: Text('Basket'),
    badge: '3',
  ),
  ApplianceDestination(
    icon: Icon(LucideIcons.settings),
    label: Text('Settings'),
  ),
];

class _Navigation extends StatefulWidget {
  const _Navigation();

  @override
  State<_Navigation> createState() => _NavigationState();
}

class _NavigationState extends State<_Navigation> {
  int _at = 0;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KitSection(
        title: 'Top bar',
        plate: false,
        children: [
          ApplianceAppBar(
            title: const Text('Basket'),
            onBack: () {},
            actions: [
              ApplianceIconButton(
                icon: const Icon(LucideIcons.search),
                semanticLabel: 'Search',
                onPressed: () {},
                style: const ApplianceStyle(
                  minimumSize: WidgetStatePropertyAll(Size.square(40)),
                ),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: ApplianceSpacing.extraLarge),
      KitSection(
        title: 'Key strip',
        note: 'Under 600 px. The current place is latched with its lamp lit.',
        plate: false,
        children: [
          MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: ApplianceNavigationBar(
              destinations: _places,
              selectedIndex: _at,
              onSelected: (i) => setState(() => _at = i),
            ),
          ),
        ],
      ),
      const SizedBox(height: ApplianceSpacing.extraLarge),
      KitSection(
        title: 'Side panel',
        note: 'From 1024 px: a bank of preset keys, a lamp beside each.',
        plate: false,
        children: [
          SizedBox(
            height: 300,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: ApplianceSideNavigation(
                  destinations: _places,
                  selectedIndex: _at,
                  legend: 'Shop',
                  onSelected: (i) => setState(() => _at = i),
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

/// Breadcrumbs, pages, steps, lamps, a menubar and the command palette.
class _Wayfinding extends StatefulWidget {
  const _Wayfinding();

  @override
  State<_Wayfinding> createState() => _WayfindingState();
}

class _WayfindingState extends State<_Wayfinding> {
  int _page = 3;
  int _dot = 1;
  bool _prices = true;

  @override
  Widget build(BuildContext context) {
    final commands = [
      RawCommand(label: 'New list', group: 'Lists', onPressed: () {}),
      RawCommand(
        label: 'Open the basket',
        group: 'Go to',
        shortcut: kitShortcutLabel(context, LogicalKeyboardKey.keyB),
        onPressed: () {},
      ),
      RawCommand(label: 'Orders', group: 'Go to', onPressed: () {}),
      RawCommand(label: 'Settings', group: 'Go to', onPressed: () {}),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KitSection(
          title: 'Where you are',
          note: 'The way back; numbered keys; lamps on a seam.',
          children: [
            ApplianceBreadcrumb(
              crumbs: [
                ApplianceCrumb(const Text('Shop'), onPressed: () {}),
                ApplianceCrumb(const Text('Kitchen'), onPressed: () {}),
                const ApplianceCrumb(Text('Kettles')),
              ],
            ),
            AppliancePagination(
              page: _page,
              pageCount: 9,
              onChanged: (p) => setState(() => _page = p),
            ),
            const ApplianceStepProgress(
              steps: [
                Text('Basket'),
                Text('Delivery'),
                Text('Payment'),
                Text('Done'),
              ],
              current: 1,
            ),
            AppliancePageDots(
              count: 4,
              index: _dot,
              onChanged: (i) => setState(() => _dot = i),
            ),
          ],
        ),
        const SizedBox(height: ApplianceSpacing.extraLarge),
        KitSection(
          title: 'Menus and commands',
          note: 'Menus in a moulded strip; every command, searched.',
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ApplianceMenuBar(
                menus: [
                  RawMenuEntry(
                    label: 'List',
                    children: [
                      RawMenuEntry(label: 'New list', onPressed: () {}),
                      RawMenuEntry(
                        label: 'Print',
                        shortcut: kitShortcutLabel(
                          context,
                          LogicalKeyboardKey.keyP,
                        ),
                        onPressed: () {},
                      ),
                      const RawMenuEntry.divider(),
                      const RawMenuEntry(label: 'Share (offline)'),
                    ],
                  ),
                  RawMenuEntry(
                    label: 'View',
                    children: [
                      RawMenuEntry(
                        label: 'Show prices',
                        checked: _prices,
                        onPressed: () => setState(() => _prices = !_prices),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ApplianceCommandPalette(maxHeight: 220, commands: commands),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ApplianceButton(
                icon: const Icon(LucideIcons.command),
                onPressed: () => showApplianceCommandPalette(
                  context: context,
                  commands: commands,
                ),
                child: const Text('Open the palette'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

const _guide = [
  (
    'Fill the machine',
    'Put heavy things at the bottom and light ones on top. Leave a hand of room above them, or the water does not reach all of it.',
  ),
  (
    'Choose a programme',
    'Short is for a day\'s wear, long is for what has stains. The lamp beside a key shows which one is set.',
  ),
  (
    'Clean the filter',
    'Once a month, with the machine off. Turn it to the left, rinse it and put it back until it clicks.',
  ),
  (
    'When it stops early',
    'Look at the door first, then at the tap. The display says which of the two it is.',
  ),
];

/// The headings of a long page, and which of them is read.
class _Contents extends StatelessWidget {
  const _Contents();

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme.textTheme;
    return KitSection(
      title: 'On this page',
      plate: false,
      children: [
        SizedBox(
          height: 300,
          child: ApplianceContents(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  for (final (title, text) in _guide) ...[
                    RawContentsHeading(
                      label: title,
                      child: Text(title, style: t.heading),
                    ),
                    Text(text, style: t.body),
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
}
