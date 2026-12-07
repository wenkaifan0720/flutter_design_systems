import 'package:neumorphism_ui/neumorphism_ui.dart';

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
    children: [
      NeumorphicToggleGroup<String>(
        semanticLabel: 'Layout',
        items: const [
          NeumorphicButtonSegment('List', label: Text('List')),
          NeumorphicButtonSegment('Grid', label: Text('Grid')),
        ],
        multiple: false,
        allowEmpty: false,
        selected: layout,
        onChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
