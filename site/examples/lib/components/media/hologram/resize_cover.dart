import 'package:hologram_ui/hologram_ui.dart';

class ResizeCover extends StatefulWidget {
  const ResizeCover({super.key});

  @override
  State<ResizeCover> createState() => _ResizeCoverState();
}

class _ResizeCoverState extends State<ResizeCover> {
  bool square = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 156,
            child: HologramMedia(
              semanticLabel: 'Route guide cover',
              aspectRatio: square ? 1 : 16 / 9,
            ),
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => square = !square),
            child: Text(square ? 'Wide cover' : 'Square cover'),
          ),
        ],
      ),
    ),
  );
}
