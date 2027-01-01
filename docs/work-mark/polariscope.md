# Work mark in Polariscope

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/polariscope.md) when it is known how much is left.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view/polariscope.md) when a part of the page could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/polariscope.md) for a state that isn’t work, such as Draft or Paid.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Watch an upload

```dart
import 'dart:async';

import 'package:polariscope_ui/polariscope_ui.dart';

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
          const PolariscopeListTile(
            leading: PolariscopeWorkMark(state: RawWorkState.done),
            title: Text('cover.jpg'),
          ),
          PolariscopeListTile(
            leading: PolariscopeWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const PolariscopeListTile(
            leading: PolariscopeWorkMark(state: RawWorkState.waiting),
            title: Text('index.pdf'),
          ),
          PolariscopeButton.primary(
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: WatchUpload()),
  ),
);
```

## Parameters

- `state`: Whether the work waits, runs, needs the user, is paused, is done or has failed.
- `semanticLabel`: The name for a screen reader; the state in the app's language when null.

API: [PolariscopeWorkMark](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeWorkMark-class.html)

## Shared behaviour

- **Keyboard and focus.** The mark takes no focus. What can be done about its state is a button beside it.
- **Screen readers.** The mark says its state in the language of the app, such as "Failed", with the words of its row.
- **Colour.** Each state has a shape of its own, so the six are told apart without colour.
- **Motion.** With Reduce Motion a working mark stands still.
