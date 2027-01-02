import 'dart:math' as math;

import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core/ui_core.dart' show RawNavigationMode;

import 'sheet_kit.dart';

const _places = [
  PixelDestination(icon: PixelIcon(PixelIcons.home), label: 'Today'),
  PixelDestination(icon: PixelIcon(PixelIcons.tasks), label: 'Tasks'),
  PixelDestination(icon: PixelIcon(PixelIcons.chart), label: 'Stats'),
  PixelDestination(icon: PixelIcon(PixelIcons.settings), label: 'Settings'),
];

void _none() {}

final _commands = [
  const PixelCommand(
    label: 'New task',
    group: 'Tasks',
    icon: PixelIcon(PixelIcons.add),
    shortcut: 'Ctrl N',
    onPressed: _none,
  ),
  const PixelCommand(
    label: 'Find a task',
    group: 'Tasks',
    icon: PixelIcon(PixelIcons.search),
    shortcut: 'Ctrl F',
    onPressed: _none,
  ),
  const PixelCommand(
    label: 'Archive done',
    group: 'Tasks',
    icon: PixelIcon(PixelIcons.folder),
    onPressed: null,
  ),
  const PixelCommand(
    label: 'Open settings',
    group: 'App',
    icon: PixelIcon(PixelIcons.settings),
    onPressed: _none,
  ),
];

