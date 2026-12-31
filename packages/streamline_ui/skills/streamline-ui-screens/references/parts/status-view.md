# Status view: `StreamlineStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`StreamlineBanner`](banner.md) when the rest can still be used.
- [`StreamlineWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`StreamlineStatusView(…)`

- `required Widget title`: What happened, in short.
- `Widget? message`: More about it, and what to do.
- `Widget? icon`: The icon; null uses the one of `tone`, or none without a `tone`.
- `StreamlineTone? tone`: What the status means, which gives the icon its colour; null uses the soft text colour.
- `List<Widget> actions = const []`: Buttons below the text.
- `bool compact = false`: Whether it is smaller, for a card or a list.

## Its pieces

`StreamlineTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`StreamlineButton`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
        ? StreamlineStatusView(
            tone: StreamlineTone.danger,
            title: const Text('Files unavailable'),
            message: const Text('The connection was interrupted.'),
            actions: [
              StreamlineButton(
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
              StreamlineButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}
```
