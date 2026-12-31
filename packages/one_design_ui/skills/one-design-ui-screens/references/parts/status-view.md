# Status view: `OneStatusView`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`OneBanner`](banner.md) when the rest can still be used.
- [`OneWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`OneStatusView(…)`

- `required Widget title`: What happened, in a short sentence.
- `Widget? message`: More text below the title.
- `Widget? icon`: The icon above the title; null takes that of the `tone`, which is none for a neutral one.
- `OneTone tone = OneTone.neutral`: What kind of message it is.
- `List<Widget> actions = const []`: The buttons, the main one first.
- `bool compact = false`: Whether it is smaller, for a card or a list.

## Its pieces

`OneTone`: `neutral`, `accent`, `success`, `warning`, `danger`

Used with it: [`OneButton`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        ? OneStatusView(
            tone: OneTone.danger,
            title: const Text('Files unavailable'),
            message: const Text('The connection was interrupted.'),
            actions: [
              OneButton(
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
              OneButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}
```
