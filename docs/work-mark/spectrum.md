# Work mark in Adobe Spectrum

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/spectrum.md) when it is known how much is left.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/spectrum.md) when a part of the page could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/spectrum.md) for a state that isn’t work, such as Draft or Paid.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Watch an upload

The states are told apart by their shape and not only by colour.

```dart
import 'dart:async';

import 'package:spectrum_ui/spectrum_ui.dart';

class WatchUpload extends StatefulWidget {
  const WatchUpload({super.key});
  @override
  State<WatchUpload> createState() => _WatchUploadState();
}

class _WatchUploadState extends State<WatchUpload> {
  Timer? upload;
  SpectrumWorkState chapter = SpectrumWorkState.failed;

  void tryAgain() {
    setState(() => chapter = SpectrumWorkState.working);
    upload = Timer(
      const Duration(seconds: 2),
      () => setState(() => chapter = SpectrumWorkState.done),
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
          const SpectrumListTile(
            leading: SpectrumWorkMark(state: SpectrumWorkState.done),
            title: Text('cover.jpg'),
          ),
          SpectrumListTile(
            leading: SpectrumWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const SpectrumListTile(
            leading: SpectrumWorkMark(state: SpectrumWorkState.waiting),
            title: Text('index.pdf'),
          ),
          // Lines up with the rows.
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 10),
            child: SpectrumButton(
              onPressed: chapter == SpectrumWorkState.failed ? tryAgain : null,
              child: const Text('Try again'),
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: WatchUpload()),
  ),
);
```

## Parameters

- `state`: Waiting, working, needs you, paused, done or failed.
- `size`: The width and height of the mark.
- `semanticLabel`: What a screen reader says instead of the state.

API: [SpectrumWorkMark](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumWorkMark-class.html)

## Shared behaviour

- **Keyboard and focus.** The mark takes no focus. What can be done about its state is a button beside it.
- **Screen readers.** The mark says its state in the language of the app, such as "Failed", with the words of its row.
- **Colour.** Each state has a shape of its own, so the six are told apart without colour.
- **Motion.** With Reduce Motion a working mark stands still.
