import 'package:civic_ui/civic_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});
  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  Set<String> layout = {'List'};

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicToggleGroup<String>(
        labelText: 'Layout',
        segments: const [
          CivicSegment(value: 'List', label: 'List'),
          CivicSegment(value: 'Grid', label: 'Grid'),
        ],
        selected: layout,
        emptySelectionAllowed: false,
        // One layout at a time: the option just turned on replaces the other.
        onSelectionChanged: (next) => setState(() {
          final added = next.difference(layout);
          if (added.isNotEmpty) layout = added;
        }),
      ),
      Text('Layout: ${layout.single}'),
    ],
  );
}
