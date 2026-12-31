# Linear progress in Retro Desktop

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/retro_desktop.md) for a wait of unknown length.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/retro_desktop.md) for steps people take themselves.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/retro_desktop.md) for an amount that isn’t a task.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Track four uploads

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopLinearProgressIndicator(
            value: completed / 4,
            label: Text('Uploading files'),
          ),
          const SizedBox(height: 12),
          Text('Uploaded $completed of 4 files'),
          const SizedBox(height: 12),
          RetroDesktopButton(
            Text(completed == 4 ? 'Start over' : 'Complete next file'),
            onPressed: () =>
                setState(() => completed = completed == 4 ? 1 : completed + 1),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: TrackUploads()),
  ),
);
```

## Parameters

- `value`: How far it is, from 0 to 1; null moves without an end.
- `label`: The label beside it.
- `quiet`: Whether only the bar is shown; a screen reader still reads the `label`.

API: [RetroDesktopLinearProgressIndicator](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopLinearProgressIndicator-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a name. Its value is read as a percentage, or in words of your own, such as "4 of 10 files".
- **Direction and type.** The bar fills from the reading start.
