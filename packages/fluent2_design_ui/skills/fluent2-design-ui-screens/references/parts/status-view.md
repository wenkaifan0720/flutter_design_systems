# Status view: `Fluent2StatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`Fluent2EmptyState`](empty-state.md) for a list with nothing in it yet.
- [`Fluent2MessageBar`](banner.md) when the rest can still be used.
- [`Fluent2StatusGlyph`](work-mark.md) for one piece of work among others.

## How it is made

`Fluent2StatusView(…)`

- `required Fluent2StatusKind kind`: What it shows.
- `Widget? title`: The title.
- `Widget? message`: The text under the title.
- `Widget? actionLabel`: The label of the button.
- `VoidCallback? onAction`: Called when the button is pressed; null shows none.

`Fluent2StatusView.loading(…)`: A spinner with `message`; "Loading" in the app's language when null. Without `kind`, `title`, `actionLabel`, `onAction`.

`Fluent2StatusView.error(…)`: An error, with a button to try again when `onAction` is set. Needs `title`. Without `kind`.

`Fluent2StatusView.success(…)`: A success, with a button when `actionLabel` and `onAction` are set. Needs `title`. Without `kind`.

## Its pieces

`Fluent2StatusKind`: `loading`, `error`, `success`

Used with it: [`Fluent2Button`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          ? Fluent2StatusView.error(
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
                Fluent2Button(
                  onPressed: () => setState(() => failed = true),
                  child: Text('Reset example'),
                ),
              ],
            ),
    ),
  );
}
```
