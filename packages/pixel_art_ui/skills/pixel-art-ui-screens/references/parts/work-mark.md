# Work mark: `PixelWorkMark`

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [`PixelProgressBar`](linear-progress.md) when it is known how much is left.
- [`PixelStatusView`](status-view.md) when a part of the page could not be shown.
- [`PixelBadge`](tag.md) for a state that isn’t work, such as Draft or Paid.

## How it is made

`PixelWorkMark(…)`

- `required RawWorkState state`: Whether the work waits, runs, needs the user, is paused, is done or has failed.
- `double size = 20`: The width and height.
- `String? semanticLabel`: The name for a screen reader; the state in words when null, nothing when empty.

## Its pieces

`RawWorkState`: `waiting`, `working`, `needsYou`, `paused`, `done`, `failed`

Used with it: [`PixelButton`](button.md), [`PixelGrid`](drawn-in-pixels.md), [`PixelListTile`](list-row.md).

## Watch an upload

One file is done, one failed and one waits. Try the failed one again and watch its mark change.

```dart
import 'dart:async';

import 'package:pixel_art_ui/pixel_art_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  RawWorkState chapter = RawWorkState.failed;

  void tryAgain() {
    setState(() => chapter = RawWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = RawWorkState.done),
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
        spacing: PixelGrid.of(context).art(6),
        children: [
          const PixelListTile(
            leading: PixelWorkMark(state: RawWorkState.done),
            title: Text('cover.jpg'),
          ),
          PixelListTile(
            leading: PixelWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const PixelListTile(
            leading: PixelWorkMark(state: RawWorkState.waiting),
            title: Text('index.pdf'),
          ),
          PixelButton.primary(
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}
```
