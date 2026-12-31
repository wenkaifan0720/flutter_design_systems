# Work mark: `HyperWorkMark`

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [`HyperProgressBar`](linear-progress.md) when it is known how much is left.
- [`HyperStatusView`](status-view.md) when a part of the page could not be shown.
- [`HyperTag`](tag.md) for a state that isn’t work, such as Draft or Paid.

## How it is made

`HyperWorkMark(…)`

- `required HyperWorkState state`: Whether the work waits, runs, needs the user, is paused, is done or has failed.
- `double size = 20`: Its size with the normal text size.
- `String? semanticLabel`: The name for a screen reader; null reads the state, and an empty text reads nothing.

Used with it: [`HyperButton`](button.md), [`HyperListGroup`](grouped-list.md), [`HyperListTile`](list-row.md).

## Watch an upload

One file is done, one failed and one waits. Try the failed one again and watch its mark change.

```dart
import 'dart:async';

import 'package:hyper_design_ui/hyper_design_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  HyperWorkState chapter = HyperWorkState.failed;

  void tryAgain() {
    setState(() => chapter = HyperWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = HyperWorkState.done),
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
          HyperListGroup(
            children: [
              const HyperListTile(
                leading: HyperWorkMark(state: HyperWorkState.done),
                title: Text('cover.jpg'),
              ),
              HyperListTile(
                leading: HyperWorkMark(state: chapter),
                title: const Text('chapter.pdf'),
              ),
              const HyperListTile(
                leading: HyperWorkMark(state: HyperWorkState.waiting),
                title: Text('index.pdf'),
              ),
            ],
          ),
          HyperButton(
            onPressed: chapter == HyperWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}
```
