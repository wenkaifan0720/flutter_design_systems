// Overlays: the dialog with its hazard band (red when it confirms a loss),
// the sheet from the foot, the toast with its bar of the fill ink, and the
// tour.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

import '../kit.dart';

/// The overlays page.
Widget kitOverlaysDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Dialogs, sheets and toasts',
  sections: const [
    _Overlays(),
    KitSection(title: 'Tour', children: [_Tour()]),
  ],
);

class _Overlays extends StatelessWidget {
  const _Overlays();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      KitSection(
        title: 'Dialogs',
        children: [
          const CyberdeckDialog(
            title: Text('Rename shelf'),
            content: Text('The shelf keeps its books and its notes.'),
          ),
          const CyberdeckDialog(
            title: Text('Delete “Piranesi”?'),
            isDestructiveAction: true,
            content: Text(
              'The book and its 3 notes leave your shelf. This can’t be undone.',
            ),
          ),
          KitRow(
            children: [
              CyberdeckButton(
                onPressed: () => showCyberdeckDialog<void>(
                  context: context,
                  builder: (context) => CyberdeckDialog(
                    title: Text('Delete “Piranesi”?'),
                    isDestructiveAction: true,
                    content: const Text(
                      'The book and its 3 notes leave your shelf. This can’t be undone.',
                    ),
                    actions: [
                      CyberdeckButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                      CyberdeckButton.primary(
                        isDestructiveAction: true,
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                ),
                child: const Text('Open a dialog'),
              ),
              CyberdeckButton(
                onPressed: () => showCyberdeckBottomSheet<void>(
                  context: context,
                  title: Text('Sort by'),
                  builder: (context) => CyberdeckRadioGroup<String>(
                    options: const ['Title', 'Author', 'Date added'],
                    groupValue: 'Title',
                    labelOf: (s) => s,
                    onChanged: (_) => Navigator.of(context).pop(),
                  ),
                ),
                child: const Text('Open a sheet'),
              ),
              CyberdeckButton(
                onPressed: () => showCyberdeckToast(
                  context,
                  Text('Book deleted'),
                  actionLabel: Text('Undo'),
                  onAction: () {},
                ),
                child: const Text('Show a toast'),
              ),
            ],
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
  Widget build(BuildContext context) => CyberdeckTour(
    steps: [
      CyberdeckTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      CyberdeckTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const CyberdeckTourStep(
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
        CyberdeckButton(key: _search, onPressed: () {}, child: Text('Search')),
        CyberdeckButton(
          key: _newTask,
          onPressed: () {},
          child: Text('New task'),
        ),
        CyberdeckButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take the tour'),
        ),
      ],
    ),
  );
}
