# Work mark in Backlit

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/backlit.md) when it is known how much is left.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/backlit.md) when a part of the page could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/backlit.md) for a state that isn’t work, such as Draft or Paid.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Watch an upload

A light runs round the mark that is working. The others are told apart by their shape.

```dart
import 'dart:async';

import 'package:backlit_ui/backlit_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  BacklitWorkState chapter = BacklitWorkState.failed;

  void tryAgain() {
    setState(() => chapter = BacklitWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = BacklitWorkState.done),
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
          const BacklitListTile(
            leading: BacklitWorkMark(state: BacklitWorkState.done),
            title: Text('cover.jpg'),
          ),
          BacklitListTile(
            leading: BacklitWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const BacklitListTile(
            leading: BacklitWorkMark(state: BacklitWorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 14, top: 12),
            child: BacklitButton(
              onPressed: chapter == BacklitWorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: WatchUpload()),
  ),
);
```

## Parameters

- `state`: Waiting, working, needs you, paused, done or failed.
- `size`: The width and height of the mark.
- `semanticLabel`: What a screen reader says in place of the state; empty: nothing.

API: [BacklitWorkMark](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitWorkMark-class.html)

## Shared behaviour

- **Keyboard and focus.** The mark takes no focus. What can be done about its state is a button beside it.
- **Screen readers.** The mark says its state in the language of the app, such as "Failed", with the words of its row.
- **Colour.** Each state has a shape of its own, so the six are told apart without colour.
- **Motion.** With Reduce Motion a working mark stands still.
