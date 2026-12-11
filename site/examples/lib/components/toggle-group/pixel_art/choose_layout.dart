import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          PixelToggleOption(value: 'List', label: 'List'),
          PixelToggleOption(value: 'Grid', label: 'Grid'),
        ],
        selected: layout,
        multiSelectionEnabled: false,
        emptySelectionAllowed: false,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const PixelGapY(6),
      Text('Layout: ${layout.single}'),
    ],
  );
}
