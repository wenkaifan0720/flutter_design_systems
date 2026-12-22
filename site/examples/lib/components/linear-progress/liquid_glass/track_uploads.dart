import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class TrackUploads extends StatefulWidget {
  const TrackUploads({super.key});

  @override
  State<TrackUploads> createState() => _TrackUploadsState();
}

class _TrackUploadsState extends State<TrackUploads> {
  int completed = 1;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 320),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GlassProgressBar(
          value: completed / 4,
          label: const Text('Uploading files'),
          valueLabel: Text('$completed of 4 files'),
        ),
        const SizedBox(height: 12),
        GlassButton(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}
