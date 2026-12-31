# Work mark: `AntWorkMark`

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [`AntProgress`](linear-progress.md) when it is known how much is left.
- [`AntResult`](status-view.md) when a part of the page could not be shown.
- [`AntTag`](tag.md) for a state that isn’t work, such as Draft or Paid.

## How it is made

`AntWorkMark(…)`

- `required AntWorkState state`: Whether the work waits, runs, needs the user, is paused, is done or has failed.
- `double size = 14`: The width and height.
- `String? semanticLabel`: The name for a screen reader; the state in the app's language when null.

Used with it: [`AntButton`](icon-button.md), [`AntList`](grouped-list.md), [`AntListItem`](list-row.md).

## Watch an upload

One file is done, one failed and one waits. Try the failed one again and watch its mark change.

```dart
import 'dart:async';

import 'package:ant_design_ui/ant_design_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  AntWorkState chapter = AntWorkState.failed;

  void tryAgain() {
    setState(() => chapter = AntWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = AntWorkState.done),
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
          AntList(
            children: [
              const AntListItem(
                leading: AntWorkMark(state: AntWorkState.done),
                title: Text('cover.jpg'),
              ),
              AntListItem(
                leading: AntWorkMark(state: chapter),
                title: const Text('chapter.pdf'),
              ),
              const AntListItem(
                leading: AntWorkMark(state: AntWorkState.waiting),
                title: Text('index.pdf'),
              ),
            ],
          ),
          AntButton(
            onPressed: chapter == AntWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}
```
