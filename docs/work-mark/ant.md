# Work mark in Ant Design

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/ant.md) when it is known how much is left.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/ant.md) when a part of the page could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/ant.md) for a state that isn’t work, such as Draft or Paid.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Watch an upload

The states are told apart by their shape and not only by colour.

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

void main() => runApp(
  const AntApp(
    home: Center(child: WatchUpload()),
  ),
);
```

## Parameters

- `state`: Where the work stands.
- `size`: Its side, at the reader's normal text size; it grows with the text.
- `semanticLabel`: What a screen reader hears; null: the state in words; empty: nothing.

API: [AntWorkMark](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntWorkMark-class.html)

## Shared behaviour

- **Keyboard and focus.** The mark takes no focus. What can be done about its state is a button beside it.
- **Screen readers.** The mark says its state in the language of the app, such as "Failed", with the words of its row.
- **Colour.** Each state has a shape of its own, so the six are told apart without colour.
- **Motion.** With Reduce Motion a working mark stands still.
