# Timeline: `RetroDesktopTimeline`

A timeline lists events in the order they happened.

**Use it** for what happened and when, such as the journey of a parcel.

**Use instead:**

- [`RetroDesktopStepProgress`](step-progress.md) for the steps of a task still to be done.
- [`RetroDesktopLineChart`](line-chart.md) for a value that changes over time.

## How it is made

`RetroDesktopTimeline(…)`

- `required List<RetroDesktopTimelineEntry> entries`: The events, the first one first.

## Its pieces

`RetroDesktopTimelineEntry(title, …)`: An event of a `RetroDesktopTimeline`.

- `String title`: What happens.
- `String? time`: When it happens, as text.
- `String? note`: The text below the title.
- `bool done = false`: Whether it has happened.
- `bool current = false`: Whether it is happening now.
- `Widget? mark`: What is on the line in place of the square, such as a `RetroDesktopWorkMark`.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Track a parcel

The parcel is packed. Record the delivery, and a second entry comes below the first.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RetroDesktopTimeline(
              entries: [
                const RetroDesktopTimelineEntry(
                  'Packed',
                  time: '10 am',
                  done: true,
                ),
                if (delivered)
                  const RetroDesktopTimelineEntry(
                    'Delivered',
                    time: '2 pm',
                    done: true,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(delivered ? 'Reset' : 'Record delivery'),
              onPressed: () => setState(() => delivered = !delivered),
            ),
          ],
        ),
      ),
    ),
  );
}
```
