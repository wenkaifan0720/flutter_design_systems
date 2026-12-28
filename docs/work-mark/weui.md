# Work mark in WeUI

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/weui.md) when it is known how much is left.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/weui.md) when a part of the page could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/weui.md) for a state that isn’t work, such as Draft or Paid.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Watch an upload

The states are told apart by their shape and not only by colour.

```dart
import 'dart:async';

import 'package:we_design_ui/we_design_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  WeTaskState chapter = WeTaskState.failed;

  void tryAgain() {
    setState(() => chapter = WeTaskState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = WeTaskState.done),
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
        children: [
          const WeListTile(
            leading: WeTaskMark(state: WeTaskState.done),
            title: Text('cover.jpg'),
          ),
          WeListTile(
            leading: WeTaskMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const WeListTile(
            leading: WeTaskMark(state: WeTaskState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 14, top: 12),
            child: WeButton(
              onPressed: chapter == WeTaskState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: WatchUpload()),
  ),
);
```

## Parameters

- `state`: Where the work stands.
- `size`: Its side, at the reader's normal text size; it grows with the text.
- `semanticLabel`: What a screen reader hears; null: the state in words; empty: nothing.

API: [WeTaskMark](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeTaskMark-class.html)

## Shared behaviour

- **Keyboard and focus.** The mark takes no focus. What can be done about its state is a button beside it.
- **Screen readers.** The mark says its state in the language of the app, such as "Failed", with the words of its row.
- **Colour.** Each state has a shape of its own, so the six are told apart without colour.
- **Motion.** With Reduce Motion a working mark stands still.
