/// Gloss's overlays: the dialog, the sheet, the toast and the tour.
library;

import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

/// The overlays page.
Widget kitOverlaysDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Overlays',
  sections: const [
    KitSection(
      title: 'Open one',
      note: 'A dialog, a sheet from the foot or the side, an action sheet, a toast.',
      children: [_Open()],
    ),
    KitSection(
      title: 'A dialog, at rest',
      children: [
        // A picture of one: its safe key takes no focus from the page.
        ExcludeFocus(
          child: GlossDialog(
            title: Text('Delete this week’s plan?'),
            content: Text('The 7 dinners in it go back to your recipes.'),
            actions: [
              GlossDialogAction(label: Text('Keep'), onPressed: _none),
              GlossDialogAction(
                label: Text('Delete'),
                onPressed: _none,
                isDefaultAction: true,
                isDestructiveAction: true,
              ),
            ],
          ),
        ),
      ],
    ),
    KitSection(title: 'Menus, popovers and tips', children: [_Anchored()]),
    KitSection(
      title: 'Tour',
      note: 'A step at a time, each part lifted out of the dim beside a porcelain card.',
      children: [_Tour()],
    ),
  ],
);

void _none() {}

class _Open extends StatelessWidget {
  const _Open();

  @override
  Widget build(BuildContext context) => KitRow(
    children: [
      GlossButton(
        child: const Text('Dialog'),
        onPressed: () => showGlossDialog<void>(
          context: context,
          builder: (context) => GlossDialog(
            title: const Text('Delete this week’s plan?'),
            content: const Text('The 7 dinners in it go back to your recipes.'),
            actions: [
              GlossDialogAction(
                label: const Text('Keep'),
                onPressed: () => Navigator.of(context).pop(),
              ),
              GlossDialogAction(
                label: const Text('Delete'),
                isDefaultAction: true,
                isDestructiveAction: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
      GlossButton(
        child: const Text('Sheet'),
        onPressed: () => showGlossSheet<void>(
          context: context,
          title: const Text('Filters'),
          builder: (context) => const Text('Diets, time and cuisine.'),
        ),
      ),
      GlossButton(
        child: const Text('Toast'),
        onPressed: () => showGlossToast(
          context,
          const Text('Added to Thursday'),
          actionLabel: const Text('Undo'),
          onAction: () {},
        ),
      ),
      GlossButton(
        child: const Text('Side sheet'),
        onPressed: () => showGlossSideSheet<void>(
          context: context,
          title: const Text('Filters'),
          builder: (context) => const Text('Courses, time, diet'),
        ),
      ),
      GlossButton(
        child: const Text('Action sheet'),
        onPressed: () => showGlossActionSheet<String>(
          context: context,
          title: const Text('Lemon risotto'),
          actions: const [
            GlossSheetAction(label: Text('Add to plan'), value: 'plan'),
            GlossSheetAction(label: Text('Share'), value: 'share'),
            GlossSheetAction(
              label: Text('Delete'),
              value: 'delete',
              isDestructiveAction: true,
            ),
          ],
        ),
      ),
    ],
  );
}

class _Anchored extends StatelessWidget {
  const _Anchored();

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: GlossSpacing.medium,
    runSpacing: GlossSpacing.medium,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      GlossMenu(
        items: [
          GlossMenuItem(label: const Text('Share'), onPressed: () {}),
          GlossMenuItem(label: const Text('Duplicate'), onPressed: () {}),
          GlossMenuItem(
            label: const Text('Delete'),
            isDestructiveAction: true,
            onPressed: () {},
          ),
        ],
        builder: (context, toggle, open) =>
            GlossButton(onPressed: toggle, child: const Text('More')),
      ),
      GlossPopover(
        builder: (context, toggle, open) =>
            GlossButton(onPressed: toggle, child: const Text('Servings')),
        content: (context, close) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('How many are eating?'),
            const SizedBox(height: GlossSpacing.small),
            GlossStepper(
              value: 4,
              onChanged: (_) {},
              semanticLabel: 'Servings',
            ),
          ],
        ),
      ),
      // A hover card rides on a link in running words, which wrap under
      // large text.
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text('Point at '),
          GlossHoverCard(
            content: (context) => const Text('35 min, serves 4. Keeps 3 days.'),
            child: GlossLink(const Text('Lemon risotto'), onPressed: () {}),
          ),
          const Text(' for its card'),
        ],
      ),
      GlossTooltip(
        message: 'Save to your recipes',
        child: GlossIconButton(
          onPressed: () {},
          tooltip: 'Save',
          icon: const Icon(LucideIcons.heart),
        ),
      ),
    ],
  );
}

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
  Widget build(BuildContext context) => GlossTour(
    steps: [
      GlossTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      GlossTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const GlossTourStep(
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
        GlossButton(key: _search, onPressed: () {}, child: Text('Search')),
        GlossButton(key: _newTask, onPressed: () {}, child: Text('New task')),
        GlossButton.filled(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take the tour'),
        ),
      ],
    ),
  );
}
