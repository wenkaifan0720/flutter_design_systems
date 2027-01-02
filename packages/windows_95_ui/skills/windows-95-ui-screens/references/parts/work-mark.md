# Work mark: `Win95WorkMark`

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [`Win95ProgressBar`](linear-progress.md) when it is known how much is left.
- [`Win95StatusView`](status-view.md) when a part of the page could not be shown.
- [`Win95Tag`](tag.md) for a state that isn’t work, such as Draft or Paid.

## How it is made

`Win95WorkMark(…)`

- `required Win95WorkState state`: Whether the work waits, runs, needs the user, is paused, is done or has failed.
- `String? semanticLabel`: The name for a screen reader; null reads the state, and an empty text reads nothing.
- `Color? color`: The colour; null is green for done, red for failed and so on.

Used with it: [`Win95Button`](button.md), [`Win95ListTile`](list-row.md).

## Watch an upload

One file is done, one failed and one waits. Try the failed one again and watch its mark change.

```dart
import 'dart:async';

import 'package:windows_95_ui/windows_95_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  Win95WorkState chapter = Win95WorkState.failed;

  void tryAgain() {
    setState(() => chapter = Win95WorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = Win95WorkState.done),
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
          const Win95ListTile(
            leading: Win95WorkMark(state: Win95WorkState.done),
            title: Text('cover.jpg'),
          ),
          Win95ListTile(
            leading: Win95WorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const Win95ListTile(
            leading: Win95WorkMark(state: Win95WorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: Win95Button(
              onPressed: chapter == Win95WorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}
```
