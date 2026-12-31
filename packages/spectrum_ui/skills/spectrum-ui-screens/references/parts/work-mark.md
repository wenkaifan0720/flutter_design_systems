# Work mark: `SpectrumWorkMark`

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [`SpectrumProgressBar`](linear-progress.md) when it is known how much is left.
- [`SpectrumIllustratedMessage`](status-view.md) when a part of the page could not be shown.
- [`SpectrumBadge`](tag.md) for a state that isn’t work, such as Draft or Paid.

## How it is made

`SpectrumWorkMark(…)`

- `required SpectrumWorkState state`: Whether the work waits, runs, needs the user, is paused, is done or has failed.
- `double size = 20`: The width and height.
- `String? semanticLabel`: The name for a screen reader; the state in the app's language when null.

Used with it: [`SpectrumButton`](button.md), [`SpectrumListTile`](list-row.md).

## Watch an upload

One file is done, one failed and one waits. Try the failed one again and watch its mark change.

```dart
import 'dart:async';

import 'package:spectrum_ui/spectrum_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  SpectrumWorkState chapter = SpectrumWorkState.failed;

  void tryAgain() {
    setState(() => chapter = SpectrumWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = SpectrumWorkState.done),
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
          const SpectrumListTile(
            leading: SpectrumWorkMark(state: SpectrumWorkState.done),
            title: Text('cover.jpg'),
          ),
          SpectrumListTile(
            leading: SpectrumWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const SpectrumListTile(
            leading: SpectrumWorkMark(state: SpectrumWorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: SpectrumButton(
              onPressed: chapter == SpectrumWorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}
```
