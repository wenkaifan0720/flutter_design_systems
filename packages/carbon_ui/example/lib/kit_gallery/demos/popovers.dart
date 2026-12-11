import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// The menu, the popover, the tooltip and the tour.
Widget kitPopoversDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Menus and tooltips',
  sections: const [
    _Menus(),
    KitSection(
      title: 'Tour',
      note: 'A step at a time: each part cut out of the overlay beside a popover plane.',
      children: [_Tour()],
    ),
  ],
);

class _Menus extends StatelessWidget {
  const _Menus();

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Overflow menu, popover and tooltip',
    note: "Carbon's overflow menu on layer 01, a popover from its trigger, and a tooltip on focus or hover.",
    children: [
      KitRow(
        children: [
          CarbonMenu(
            items: [
              CarbonMenuItem(label: 'Rename', onPressed: () {}),
              CarbonMenuItem(label: 'Move to shelf', onPressed: () {}),
              CarbonMenuItem(label: 'Remove', onPressed: () {}),
            ],
            builder: (context, toggle, open) => CarbonIconButton(
              icon: const CarbonIcon(CarbonIcons.overflowMenuHorizontal),
              semanticLabel: 'More',
              onPressed: toggle,
            ),
          ),
          CarbonPopover(
            builder: (context, toggle, open) =>
                CarbonButton(onPressed: toggle, child: const Text('Streak')),
            content: (context, close) => const Text('Nine days running'),
          ),
          const CarbonTooltip(
            message: 'Pages read today',
            child: Text('42 pages'),
          ),
        ],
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
  Widget build(BuildContext context) => CarbonTour(
    steps: [
      CarbonTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      CarbonTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const CarbonTourStep(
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
        CarbonButton(key: _search, onPressed: () {}, child: Text('Search')),
        CarbonButton(key: _newTask, onPressed: () {}, child: Text('New task')),
        CarbonButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take the tour'),
        ),
      ],
    ),
  );
}
