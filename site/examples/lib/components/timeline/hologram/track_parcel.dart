import 'package:hologram_ui/hologram_ui.dart';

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
          HologramTimeline(
            entries: [
              HologramTimelineEntry(
                title: 'Packed',
                time: '10 am',
                status: delivered
                    ? HologramTimelineStatus.done
                    : HologramTimelineStatus.current,
              ),
              HologramTimelineEntry(
                title: 'Delivered',
                time: delivered ? '2 pm' : null,
                status: delivered
                    ? HologramTimelineStatus.current
                    : HologramTimelineStatus.upcoming,
              ),
            ],
          ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () => setState(() => delivered = !delivered),
            child: Text(delivered ? 'Reset' : 'Record delivery'),
          ),
        ],
      ),
    ),
  );
}
