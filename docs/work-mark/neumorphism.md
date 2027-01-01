# Work mark in Neumorphism

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/neumorphism.md) when it is known how much is left.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/neumorphism.md) when a part of the page could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/neumorphism.md) for a state that isn’t work, such as Draft or Paid.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Watch an upload

```dart
import 'dart:async';

import 'package:neumorphism_ui/neumorphism_ui.dart';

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
          const NeumorphicListTile(
            leading: NeumorphicWorkMark(state: RawWorkState.done),
            title: Text('cover.jpg'),
          ),
          NeumorphicListTile(
            leading: NeumorphicWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const NeumorphicListTile(
            leading: NeumorphicWorkMark(state: RawWorkState.waiting),
            title: Text('index.pdf'),
          ),
          NeumorphicButton.filled(
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: WatchUpload()),
  ),
);
```

## Parameters

- `state`: Whether the work waits, runs, needs the user, is paused, is done or has failed.
- `semanticLabel`: The name for a screen reader; null says the state in the user's language, and an empty text says nothing.

API: [NeumorphicWorkMark](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicWorkMark-class.html)

## Shared behaviour

- **Keyboard and focus.** The mark takes no focus. What can be done about its state is a button beside it.
- **Screen readers.** The mark says its state in the language of the app, such as "Failed", with the words of its row.
- **Colour.** Each state has a shape of its own, so the six are told apart without colour.
- **Motion.** With Reduce Motion a working mark stands still.
