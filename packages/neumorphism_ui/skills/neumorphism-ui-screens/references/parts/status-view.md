# Status view: `NeumorphicStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`NeumorphicEmptyState`](empty-state.md) for a list with nothing in it yet.
- [`NeumorphicBanner`](banner.md) when the rest can still be used.
- [`NeumorphicWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`NeumorphicStatusView(…)`

- `required NeumorphicStatusKind status`: What it shows.
- `Widget? title`: The title, usually a `Text`.
- `Widget? message`: A text below the title, such as the reason or what to do.
- `Widget? actionLabel`: The label of the button.
- `VoidCallback? onAction`: Called by the button; null leaves the button out.

`NeumorphicStatusView.loading(…)`: A page that is loading. Without `status`, `actionLabel`, `onAction`.

`NeumorphicStatusView.error(…)`: A page that failed. Needs `title`. Without `status`.

`NeumorphicStatusView.success(…)`: A page that says that something is done. Without `status`.

## Its pieces

`NeumorphicStatusKind`: `loading`, `error`, `success`

Used with it: [`NeumorphicButton`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class RetryFileList extends StatefulWidget {
  const RetryFileList({super.key});
  @override
  State<RetryFileList> createState() => _RetryFileListState();
}

class _RetryFileListState extends State<RetryFileList> {
  bool failed = true;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 380),
    child: failed
        ? NeumorphicStatusView.error(
            title: Text('Files unavailable'),
            message: Text('The connection was interrupted.'),
            onAction: () => setState(() => failed = false),
            actionLabel: Text('Retry'),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              NeumorphicButton(
                child: Text('Reset example'),
                onPressed: () => setState(() => failed = true),
              ),
            ],
          ),
  );
}
```
