# Status view: `ClayStateView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`ClayBanner`](banner.md) when the rest can still be used.
- [`ClayWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`ClayStateView(…)`

- `required ClayState state`: The state.
- `required Widget title`: The title.
- `Widget? message`: More about it.
- `Widget? icon`: The icon; null uses the one of `state`.
- `List<Widget> actions = const []`: Buttons to go on.

## Its pieces

`ClayState`: `empty`, `error`, `loading`, `success`

Used with it: [`ClayButton`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:clay_ui/clay_ui.dart';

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
        ? ClayStateView(
            state: ClayState.error,
            title: Text('Files unavailable'),
            message: Text('The connection was interrupted.'),
            actions: [
              ClayButton(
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
              ClayButton(
                child: Text('Reset example'),
                onPressed: () => setState(() => failed = true),
              ),
            ],
          ),
  );
}
```