/// The navigation family: app bar, scaffold, bar and rail, breadcrumb,
/// contents, pagination, steps, page dots, menu bar and command palette.
class NavigationSheet extends StatelessWidget {
  /// The sheet.
  const NavigationSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    final theme = PixelTheme.of(context);
    Widget page(String title, {bool back = false}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PixelAppBar(
          title: Text(title),
          leading: back
              ? const PixelIconButton(
                  flat: true,
                  icon: PixelIcon(PixelIcons.back),
                  semanticLabel: 'Back',
                  onPressed: _none,
                )
              : null,
          actions: const [
            PixelIconButton(
              flat: true,
              icon: PixelIcon(PixelIcons.search),
              semanticLabel: 'Search',
              onPressed: _none,
            ),
          ],
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.all(grid.art(6)),
            child: PixelText(
              'Three tasks left today.',
              style: theme.textTheme.body.copyWith(color: theme.colors.text),
            ),
          ),
        ),
      ],
    );
    // Tall enough for four places at every text size.
    final em = grid.ceil(theme.textTheme.caption.fontSize ?? 0);
    final tall = math.max(190, 26 * em);
    final railTall = math.max(150, 21 * em);
    Widget shell(int w, int h, RawNavigationMode mode) => SizedBox(
      width: grid.art(w),
      height: grid.art(h),
      child: PixelPaint(
        foregroundPainter: (canvas) {
          final ink = theme.colors.textFaint;
          canvas
            ..rect(0, 0, canvas.width, 1, ink)
            ..rect(0, canvas.height - 1, canvas.width, 1, ink)
            ..rect(0, 0, 1, canvas.height, ink)
            ..rect(canvas.width - 1, 0, 1, canvas.height, ink);
        },
        child: Padding(
          padding: EdgeInsets.all(grid.art(1)),
          child: ClipRect(
            child: Live<int>(
              initial: 1,
              builder: (context, at, set) => PixelScaffold(
                destinations: _places,
                selectedIndex: at,
                onDestinationSelected: set,
                modeForWidth: (_) => mode,
                header: const Text('Stint'),
                action: const PixelIconButton(
                  icon: PixelIcon(PixelIcons.add),
                  semanticLabel: 'New task',
                  onPressed: _none,
                ),
                wideAction: const PixelButton.primary(
                  onPressed: _none,
                  icon: PixelIcon(PixelIcons.add),
                  child: Text('New task'),
                ),
                body: page(_places[at].label),
              ),
            ),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SheetSection(
          'App bar',
          children: [
            Spec(
              'A root page',
              width: 150,
              const PixelAppBar(title: Text('Today')),
            ),
            Spec(
              'A pushed page, with keys',
              width: 150,
              const PixelAppBar(
                title: Text('Field guide, second printing'),
                leading: PixelIconButton(
                  flat: true,
                  icon: PixelIcon(PixelIcons.back),
                  semanticLabel: 'Back',
                  onPressed: _none,
                ),
                actions: [
                  PixelIconButton(
                    flat: true,
                    icon: PixelIcon(PixelIcons.search),
                    semanticLabel: 'Search',
                    onPressed: _none,
                  ),
                  PixelIconButton(
                    flat: true,
                    icon: PixelIcon(PixelIcons.moreV),
                    semanticLabel: 'More',
                    onPressed: _none,
                  ),
                ],
              ),
            ),
          ],
        ),
        SheetSection(
          'Scaffold',
          children: [
            Spec('Phone: the bar', shell(180, tall, RawNavigationMode.bar)),
            Spec('Tablet: the rail', shell(200, tall, RawNavigationMode.rail)),
            Spec(
              'Desktop: the column',
              // Wide enough for the column and a page at every text size;
              // wider than a phone at large text, so it scrolls sideways.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: shell(
                  math.max(
                    260,
                    30 * grid.ceil(theme.textTheme.caption.fontSize ?? 0),
                  ),
                  tall,
                  RawNavigationMode.sidebar,
                ),
              ),
            ),
          ],
        ),
        SheetSection(
          'Navigation bar and rail',
          children: [
            Spec(
              'Bar',
              width: 180,
              Live<int>(
                initial: 0,
                builder: (context, at, set) => PixelNavigationBar(
                  destinations: _places,
                  selectedIndex: at,
                  onDestinationSelected: set,
                ),
              ),
            ),
            Spec(
              'Rail',
              SizedBox(
                height: grid.art(railTall),
                child: Live<int>(
                  initial: 2,
                  builder: (context, at, set) => PixelNavigationRail(
                    destinations: _places,
                    selectedIndex: at,
                    onDestinationSelected: set,
                  ),
                ),
              ),
            ),
            Spec(
              'Rail, extended',
              SizedBox(
                height: grid.art(railTall),
                child: Live<int>(
                  initial: 0,
                  builder: (context, at, set) => PixelNavigationRail(
                    extended: true,
                    header: const Text('Stint'),
                    destinations: _places,
                    selectedIndex: at,
                    onDestinationSelected: set,
                  ),
                ),
              ),
            ),
          ],
        ),
        SheetSection(
          'Breadcrumb',
          children: [
            const Spec(
              'A trail',
              PixelBreadcrumb(
                crumbs: [
                  PixelCrumb(label: 'Library', onPressed: _none),
                  PixelCrumb(label: 'Field guides', onPressed: _none),
                  PixelCrumb(label: 'Second printing'),
                ],
              ),
            ),
            const Spec(
              'Narrow: it wraps',
              width: 70,
              PixelBreadcrumb(
                crumbs: [
                  PixelCrumb(label: 'Library', onPressed: _none),
                  PixelCrumb(label: 'Field guides', onPressed: _none),
                  PixelCrumb(label: 'Second printing'),
                ],
              ),
            ),
          ],
        ),
        const SheetSection(
          'Contents',
          children: [
            Spec('Beside the page', width: 220, _Contents()),
            Spec('Narrow: a button opens the list', width: 110, _Contents()),
          ],
        ),
        SheetSection(
          'Pagination',
          children: [
            Spec(
              'Twelve pages',
              width: 190,
              Live<int>(
                initial: 5,
                builder: (context, at, set) => PixelPagination(
                  page: at,
                  pageCount: 12,
                  onPageChanged: set,
                ),
              ),
            ),
            Spec(
              'Narrow',
              width: 125,
              Live<int>(
                initial: 0,
                builder: (context, at, set) => PixelPagination(
                  page: at,
                  pageCount: 12,
                  onPageChanged: set,
                ),
              ),
            ),
            const Spec(
              'Off',
              PixelPagination(page: 1, pageCount: 3, onPageChanged: null),
            ),
          ],
        ),
        const SheetSection(
          'Steps',
          children: [
            Spec(
              'The second of four',
              width: 170,
              PixelStepProgress(
                steps: ['Cart', 'Address', 'Payment', 'Review'],
                currentStep: 1,
              ),
            ),
            Spec(
              'All done',
              width: 130,
              PixelStepProgress(
                steps: ['Draft', 'Proof', 'Print'],
                currentStep: 3,
              ),
            ),
          ],
        ),
        SheetSection(
          'Page dots',
          children: [
            Spec(
              'Keys',
              Live<int>(
                initial: 1,
                builder: (context, at, set) =>
                    PixelPageDots(pageCount: 5, page: at, onPageChanged: set),
              ),
            ),
            const Spec('Shown only', PixelPageDots(pageCount: 3, page: 0)),
          ],
        ),
        const SheetSection(
          'Menu bar',
          children: [
            Spec(
              'A window\'s menus',
              width: 190,
              PixelMenuBar(
                menus: [
                  PixelMenuBarMenu(
                    label: 'File',
                    items: [
                      PixelMenuBarItem(
                        label: 'New task',
                        shortcut: 'Ctrl N',
                        leading: PixelIcon(PixelIcons.add),
                        onPressed: _none,
                      ),
                      PixelMenuBarItem(
                        label: 'Save',
                        shortcut: 'Ctrl S',
                        leading: PixelIcon(PixelIcons.save),
                        onPressed: _none,
                      ),
                      PixelMenuBarItem.divider(),
                      PixelMenuBarItem(
                        label: 'Delete list',
                        leading: PixelIcon(PixelIcons.trash),
                        isDestructiveAction: true,
                        onPressed: _none,
                      ),
                    ],
                  ),
                  PixelMenuBarMenu(
                    label: 'Edit',
                    items: [
                      PixelMenuBarItem(label: 'Undo', onPressed: _none),
                      PixelMenuBarItem(label: 'Redo', onPressed: null),
                    ],
                  ),
                  PixelMenuBarMenu(
                    label: 'View',
                    items: [
                      PixelMenuBarItem(
                        label: 'Show done',
                        checked: true,
                        onPressed: _none,
                      ),
                      PixelMenuBarItem(
                        label: 'Compact rows',
                        checked: false,
                        onPressed: _none,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        SheetSection(
          'Command palette',
          children: [
            Spec(
              'On the page',
              width: 170,
              PixelCommandPalette(commands: _commands),
            ),
            Spec(
              'Over the page',
              PixelButton(
                onPressed: () =>
                    showPixelCommandPalette(context, commands: _commands),
                child: const Text('Open commands'),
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
    'Your first field',
    'Three rows are enough for the spring. Water them in the morning.',
  ),
  (
    'Animals',
    'A hen wants a house and something to eat each day. She pays with an egg.',
  ),
  (
    'The town',
    'The shop is closed on Wednesdays. Ask Mira what she is looking for.',
  ),
  ('Winter', 'Nothing grows outside. It is the time to repair the fence.'),
];

/// The headings of a long page, and which of them is read.
class _Contents extends StatelessWidget {
  const _Contents();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 300,
    child: PixelContents(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            for (final (title, text) in _guide) ...[
              PixelSectionHeader(Text(title)),
              PixelText(
                text,
                style: PixelTheme.of(context).textTheme.body
                    .copyWith(color: PixelTheme.of(context).colors.text),
              ),
              const SizedBox(height: 40),
            ],
          ],
        ),
      ),
    ),
  );
}
