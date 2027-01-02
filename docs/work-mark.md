# Work mark

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress.md) when it is known how much is left.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view.md) when a part of the page could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag.md) for a state that isn’t work, such as Draft or Paid.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/cupertino.md).

## Watch an upload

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

- `state`: Whether the work waits, runs, needs the user, is paused, is done or has failed.
- `size`: The width and height.
- `semanticLabel`: The name for a screen reader; the state in the app's language when null.

API: [AntWorkMark](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntWorkMark-class.html)

## Shared behaviour

- **Keyboard and focus.** The mark takes no focus. What can be done about its state is a button beside it.
- **Screen readers.** The mark says its state in the language of the app, such as "Failed", with the words of its row.
- **Colour.** Each state has a shape of its own, so the six are told apart without colour.
- **Motion.** With Reduce Motion a working mark stands still.
