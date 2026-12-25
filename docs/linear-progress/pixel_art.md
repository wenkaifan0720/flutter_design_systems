# Linear progress in Pixel

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/pixel_art.md) for a wait of unknown length.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/pixel_art.md) for steps people take themselves.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/pixel_art.md) for an amount that isn’t a task.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Track four uploads

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        SizedBox(
          width: double.infinity,
          child: PixelProgressBar(
            value: completed / 4,
            semanticLabel: 'Uploading files',
          ),
        ),
        const PixelGapY(6),
        PixelText('Uploaded $completed of 4 files'),
        const PixelGapY(6),
        PixelButton(
          onPressed: () =>
              setState(() => completed = completed == 4 ? 1 : completed + 1),
          child: Text(completed == 4 ? 'Start over' : 'Complete next file'),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: TrackUploads()),
  ),
);
```

## Parameters

- `value`: How far it has gone, 0 to 1; null while unknown, when a block runs along it.
- `semanticLabel`: What the progress is for, for a screen reader.
- `color`: The fill's colour; the theme's fill colour when null.
- `style`: Overrides for the fill and the least size, over the theme's `progressStyle`.

API: [PixelProgressBar](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelProgressBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Complete next file and activate it repeatedly. The progress display itself does not need to be operated.
- **Screen readers.** Read the completed file count after each activation. Compare it with the value exposed by the indicator.
- **Direction and type.** Try RTL to inspect the fill direction and larger type to see the count above the control.
