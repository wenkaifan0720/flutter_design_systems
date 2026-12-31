# Skeleton: `PolariscopeSkeleton`

A skeleton shows the shape of content that is still loading.

**Use it** for a page or a list that takes longer than a moment.

**Use instead:**

- [`PolariscopeSpinner`](circular-progress.md) for a task people started.
- [`PolariscopeStatusView`](empty-state.md) when there is nothing to load yet.
- [`PolariscopeStatusView`](status-view.md) when loading failed.

## How it is made

`PolariscopeSkeleton(…)`

- `double? width`: The width; null fills the space, or is 160 in a `Row`.
- `double height = 12`: The height.
- `String? semanticLabel`: The name for a screen reader; "Loading" in the app's language when null.

`PolariscopeSkeleton.circle(…)`: A round placeholder, `height` across, such as for an avatar. Without `width`.

Used with it: [`PolariscopeButton`](button.md).

## Load file details

Choose Show details, and the name of a file and its owner take the place of the grey shapes. Choose Reload to see the shapes again.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class LoadFileDetails extends StatefulWidget {
  const LoadFileDetails({super.key});
  @override
  State<LoadFileDetails> createState() => _LoadFileDetailsState();
}

class _LoadFileDetailsState extends State<LoadFileDetails> {
  bool loading = true;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 280),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        if (loading) ...[
          const Text('Loading file details'),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              PolariscopeSkeleton(width: 176, height: 14),
              PolariscopeSkeleton(width: 120, height: 12),
            ],
          ),
        ] else ...[
          const Text('Planning notes'),
          const Text('Owner: Mara Chen'),
        ],
        PolariscopeButton(
          onPressed: () => setState(() => loading = !loading),
          child: Text(loading ? 'Show details' : 'Reload'),
        ),
      ],
    ),
  );
}
```
