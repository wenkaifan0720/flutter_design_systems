# Linear progress in Civic

Linear progress shows how far a task has come, as a bar that fills.

**Use it** when it is known how much is left, such as four files to upload.

**Use instead:**

- [Circular progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/civic.md) for a wait of unknown length.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/civic.md) for steps people take themselves.
- [Meter](https://wenkaifan0720.github.io/flutter_design_systems/docs/meter/civic.md) for an amount that isn’t a task.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Track four uploads

```dart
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

void main() => runApp(
  const CivicApp(
    home: Center(child: TrackUploads()),
  ),
);
```

## Parameters

- `label`: Says what is in progress, over the bar.
- `value`: How far along it is, from 0 to 1; null while it is not known.
- `valueLabel`: Says how far along as text (“2 of 5 pages”).

API: [CivicProgressBar](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicProgressBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Complete next file and activate it repeatedly. The progress display itself does not need to be operated.
- **Screen readers.** Read the completed file count after each activation. Compare it with the value exposed by the indicator.
- **Direction and type.** Try RTL to inspect the fill direction and larger type to see the count above the control.
