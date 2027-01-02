/// Gloss's chrome: the top bar, tabs, the bottom bar, the rail and the
/// sidebar.
library;

import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

const _places = [
  GlossDestination(icon: Icon(LucideIcons.house), label: Text('Today')),
  GlossDestination(icon: Icon(LucideIcons.bookOpen), label: Text('Recipes')),
  GlossDestination(icon: Icon(LucideIcons.calendarDays), label: Text('Plan')),
  GlossDestination(icon: Icon(LucideIcons.shoppingBasket), label: Text('List')),
];

/// The navigation page.
Widget kitNavigationDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Navigation',
  sections: const [
    KitSection(title: 'Bars', children: [_Bars()]),
    KitSection(title: 'Where you are', children: [_Trail()]),
    KitSection(title: 'Steps and pages', children: [_Steps()]),
    _Contents(),
    KitSection(
      title: 'A menu bar',
      note: 'A desktop app\'s menus, along the top of its window.',
      children: [_Menus()],
    ),
    KitSection(title: 'A command palette', children: [_Palette()]),
  ],
);

class _Bars extends StatefulWidget {
  const _Bars();

  @override
  State<_Bars> createState() => _BarsState();
}

class _BarsState extends State<_Bars> {
  int _place = 0;
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    // Each bar is shown as a window cut from a screen: a hairline frame
    // round it, so its edges end where the screen's would.
    final c = context.glossTheme.colors;
    final corner = context.glossTheme.shapeScheme.corners.small;
    Widget framed(Widget child) => DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(corner),
        border: Border.all(color: c.hairline),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(corner),
        child: ColoredBox(
          color: c.page,
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            removeBottom: true,
            child: child,
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        framed(
          GlossTopBar(
            title: const Text('Miso aubergine'),
            onBack: () {},
            actions: [
              GlossIconButton.plain(
                onPressed: () {},
                tooltip: 'Save',
                icon: const Icon(LucideIcons.heart),
              ),
            ],
          ),
        ),
        const SizedBox(height: GlossSpacing.large),
        GlossTabBar(
          tabs: const [Text('Ingredients'), Text('Method'), Text('Notes')],
          selectedIndex: _tab,
          onTap: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: GlossSpacing.large),
        framed(
          GlossNavigationBar(
            destinations: _places,
            selectedIndex: _place,
            onDestinationSelected: (i) => setState(() => _place = i),
          ),
        ),
        const SizedBox(height: GlossSpacing.large),
        SizedBox(
          height: 360,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              framed(
                GlossNavigationRail(
                  destinations: _places,
                  selectedIndex: _place,
                  onDestinationSelected: (i) => setState(() => _place = i),
                ),
              ),
              const SizedBox(width: GlossSpacing.large),
              // The sidebar gives up width before the page runs out of it.
              Flexible(
                child: framed(
                  GlossSidebar(
                    header: const Text('Simmer'),
                    destinations: _places,
                    selectedIndex: _place,
                    onDestinationSelected: (i) => setState(() => _place = i),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Trail extends StatefulWidget {
  const _Trail();

  @override
  State<_Trail> createState() => _TrailState();
}

class _TrailState extends State<_Trail> {
  int _page = 1;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      GlossBreadcrumb(
        crumbs: [
          GlossCrumb(const Text('Recipes'), onPressed: () {}),
          GlossCrumb(const Text('Mains'), onPressed: () {}),
          const GlossCrumb(Text('Lemon risotto')),
        ],
      ),
      const SizedBox(height: GlossSpacing.large),
      GlossPagination(
        page: _page,
        pageCount: 9,
        onPageChanged: (p) => setState(() => _page = p),
      ),
    ],
  );
}

class _Steps extends StatefulWidget {
  const _Steps();

  @override
  State<_Steps> createState() => _StepsState();
}

class _StepsState extends State<_Steps> {
  int _dot = 0;
  int _step = 1;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: GlossStepProgress(
          steps: const ['Prep', 'Cook', 'Rest', 'Serve'],
          currentStep: _step,
        ),
      ),
      const SizedBox(height: GlossSpacing.medium),
      GlossButton.text(
        child: const Text('Next step'),
        onPressed: () => setState(() => _step = (_step + 1) % 4),
      ),
      const SizedBox(height: GlossSpacing.large),
      GlossPageDots(
        pageCount: 4,
        page: _dot,
        onPageChanged: (i) => setState(() => _dot = i),
      ),
    ],
  );
}

class _Menus extends StatelessWidget {
  const _Menus();

  @override
  Widget build(BuildContext context) => GlossMenuBar(
    menus: [
      GlossMenuBarMenu(const Text('Plan'), [
        GlossMenuItem(
          label: const Text('New week'),
          shortcut: 'Ctrl N',
          onPressed: () {},
        ),
        GlossMenuItem(label: const Text('Print the week'), onPressed: () {}),
      ]),
      GlossMenuBarMenu(const Text('Edit'), [
        GlossMenuItem(
          label: const Text('Undo'),
          shortcut: 'Ctrl Z',
          onPressed: () {},
        ),
        GlossMenuItem(
          label: const Text('Clear the week'),
          isDestructiveAction: true,
          onPressed: () {},
        ),
      ]),
    ],
  );
}

class _Palette extends StatelessWidget {
  const _Palette();

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420, maxHeight: 320),
    child: GlossCommandPalette(
      hintText: 'Type a command',
      commands: [
        GlossCommand(
          label: const Text('Find a recipe'),
          group: 'Go',
          icon: const Icon(LucideIcons.search),
          onPressed: () {},
        ),
        GlossCommand(
          label: const Text('Open the plan'),
          group: 'Go',
          icon: const Icon(LucideIcons.calendarDays),
          onPressed: () {},
        ),
        GlossCommand(
          label: const Text('New shopping list'),
          group: 'Make',
          icon: const Icon(LucideIcons.shoppingBasket),
          shortcut: 'Ctrl L',
          onPressed: () {},
        ),
      ],
    ),
  );
}

const _guide = [
  (
    'Before you cook',
    'Read the recipe to its end once and put everything on the table.',
  ),
  (
    'Dough',
    'It is ready when it no longer sticks to the bowl. That takes ten minutes by hand.',
  ),
  (
    'Let it rest',
    'An hour in a warm place, or a night in the fridge. The night tastes better.',
  ),
  (
    'Bake',
    'Very hot at first, then lower after ten minutes. Knock on it: it has to sound hollow.',
  ),
];

/// The headings of a long page, and which of them is read.
class _Contents extends StatelessWidget {
  const _Contents();

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme.textTheme;
    return KitSection(
      title: 'On this page',
      children: [
        SizedBox(
          height: 300,
          child: GlossContents(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  for (final (title, text) in _guide) ...[
                    RawContentsHeading(
                      label: title,
                      child: Text(title, style: t.title),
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
