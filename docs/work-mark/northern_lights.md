# Work mark in Northern Lights

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/northern_lights.md) when it is known how much is left.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/northern_lights.md) when a part of the page could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/northern_lights.md) for a state that isn’t work, such as Draft or Paid.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Watch an upload

Only the working mark has moving light. The others are told apart by their shape.

```dart
import 'dart:async';

import 'package:northern_lights_ui/northern_lights_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  AuroraWorkState chapter = AuroraWorkState.failed;

  void tryAgain() {
    setState(() => chapter = AuroraWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = AuroraWorkState.done),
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
          const AuroraListTile(
            leading: AuroraWorkMark(state: AuroraWorkState.done),
            title: Text('cover.jpg'),
          ),
          AuroraListTile(
            leading: AuroraWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const AuroraListTile(
            leading: AuroraWorkMark(state: AuroraWorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: AuroraButton(
              onPressed: chapter == AuroraWorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AuroraApp(
    home: Center(child: WatchUpload()),
  ),
);
```

## Parameters

- `state`: Waiting, working, needs you, paused, done or failed.
- `size`: The width and height of the mark.
- `semanticLabel`: What a screen reader says instead of the state.

API: [AuroraWorkMark](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraWorkMark-class.html)

## Shared behaviour

- **Keyboard and focus.** The mark takes no focus. What can be done about its state is a button beside it.
- **Screen readers.** The mark says its state in the language of the app, such as "Failed", with the words of its row.
- **Colour.** Each state has a shape of its own, so the six are told apart without colour.
- **Motion.** With Reduce Motion a working mark stands still.
