/// Lacquer's popovers: a menu, a context menu, a popover, a hover card and
/// a tooltip, each on a raised lacquer panel.
library;

import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The menus, popovers and tooltips page.
Widget kitPopoversDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Menus, popovers and tooltips',
  sections: [
    KitSection(
      title: 'Menu',
      children: [
        LacquerMenu(
          semanticLabel: 'Sort',
          items: [
            LacquerMenuItem(
              label: Text('By title'),
              icon: const Icon(LucideIcons.arrowDownAZ),
              onPressed: () {},
            ),
            LacquerMenuItem(label: Text('By author'), onPressed: () {}),
            LacquerMenuItem(
              label: Text('Remove all'),
              isDestructiveAction: true,
              onPressed: () {},
            ),
          ],
          builder: (context, toggle, open) => LacquerButton(
            icon: const Icon(LucideIcons.arrowUpDown),
            onPressed: toggle,
            child: const Text('Sort'),
          ),
        ),
      ],
    ),
    KitSection(
      title: 'Context menu',
      note: 'A right click, or a long press on a phone.',
      children: [
        LacquerContextMenu(
          semanticLabel: 'Orlando',
          items: [
            LacquerMenuItem(label: Text('Open'), onPressed: () {}),
            LacquerMenuItem(label: Text('Share'), onPressed: () {}),
            LacquerMenuItem(
              label: Text('Remove'),
              isDestructiveAction: true,
              onPressed: () {},
            ),
          ],
          child: const LacquerCard(child: Text('Orlando, Virginia Woolf')),
        ),
      ],
    ),
    KitSection(
      title: 'Popover and hover card',
      children: [
        KitRow(
          children: [
            LacquerPopover(
              semanticLabel: 'Reading goal',
              builder: (context, toggle, open) =>
                  LacquerButton(onPressed: toggle, child: const Text('Goal')),
              content: (context, close) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Forty pages a day.'),
                  const SizedBox(height: LacquerSpacing.medium),
                  LacquerButton.text(
                    onPressed: close,
                    child: const Text('Done'),
                  ),
                ],
              ),
            ),
            LacquerHoverCard(
              content: (_) => const Text('English writer, 1882–1941.'),
              child: LacquerLink(Text('Virginia Woolf'), onPressed: () {}),
            ),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Tooltip',
      children: [
        KitRow(
          children: [
            LacquerTooltip(
              message: 'Edit the note',
              child: LacquerIconButton(
                icon: const Icon(LucideIcons.pencil),
                semanticLabel: 'Edit',
                onPressed: () {},
              ),
            ),
            LacquerTooltip(
              message: 'Share the book',
              child: LacquerIconButton(
                icon: const Icon(LucideIcons.share2),
                semanticLabel: 'Share',
                onPressed: () {},
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);
