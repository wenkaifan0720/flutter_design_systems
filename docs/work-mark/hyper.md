# Work mark in HyperOS

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/hyper.md) when it is known how much is left.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/hyper.md) when a part of the page could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/hyper.md) for a state that isn’t work, such as Draft or Paid.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Watch an upload

Only the working mark moves. The others are told apart by their shape.

```dart
import 'dart:async';

import 'package:hyper_design_ui/hyper_design_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  HyperWorkState chapter = HyperWorkState.failed;

  void tryAgain() {
    setState(() => chapter = HyperWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = HyperWorkState.done),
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
          HyperListGroup(
            children: [
              const HyperListTile(
                leading: HyperWorkMark(state: HyperWorkState.done),
                title: Text('cover.jpg'),
              ),
              HyperListTile(
                leading: HyperWorkMark(state: chapter),
                title: const Text('chapter.pdf'),
              ),
              const HyperListTile(
                leading: HyperWorkMark(state: HyperWorkState.waiting),
                title: Text('index.pdf'),
              ),
            ],
          ),
          HyperButton(
            onPressed: chapter == HyperWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: WatchUpload()),
  ),
);
```

## Parameters

- `state`: The state.
- `size`: Its size with the normal text size.
- `semanticLabel`: The name for a screen reader; null reads the state, and an empty text reads nothing.
- `style`: Its style, over `HyperThemeData.workMarkStyle`: the circle (`RawStyle.backgroundColor`) and the sign in it (`RawStyle.foregroundColor`).

API: [HyperWorkMark](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperWorkMark-class.html)

## Shared behaviour

- **Keyboard and focus.** The mark takes no focus. What can be done about its state is a button beside it.
- **Screen readers.** The mark says its state in the language of the app, such as "Failed", with the words of its row.
- **Colour.** Each state has a shape of its own, so the six are told apart without colour.
- **Motion.** With Reduce Motion a working mark stands still.
