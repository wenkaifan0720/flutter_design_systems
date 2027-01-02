# Work mark in Mac OS 9

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/mac_os_9.md) when it is known how much is left.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/mac_os_9.md) when a part of the page could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/mac_os_9.md) for a state that isn’t work, such as Draft or Paid.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Watch an upload

```dart
import 'dart:async';

import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  MacOs9WorkState chapter = MacOs9WorkState.failed;

  void tryAgain() {
    setState(() => chapter = MacOs9WorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = MacOs9WorkState.done),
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
          const MacOs9ListTile(
            leading: MacOs9WorkMark(state: MacOs9WorkState.done),
            title: Text('cover.jpg'),
          ),
          MacOs9ListTile(
            leading: MacOs9WorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const MacOs9ListTile(
            leading: MacOs9WorkMark(state: MacOs9WorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4),
            child: MacOs9Button(
              onPressed: chapter == MacOs9WorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: WatchUpload()),
  ),
);
```

## Parameters

- `state`: Whether the work waits, runs, needs the user, is paused, is done or has failed.
- `semanticLabel`: The name for a screen reader; null reads the state, and an empty text reads nothing.
- `color`: The colour; null is the accent for done, red for failed and so on.

API: [MacOs9WorkMark](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9WorkMark-class.html)

## Shared behaviour

- **Keyboard and focus.** The mark takes no focus. What can be done about its state is a button beside it.
- **Screen readers.** The mark says its state in the language of the app, such as "Failed", with the words of its row.
- **Colour.** Each state has a shape of its own, so the six are told apart without colour.
- **Motion.** With Reduce Motion a working mark stands still.
