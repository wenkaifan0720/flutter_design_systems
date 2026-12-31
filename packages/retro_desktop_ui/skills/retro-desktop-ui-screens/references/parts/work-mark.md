# Work mark: `RetroDesktopWorkMark`

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [`RetroDesktopLinearProgressIndicator`](linear-progress.md) when it is known how much is left.
- [`RetroDesktopStatusView`](status-view.md) when a part of the page could not be shown.
- [`RetroDesktopTag`](tag.md) for a state that isn’t work, such as Draft or Paid.

## How it is made

`RetroDesktopWorkMark(…)`

- `required RawWorkState state`: Whether the work waits, runs, needs the user, is paused, is done or has failed.
- `double size = 16`: Its width and height; it grows with the text.
- `String? semanticLabel`: The name for a screen reader; null says the state in the app's language, and an empty text says nothing.

## Its pieces

`RawWorkState`: `waiting`, `working`, `needsYou`, `paused`, `done`, `failed`

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopListTile`](list-row.md).

## Watch an upload

One file is done, one failed and one waits. Try the failed one again and watch its mark change.

```dart
import 'dart:async';

import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
        spacing: 12,
        children: [
          const RetroDesktopListTile(
            leading: RetroDesktopWorkMark(state: RawWorkState.done),
            title: Text('cover.jpg'),
          ),
          RetroDesktopListTile(
            leading: RetroDesktopWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const RetroDesktopListTile(
            leading: RetroDesktopWorkMark(state: RawWorkState.waiting),
            title: Text('index.pdf'),
          ),
          RetroDesktopButton(
            const Text('Try again'),
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
          ),
        ],
      ),
    ),
  );
}
```
