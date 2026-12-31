# Status view: `CivicEmptyState`

A status view says what happened to a part of the page and what people can do about it.

**Use it** in place of content that could not be shown, with a way to try again.

**Use instead:**

- [`CivicNotificationBanner`](banner.md) when the rest can still be used.
- [`CivicWorkMark`](work-mark.md) for one piece of work among others.

## How it is made

`CivicEmptyState(…)`

- `required Widget title`: The message, in a sentence.
- `List<Widget> children = const []`: What it means and what to try.
- `List<Widget> actions = const []`: Buttons and links for what the user can do.
- `bool announce = false`: Whether a screen reader says `title` when it appears, such as when a search finds nothing.
- `bool isPageHeading = false`: Whether `title` is the heading of the page.

Used with it: [`CivicButton`](button.md).

## Retry a file list

The file list could not load. Try again, and a file is listed. Reset the example to see the error again.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        ? CivicEmptyState(
            title: Text('Files unavailable'),
            actions: [
              CivicButton(
                onPressed: () => setState(() => failed = false),
                child: const Text('Retry'),
              ),
            ],
            announce: true,
            children: const [Text('The connection was interrupted.')],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Planning notes'),
              const SizedBox(height: 12),
              CivicButton(
                onPressed: () => setState(() => failed = true),
                child: const Text('Reset example'),
              ),
            ],
          ),
  );
}
```
