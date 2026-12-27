# Work mark

A work mark says how a piece of work stands: waiting, working, needs you, paused, done or failed. It is small enough for a list row, a timeline, a button or a tag.

**Use it** where several things go on beside each other, such as files being sent.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress.md) when it is known how much is left.
- [Status view](https://wenkaifan0720.github.io/flutter_design_systems/docs/status-view.md) when a part of the page could not be shown.
- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag.md) for a state that isn’t work, such as Draft or Paid.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/work-mark/cupertino.md).

## Watch an upload

```dart
import 'dart:async';

import 'package:appliance_ui/appliance_ui.dart';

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
          const ApplianceListTile(
            leading: ApplianceWorkMark(state: RawWorkState.done),
            title: Text('cover.jpg'),
          ),
          ApplianceListTile(
            leading: ApplianceWorkMark(state: chapter),
            title: const Text('chapter.pdf'),
          ),
          const ApplianceListTile(
            leading: ApplianceWorkMark(state: RawWorkState.waiting),
            title: Text('index.pdf'),
          ),
          ApplianceButton.filled(
            onPressed: chapter == RawWorkState.failed ? tryAgain : null,
            child: const Text('Try again'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: WatchUpload()),
  ),
);
```

## Parameters

- `state`: Waiting, working, needs you, paused, done or failed.
- `semanticLabel`: What a screen reader says in place of the state.

API: [ApplianceWorkMark](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceWorkMark-class.html)

## Shared behaviour

- **Keyboard and focus.** The mark takes no focus. What can be done about its state is a button beside it.
- **Screen readers.** The mark says its state in the language of the app, such as "Failed", with the words of its row.
- **Colour.** Each state has a shape of its own, so the six are told apart without colour.
- **Motion.** With Reduce Motion a working mark stands still.
