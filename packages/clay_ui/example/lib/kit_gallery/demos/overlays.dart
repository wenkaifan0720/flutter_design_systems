/// Clay's surfaces over a page: dialogs, sheets, toasts, menus, popovers,
/// hover cards, tips and the tour.
library;

import 'package:clay_ui/clay_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The overlays page.
Widget kitOverlaysDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Overlays',
  sections: [
    const KitSection(
      title: 'A dialog at rest',
      children: [
        ClayDialog(
          title: Text('Delete “Morning walk”?'),
          content: Text('Its 12-day streak and its notes go with it.'),
          actions: [
            ClayDialogAction(label: Text('Keep'), onPressed: _atRest),
            ClayDialogAction(
              label: Text('Delete'),
              onPressed: _atRest,
              isDefaultAction: true,
              isDestructiveAction: true,
            ),
          ],
        ),
      ],
    ),
    KitSection(
      title: 'Open one',
      children: [
        Builder(
          builder: (context) => KitRow(
            children: [
              ClayButton(
                onPressed: () => showClayDialog<void>(
                  context: context,
                  isAlert: true,
                  builder: (context) => ClayDialog(
                    title: Text('Delete “Morning walk”?'),
                    content: const Text(
                      'Its 12-day streak and its notes go with it.',
                    ),
                    actions: [
                      ClayDialogAction(
                        label: Text('Keep'),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      ClayDialogAction(
                        label: Text('Delete'),
                        isDefaultAction: true,
                        isDestructiveAction: true,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                child: Text('Dialog'),
              ),
              ClayButton(
                onPressed: () => showClayBottomSheet<void>(
                  context: context,
                  title: 'Reminder time',
                  builder: (context) =>
                      const Text('Remind me at 8:00 every morning.'),
                  footerBuilder: (context) => ClayButton.filled(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text('Set reminder'),
                  ),
                ),
                child: Text('Sheet'),
              ),
              ClayButton(
                onPressed: () => showClayToast(
                  context,
                  'Habit archived',
                  actionLabel: 'Undo',
                  onAction: () {},
                ),
                child: Text('Toast'),
              ),
            ],
          ),
        ),
      ],
    ),
    const KitSection(
      title: 'Side and action sheets',
      note:
          'A slab from the side for a desk; a stack of keys from below for '
          'what to do with one thing.',
      children: [_Sheets()],
    ),
    const KitSection(
      title: 'Menus, popovers and tips',
      note:
          'Floating slabs over the page, near what opened them: a menu of '
          'rows, a right-click menu, a popover, a card on hover, a tip.',
      children: [_Popovers()],
    ),
    const KitSection(
      title: 'Tour',
      note:
          'A step at a time: each part lifted out of the dim beside a '
          'floating slab.',
      children: [_Tour()],
    ),
  ],
);

class _Sheets extends StatelessWidget {
  const _Sheets();

  @override
  Widget build(BuildContext context) => KitRow(
    children: [
      ClayButton(
        icon: const Icon(LucideIcons.slidersHorizontal),
        onPressed: () => showClaySideSheet<void>(
          context: context,
          title: 'Filters',
          builder: (context) => const Text('Every habit, any time of day.'),
        ),
        child: Text('Filters'),
      ),
      ClayButton(
        onPressed: () async {
          final picked = await showClayActionSheet<String>(
            context: context,
            title: 'Drink water',
            actions: const [
              ClaySheetAction(label: Text('Pause'), value: 'pause'),
              ClaySheetAction(label: Text('Archive'), value: 'archive'),
              ClaySheetAction(
                label: Text('Delete'),
                value: 'delete',
                isDestructiveAction: true,
              ),
            ],
          );
          if (picked != null && context.mounted) {
            showClayToast(context, 'Chose $picked');
          }
        },
        child: Text('Habit actions'),
      ),
    ],
  );
}

class _Popovers extends StatelessWidget {
  const _Popovers();

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KitRow(
          children: [
            ClayMenu(
              items: [
                ClayMenuItem(
                  label: Text('Edit'),
                  icon: const Icon(LucideIcons.pencil),
                  onPressed: () {},
                ),
                ClayMenuItem(
                  label: Text('Pause'),
                  icon: const Icon(LucideIcons.pause),
                  onPressed: () {},
                ),
                ClayMenuItem(
                  label: Text('Delete'),
                  icon: const Icon(LucideIcons.trash2),
                  isDestructiveAction: true,
                  onPressed: () {},
                ),
              ],
              builder: (context, toggle, open) => ClayIconButton(
                onPressed: toggle,
                isSelected: open,
                icon: const Icon(LucideIcons.ellipsis),
                tooltip: 'More',
              ),
            ),
            ClayPopover(
              semanticLabel: 'Streak',
              builder: (context, toggle, open) =>
                  ClayButton(onPressed: toggle, child: Text('Streak')),
              content: (context, close) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Twelve days running',
                    style: theme.textTheme.title.copyWith(
                      color: theme.colors.text,
                    ),
                  ),
                  Text(
                    'Your best is 21. Keep going.',
                    style: theme.textTheme.secondary,
                  ),
                  const SizedBox(height: ClaySpacing.regular),
                  ClayButton(onPressed: close, child: Text('Close')),
                ],
              ),
            ),
            ClayHoverCard(
              content: (context) => Row(
                children: [
                  const ClayAvatar(name: 'Mia Okafor'),
                  const SizedBox(width: ClaySpacing.regular),
                  Expanded(
                    child: Text(
                      'Mia Okafor, a 41-day streak',
                      style: theme.textTheme.body.copyWith(
                        color: theme.colors.text,
                      ),
                    ),
                  ),
                ],
              ),
              child: ClayLink(Text('Mia'), onPressed: () {}),
            ),
            ClayTooltip(
              message: 'Edit this habit',
              child: ClayIconButton(
                onPressed: () {},
                icon: const Icon(LucideIcons.pencil),
                tooltip: 'Edit',
              ),
            ),
          ],
        ),
        const SizedBox(height: ClaySpacing.regular),
        ClayContextMenu(
          semanticLabel: 'Drink water, more',
          items: [
            ClayMenuItem(label: Text('Pause'), onPressed: () {}),
            ClayMenuItem(label: Text('Archive'), onPressed: () {}),
          ],
          child: const ClayGroup(
            children: [
              ClayListTile(
                title: Text('Drink water'),
                subtitle: Text('Right-click or long-press for more'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// The dialog at rest is a picture of one: its keys look live and do nothing.
void _atRest() {}

// A tour of two keys and a last word: Take the tour starts it.
class _Tour extends StatefulWidget {
  const _Tour();

  @override
  State<_Tour> createState() => _TourState();
}

class _TourState extends State<_Tour> {
  final _search = GlobalKey();
  final _newTask = GlobalKey();
  int? _step;

  @override
  Widget build(BuildContext context) => ClayTour(
    steps: [
      ClayTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      ClayTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const ClayTourStep(
        title: 'All set',
        body: 'Take the tour again from Help at any time.',
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        ClayButton(key: _search, onPressed: () {}, child: Text('Search')),
        ClayButton(key: _newTask, onPressed: () {}, child: Text('New task')),
        ClayButton.filled(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take the tour'),
        ),
      ],
    ),
  );
}
