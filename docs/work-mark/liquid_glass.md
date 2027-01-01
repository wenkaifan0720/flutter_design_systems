# Work mark in Liquid Glass

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/liquid_glass.md) when it is known how much is left.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/liquid_glass.md) when a part of the page could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/liquid_glass.md) for a state that isn’t work, such as Draft or Paid.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Watch an upload

```dart
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        children: [
          GlassListSection(
            children: [
              const GlassListRow(
                leading: GlassWorkMark(state: RawWorkState.done),
                title: Text('cover.jpg'),
              ),
              GlassListRow(
                leading: GlassWorkMark(state: chapter),
                title: const Text('chapter.pdf'),
              ),
              const GlassListRow(
                leading: GlassWorkMark(state: RawWorkState.waiting),
                title: Text('index.pdf'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GlassButton(
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: WatchUpload()),
  ),
);
```

## Parameters

- `state`: Where the work stands.
- `size`: How wide it is at the usual size of text, with which it grows; when null 20, or 16 with a Mac's sizes (`GlassDevice`).
- `semanticLabel`: What a screen reader hears; the state in words when null, and nothing when empty, for a mark beside words that say it.

API: [GlassWorkMark](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassWorkMark-class.html)

## Shared behaviour

- **Keyboard and focus.** The mark takes no focus. What can be done about its state is a button beside it.
- **Screen readers.** The mark says its state in the language of the app, such as "Failed", with the words of its row.
- **Colour.** Each state has a shape of its own, so the six are told apart without colour.
- **Motion.** With Reduce Motion a working mark stands still.
