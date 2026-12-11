import 'package:brutal_ui/brutal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// Overlays: a dialog with its actions as cells across its foot, a sheet
/// from the bottom, a toast; each opened by a button, and the dialog drawn
/// in place.
Widget kitOverlaysDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Dialogs and sheets',
  sections: const [
    _Overlays(),
    _Anchored(),
    KitSection(
      title: 'Tour',
      note: 'A step at a time: each part cut out of the dim, ruled round, beside a raised box.',
      children: [_Tour()],
    ),
  ],
);

class _Overlays extends StatelessWidget {
  const _Overlays();

  @override
  Widget build(BuildContext context) {
    final t = context.brutalTheme.textTheme;
    // In place its actions do nothing; opened, they close it.
    BrutalDialog cancel(BuildContext context, {bool open = true}) =>
        BrutalDialog(
          title: const Text('Cancel this ticket?'),
          content: const Text(
            'Low Tide, Sat 21 Nov. Your seat goes back on sale and the 32.00 '
            'comes back to your card in 3 to 5 days.',
          ),
          actions: [
            BrutalDialogAction(
              label: const Text('Keep it'),
              onPressed: open ? () => Navigator.of(context).maybePop() : () {},
            ),
            BrutalDialogAction(
              label: const Text('Cancel ticket'),
              isDefaultAction: true,
              isDestructiveAction: true,
              onPressed: open
                  ? () => Navigator.of(context).maybePop(true)
                  : () {},
            ),
          ],
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KitSection(
          title: 'Dialog',
          note:
              'Raised on the hard shadow; its actions are cells across its '
              'foot, the main one filled.',
          children: [
            Builder(builder: (context) => cancel(context, open: false)),
            KitRow(
              children: [
                BrutalButton(
                  onPressed: () => showBrutalDialog<bool>(
                    context: context,
                    builder: (context) => cancel(context),
                  ),
                  child: const Text('Open the dialog'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: BrutalSpacing.extraLarge),
        KitSection(
          title: 'Sheet',
          note: 'From the bottom edge under a heavy rule; framed past 600.',
          children: [
            KitRow(
              children: [
                BrutalButton(
                  onPressed: () => showBrutalSheet<void>(
                    context: context,
                    builder: (context) => BrutalSheet(
                      title: const Text('Filter'),
                      onClose: () => Navigator.of(context).maybePop(),
                      child: Builder(
                        builder: (context) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('When', style: t.label),
                            const SizedBox(height: BrutalSpacing.small),
                            kitState(
                              0,
                              (context, when, change) =>
                                  BrutalSegmentedButton<int>(
                                    segments: const [
                                      BrutalSegment(
                                        value: 0,
                                        label: Text('Tonight'),
                                      ),
                                      BrutalSegment(
                                        value: 1,
                                        label: Text('Weekend'),
                                      ),
                                    ],
                                    value: when,
                                    onChanged: change,
                                  ),
                            ),
                            const SizedBox(height: BrutalSpacing.large),
                            BrutalButton.filled(
                              onPressed: () => Navigator.of(context).maybePop(),
                              child: const Text('Show 14 events'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  child: const Text('Open the sheet'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: BrutalSpacing.extraLarge),
        KitSection(
          title: 'Toast',
          note: 'An ink block that says what just happened.',
          children: [
            KitRow(
              children: [
                BrutalButton(
                  onPressed: () => showBrutalToast(
                    context,
                    'Ticket cancelled.',
                    actionLabel: 'Undo',
                    onAction: () {},
                  ),
                  child: const Text('Show a toast'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: BrutalSpacing.extraLarge),
        KitSection(
          title: 'Menu',
          note:
              'A raised box of rows on rules, dropped from what opens it; '
              'the pointer\'s or the keyboard\'s row goes ink.',
          children: [
            KitRow(
              children: [
                BrutalMenu(
                  semanticLabel: 'Ticket',
                  items: [
                    BrutalMenuItem(
                      label: const Text('Add to calendar'),
                      icon: const Icon(LucideIcons.calendarPlus),
                      onPressed: () {},
                    ),
                    BrutalMenuItem(
                      label: const Text('Share'),
                      icon: const Icon(LucideIcons.share2),
                      shortcut: '⌘S',
                      onPressed: () {},
                    ),
                    const BrutalMenuItem(
                      label: Text('Transfer'),
                      icon: Icon(LucideIcons.arrowLeftRight),
                      onPressed: null,
                    ),
                    BrutalMenuItem(
                      label: const Text('Cancel ticket'),
                      icon: const Icon(LucideIcons.trash2),
                      isDestructiveAction: true,
                      onPressed: () {},
                    ),
                  ],
                  builder: (context, toggle, open) => BrutalButton(
                    onPressed: toggle,
                    icon: const Icon(LucideIcons.ellipsis),
                    child: const Text('Ticket'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _Anchored extends StatelessWidget {
  const _Anchored();

  @override
  Widget build(BuildContext context) {
    final t = context.brutalTheme.textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: BrutalSpacing.extraLarge),
        KitSection(
          title: 'Popover, hover card, tooltip',
          note:
              'A raised box dropped from a press; the same box while the '
              'pointer rests on a link; an ink slab over an icon.',
          children: [
            KitRow(
              children: [
                BrutalPopover(
                  semanticLabel: 'Share',
                  builder: (context, toggle, open) => BrutalButton(
                    onPressed: toggle,
                    icon: const Icon(LucideIcons.share2),
                    child: const Text('Share'),
                  ),
                  content: (context, close) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Share Low Tide', style: t.title),
                      const SizedBox(height: BrutalSpacing.medium),
                      const BrutalTextField(
                        labelText: 'Email',
                        hintText: 'name@example.com',
                      ),
                      const SizedBox(height: BrutalSpacing.medium),
                      BrutalButton.filled(
                        onPressed: close,
                        child: const Text('Send'),
                      ),
                    ],
                  ),
                ),
                BrutalHoverCard(
                  content: (context) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('The Shed', style: t.title),
                      Text('12 Quay Street, 400 standing', style: t.secondary),
                    ],
                  ),
                  child: BrutalLink(const Text('The Shed'), onPressed: () {}),
                ),
                BrutalTooltip(
                  message: 'Save for later',
                  child: BrutalIconButton(
                    onPressed: () {},
                    icon: const Icon(LucideIcons.heart),
                    tooltip: 'Save for later',
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: BrutalSpacing.extraLarge),
        KitSection(
          title: 'Side sheet and action sheet',
          note:
              'A panel the full height from the end edge; a set of choices '
              'from the foot, with a cancel under them.',
          children: [
            KitRow(
              children: [
                BrutalButton(
                  icon: const Icon(LucideIcons.slidersHorizontal),
                  onPressed: () => showBrutalSideSheet<void>(
                    context: context,
                    title: 'Filters',
                    builder: (context) => const Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BrutalTextField(labelText: 'Venue'),
                        SizedBox(height: BrutalSpacing.regular),
                        BrutalTextField(labelText: 'Most per ticket'),
                      ],
                    ),
                  ),
                  child: const Text('Filters'),
                ),
                BrutalButton(
                  icon: const Icon(LucideIcons.ellipsis),
                  onPressed: () => showBrutalActionSheet<String>(
                    context: context,
                    title: 'This ticket',
                    message: 'Low Tide, Friday 19:30',
                    actions: const [
                      BrutalSheetAction(
                        label: Text('Add to calendar'),
                        value: 'calendar',
                        icon: Icon(LucideIcons.calendarPlus),
                      ),
                      BrutalSheetAction(
                        label: Text('Transfer'),
                        value: 'transfer',
                        icon: Icon(LucideIcons.arrowLeftRight),
                      ),
                      BrutalSheetAction(
                        label: Text('Cancel ticket'),
                        value: 'cancel',
                        icon: Icon(LucideIcons.trash2),
                        isDestructiveAction: true,
                      ),
                    ],
                  ),
                  child: const Text('Ticket actions'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

Widget kitSpecimenDialog() => Builder(
  builder: (context) => Center(
    child: BrutalDialog(
      title: const Text('Cancel this ticket?'),
      icon: const Icon(LucideIcons.triangleAlert),
      content: const Text(
        'Your seat goes back on sale and the money back to your card.',
      ),
      actions: [
        BrutalDialogAction(
          label: const Text('Keep it'),
          onPressed: () => kitFeedback(context, 'Kept.'),
        ),
        BrutalDialogAction(
          label: const Text('Cancel ticket'),
          isDestructiveAction: true,
          isDefaultAction: true,
          onPressed: () => kitFeedback(context, 'Ticket cancelled.'),
        ),
      ],
    ),
  ),
);

Widget kitSpecimenSheet() => kitState<Set<String>>(
  const {'Music'},
  (context, kinds, change) => SizedBox(
    height: 380,
    child: BrutalSheet(
      title: const Text('Filter'),
      onClose: () => kitFeedback(context, 'Closed.'),
      footer: [
        BrutalButton.filled(
          onPressed: () => kitFeedback(context, 'Showing 12 nights.'),
          child: const Text('Show 12 nights'),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final kind in const ['Music', 'Talks', 'Film'])
            BrutalListTile(
              title: Text(kind),
              trailing: BrutalCheckbox(
                value: kinds.contains(kind),
                onChanged: (on) => change(
                  on == true ? {...kinds, kind} : ({...kinds}..remove(kind)),
                ),
                semanticLabel: kind,
              ),
            ),
        ],
      ),
    ),
  ),
);

Widget kitSpecimenMenu() => const Align(
  alignment: AlignmentDirectional.centerStart,
  child: BrutalMenuPanel(
    children: [
      BrutalMenuRow(
        label: Text('Share'),
        icon: Icon(LucideIcons.share2),
        states: {},
      ),
      BrutalMenuRow(
        label: Text('Add to calendar'),
        icon: Icon(LucideIcons.calendarPlus),
        trailing: BrutalKbd(['Ctrl', 'D']),
        states: {},
      ),
      BrutalMenuRow(label: Text('Reminders'), checked: true, states: {}),
      BrutalMenuRow(
        label: Text('Cancel ticket'),
        icon: Icon(LucideIcons.trash2),
        isDestructiveAction: true,
        states: {},
      ),
    ],
  ),
);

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
  Widget build(BuildContext context) => BrutalTour(
    steps: [
      BrutalTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      BrutalTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const BrutalTourStep(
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
        BrutalButton(key: _search, onPressed: () {}, child: Text('Search')),
        BrutalButton(key: _newTask, onPressed: () {}, child: Text('New task')),
        BrutalButton.filled(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take the tour'),
        ),
      ],
    ),
  );
}
