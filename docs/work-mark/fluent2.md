# Work mark in Fluent

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/fluent2.md) when it is known how much is left.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/fluent2.md) when a part of the page could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/fluent2.md) for a state that isn’t work, such as Draft or Paid.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Watch an upload

```dart
import 'dart:async';

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          const Fluent2ListItem(
            leading: Fluent2StatusGlyph.work(RawWorkState.done),
            title: Text('cover.jpg'),
          ),
          Fluent2ListItem(
            leading: Fluent2StatusGlyph.work(chapter),
            title: const Text('chapter.pdf'),
          ),
          const Fluent2ListItem(
            leading: Fluent2StatusGlyph.work(RawWorkState.waiting),
            title: Text('index.pdf'),
          ),
          Fluent2Button(
            appearance: Fluent2ButtonAppearance.primary,
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: WatchUpload()),
  ),
);
```

## Parameters

- `work`: The state of the work; null when it shows `status`.
- `semanticLabel`: The name for a screen reader; when null `label`, or else the state.

API: [Fluent2StatusGlyph](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2StatusGlyph-class.html)

## Shared behaviour

- **Keyboard and focus.** The mark takes no focus. What can be done about its state is a button beside it.
- **Screen readers.** The mark says its state in the language of the app, such as "Failed", with the words of its row.
- **Colour.** Each state has a shape of its own, so the six are told apart without colour.
- **Motion.** With Reduce Motion a working mark stands still.
