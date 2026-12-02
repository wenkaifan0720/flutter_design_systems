import 'package:civic_ui/civic_ui.dart';

class TrackUploads extends StatefulWidget {
  const TrackUploads({super.key});
  @override
  State<TrackUploads> createState() => _TrackUploadsState();
}

class _TrackUploadsState extends State<TrackUploads> {
  int completed = 1;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        CivicProgressBar(
          label: Text('Uploading files'),
          value: completed / 4,
          valueLabel: 'Uploaded $completed of 4 files',
        ),
        Align(
          child: CivicButton.secondary(
            expand: false,
            onPressed: () =>
                setState(() => completed = completed == 4 ? 1 : completed + 1),
            child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
          ),
        ),
      ],
    ),
  );
}
