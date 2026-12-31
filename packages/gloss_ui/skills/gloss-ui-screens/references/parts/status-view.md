# Status view: `GlossStateView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`GlossBanner`](banner.md) when the rest can still be used.
- [`GlossWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`GlossStateView(…)`

- `required GlossState state`: The state.
- `required Widget title`: What it means.
- `Widget? message`: More about it.
- `Widget? icon`: The icon; the state's when null.
- `List<Widget> actions = const []`: Buttons, the main one first.

## Its pieces

`GlossState`: `empty`, `error`, `loading`, `success`

Used with it: [`GlossButton`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class RetryFileList extends StatefulWidget {
  const RetryFileList({super.key});
  @override
  State<RetryFileList> createState() => _RetryFileListState();
}

class _RetryFileListState extends State<RetryFileList> {
  bool failed = true;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: failed
          ? GlossStateView(
              state: GlossState.error,
              title: Text('Files unavailable'),
              message: Text('The connection was interrupted.'),
              actions: [
                GlossButton(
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
                GlossButton(
                  child: Text('Reset example'),
                  onPressed: () => setState(() => failed = true),
                ),
              ],
            ),
    ),
  );
}
```
