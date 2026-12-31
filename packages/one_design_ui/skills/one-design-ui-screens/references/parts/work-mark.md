# Work mark: `OneWorkMark`

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [`OneProgressBar`](linear-progress.md) when it is known how much is left.
- [`OneStatusView`](status-view.md) when a part of the page could not be shown.
- [`OneTag`](tag.md) for a state that isn’t work, such as Draft or Paid.

## How it is made

`OneWorkMark(…)`

- `required OneWorkState state`: Whether the work waits, runs, needs the user, is paused, is done or has failed.
- `double size = 20`: Its size with the normal text size.
- `String? semanticLabel`: The name for a screen reader; null reads the state, and an empty text reads nothing.

Used with it: [`OneButton`](button.md), [`OneListTile`](list-row.md).

## Watch an upload

One file is done, one failed and one waits. Try the failed one again and watch its mark change.

```dart
import 'dart:async';

import 'package:one_design_ui/one_design_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  OneWorkState chapter = OneWorkState.failed;

  void tryAgain() {
    setState(() => chapter = OneWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = OneWorkState.done),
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
          const OneListTile(
            leading: OneWorkMark(state: OneWorkState.done),
            title: Text('cover.jpg'),
          ),
          OneListTile(
            leading: OneWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const OneListTile(
            leading: OneWorkMark(state: OneWorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: OneButton(
              onPressed: chapter == OneWorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}
```
