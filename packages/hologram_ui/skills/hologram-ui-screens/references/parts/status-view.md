# Status view: `HologramStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`HologramBanner`](banner.md) when the rest can still be used.
- [`HologramWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`HologramStatusView(…)`

- `required Widget title`: What happened, as a short title.
- `Widget? message`: What the user can do.
- `Widget? icon`: The icon; null uses that of `tone`, or none without one.
- `HologramTone? tone`: The status whose colour the ring and the icon have; null uses the accent colour.
- `List<Widget> actions = const []`: Buttons below the text.
- `bool compact = false`: Whether it is smaller, for a card or a list.

## Its pieces

`HologramTone`: `info`, `success`, `warning`, `danger`

Used with it: [`HologramButton`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        ? HologramStatusView(
            tone: HologramTone.danger,
            title: const Text('Files unavailable'),
            message: const Text('The connection was interrupted.'),
            actions: [
              HologramButton(
                onPressed: () => setState(() => failed = false),
                child: const Text('Retry'),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              HologramButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}
```
