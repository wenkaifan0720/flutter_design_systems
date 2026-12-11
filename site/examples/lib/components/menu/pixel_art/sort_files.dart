import 'package:pixel_art_ui/pixel_art_ui.dart';

class SortFiles extends StatefulWidget {
  const SortFiles({super.key});
  @override
  State<SortFiles> createState() => _SortFilesState();
}

class _SortFilesState extends State<SortFiles> {
  String order = 'Name';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PixelMenu(
        semanticLabel: 'Sort files',
        entries: [
          for (final sort in ['Name', 'Date'])
            PixelMenuEntry(
              label: sort,
              onPressed: () => setState(() => order = sort),
            ),
        ],
        builder: (_, anchor) => PixelButton(
          onPressed: anchor.toggle,
          child: const Text('Sort files'),
        ),
      ),
      const PixelGapY(6),
      PixelText('Sort order: $order'),
    ],
  );
}
