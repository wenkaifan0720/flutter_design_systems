# Work mark in Nothing OS

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/nothing.md) when it is known how much is left.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/nothing.md) when a part of the page could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/nothing.md) for a state that isn’t work, such as Draft or Paid.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Watch an upload

The marks are told apart by their shape. With Reduce Motion none of them moves.

```dart
import 'dart:async';

import 'package:nothing_ui/nothing_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  NothingWorkState chapter = NothingWorkState.failed;

  void tryAgain() {
    setState(() => chapter = NothingWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = NothingWorkState.done),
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
          const NothingListTile(
            leading: NothingWorkMark(state: NothingWorkState.done),
            title: Text('cover.jpg'),
          ),
          NothingListTile(
            leading: NothingWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const NothingListTile(
            leading: NothingWorkMark(state: NothingWorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: NothingButton(
              onPressed: chapter == NothingWorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: WatchUpload()),
  ),
);
```

## Parameters

- `state`: Waiting, working, needs you, paused, done or failed.
- `size`: The width and height of the mark.
- `semanticLabel`: What a screen reader says instead of the state.

API: [NothingWorkMark](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingWorkMark-class.html)

## Shared behaviour

- **Keyboard and focus.** The mark takes no focus. What can be done about its state is a button beside it.
- **Screen readers.** The mark says its state in the language of the app, such as "Failed", with the words of its row.
- **Colour.** Each state has a shape of its own, so the six are told apart without colour.
- **Motion.** With Reduce Motion a working mark stands still.
