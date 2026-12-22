import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class TakeTour extends StatefulWidget {
  const TakeTour({super.key});

  @override
  State<TakeTour> createState() => _TakeTourState();
}

class _TakeTourState extends State<TakeTour> {
  final _search = GlobalKey();
  final _add = GlobalKey();
  final _start = GlobalKey();
  int? _step;

  @override
  Widget build(BuildContext context) => GlassTour(
    steps: [
      GlassTourStep(
        target: _search,
        title: 'Search',
        message: 'Find any task by its words.',
      ),
      GlassTourStep(
        target: _add,
        title: 'New task',
        message: 'Add a task to the list.',
      ),
      GlassTourStep(
        target: _start,
        title: 'All set',
        message: 'Take the tour again from here.',
      ),
    ],
    index: _step,
    onChanged: (step) => setState(() => _step = step),
    child: Center(
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          GlassButton(
            key: _search,
            onPressed: () {},
            child: const Text('Search'),
          ),
          GlassButton(
            key: _add,
            onPressed: () {},
            child: const Text('New task'),
          ),
          GlassButton(
            key: _start,
            tint: GlassScope.accentOf(context),
            onPressed: () => setState(() => _step = 0),
            child: const Text('Take the tour'),
          ),
        ],
      ),
    ),
  );
}
