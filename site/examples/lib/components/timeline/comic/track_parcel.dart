import 'package:comic_ui/comic_ui.dart';

class TrackParcel extends StatefulWidget {
  const TrackParcel({super.key});
  @override
  State<TrackParcel> createState() => _TrackParcelState();
}

class _TrackParcelState extends State<TrackParcel> {
  bool delivered = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ComicTimeline(
            entries: [
              const ComicTimelineEntry(Text('Packed'), time: Text('10 am')),
              if (delivered)
                const ComicTimelineEntry(Text('Delivered'), time: Text('2 pm')),
            ],
          ),
          const SizedBox(height: 12),
          ComicButton(
            child: Text(delivered ? 'Reset' : 'Record delivery'),
            onPressed: () => setState(() => delivered = !delivered),
          ),
        ],
      ),
    ),
  );
}
