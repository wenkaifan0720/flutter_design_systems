# Status view: `BrutalStateView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`BrutalNotice`](banner.md) when the rest can still be used.
- [`BrutalWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`BrutalStateView(…)`

- `required BrutalState state`: The state.
- `required Widget title`: What it is, as a short title.
- `Widget? message`: Why, and what to do next.
- `Widget? icon`: An icon instead of that of the `state`; not shown while loading.
- `List<Widget> actions = const []`: Buttons below the text.

## Its pieces

`BrutalState`: `empty`, `error`, `loading`, `success`

Used with it: [`BrutalButton`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
        ? BrutalStateView(
            state: BrutalState.error,
            title: Text('Files unavailable'),
            message: Text('The connection was interrupted.'),
            actions: [
              BrutalButton(
                child: Text('Retry'),
                onPressed: () => setState(() => failed = false),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              BrutalButton(
                child: Text('Reset example'),
                onPressed: () => setState(() => failed = true),
              ),
            ],
          ),
  );
}
```
