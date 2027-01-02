# Work mark: `MacOs9WorkMark`

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [`MacOs9ProgressBar`](linear-progress.md) when it is known how much is left.
- [`MacOs9StatusView`](status-view.md) when a part of the page could not be shown.
- [`MacOs9Tag`](tag.md) for a state that isn’t work, such as Draft or Paid.

## How it is made

`MacOs9WorkMark(…)`

- `required MacOs9WorkState state`: Whether the work waits, runs, needs the user, is paused, is done or has failed.
- `String? semanticLabel`: The name for a screen reader; null reads the state, and an empty text reads nothing.
- `Color? color`: The colour; null is the accent for done, red for failed and so on.

Used with it: [`MacOs9Button`](button.md), [`MacOs9ListTile`](list-row.md).

## Watch an upload

One file is done, one failed and one waits. Try the failed one again and watch its mark change.

```dart
import 'dart:async';

import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  MacOs9WorkState chapter = MacOs9WorkState.failed;

  void tryAgain() {
    setState(() => chapter = MacOs9WorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = MacOs9WorkState.done),
    );
  }

  @override
  void dispose() {
    upload?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          const MacOs9ListTile(
            leading: MacOs9WorkMark(state: MacOs9WorkState.done),
            title: Text('cover.jpg'),
          ),
          MacOs9ListTile(
            leading: MacOs9WorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const MacOs9ListTile(
            leading: MacOs9WorkMark(state: MacOs9WorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: MacOs9Button(
              onPressed: chapter == MacOs9WorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}
```
