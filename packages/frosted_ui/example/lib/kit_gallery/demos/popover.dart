/// [FrostedPopover]: a panel of controls opened from its trigger and
/// closed by Escape or a press outside; [FrostedHoverCard]: a preview
/// shown while the pointer rests on its trigger; [FrostedTour]: a tour
/// walking two keys and a last word.
library;

import 'package:frosted_ui/frosted_ui.dart';

import '../kit.dart';

Widget kitPopoverDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  measured: true,
  title: 'Popover',
  sections: [
    kitSection(
      'Popover',
      children: [
        kitRow([
          KitHeld<bool>(
            false,
            (unread, set) => FrostedPopover(
              semanticLabel: 'Filter',
              builder: (context, controller, _) => FrostedButton.glass(
                onPressed: () =>
                    controller.isOpen ? controller.close() : controller.open(),
                child: Text('Filter'),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: FrostedSpacing.s12,
                children: [
                  FrostedSwitchRow(
                    label: Text('Only unread'),
                    value: unread,
                    onChanged: set,
                  ),
                  const FrostedTextField(labelText: 'From'),
                ],
              ),
            ),
          ),
        ]),
      ],
    ),
    kitSection('Open, as it stands', children: [const _OpenPopover()]),
    kitSection(
      'Hover card: rest a pointer on @maya',
      children: [
        kitRow([
          FrostedHoverCard(
            semanticLabel: 'Maya Chen',
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: FrostedSpacing.s4,
              children: [
                Text('Maya Chen'),
                Text('Design lead · joined March 2024'),
              ],
            ),
            child: FrostedLink('@maya', link: '@maya', onPressed: () {}),
          ),
        ]),
      ],
    ),
    kitSection('Tour', children: [const _Tour()]),
  ],
);

/// A popover opened as the page arrives, so the panel shows without a
/// press; a press outside or Escape closes it as any popover's.
class _OpenPopover extends StatefulWidget {
  const _OpenPopover();

  @override
  State<_OpenPopover> createState() => _OpenPopoverState();
}

class _OpenPopoverState extends State<_OpenPopover> {
  final _controller = MenuController();
  var _soon = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.open();
    });
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    // Room under the trigger for the panel.
    height: 260,
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: FrostedPopover(
        semanticLabel: 'Reminders',
        controller: _controller,
        builder: (context, controller, _) => FrostedButton.glass(
          onPressed: () =>
              controller.isOpen ? controller.close() : controller.open(),
          child: Text('Remind me'),
        ),
        content: FrostedSwitchRow(
          label: Text('A day before it is due'),
          value: _soon,
          onChanged: (v) => setState(() => _soon = v),
        ),
      ),
    ),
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
  Widget build(BuildContext context) => FrostedTour(
    steps: [
      FrostedTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      FrostedTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const FrostedTourStep(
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
        FrostedButton.glass(
          key: _search,
          onPressed: () {},
          child: Text('Search'),
        ),
        FrostedButton.glass(
          key: _newTask,
          onPressed: () {},
          child: Text('New task'),
        ),
        FrostedButton(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take the tour'),
        ),
      ],
    ),
  );
}
