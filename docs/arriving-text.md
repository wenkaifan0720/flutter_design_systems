# Arriving text

Arriving text shows words as they come in, without moving what is already there.

**Use it** for words that are still being spoken or written, such as live captions. Words that are ready when the page opens are plain text.

**Use instead:**

- [Skeleton](https://wenkaifan0720.github.io/flutter_design_systems/docs/skeleton.md) while nothing has come yet.
- [Chat bubble](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble.md) for a message that arrives whole.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/cupertino.md).

## Read live captions

```dart
import 'dart:async';
import 'dart:math';

import 'package:ant_design_ui/ant_design_ui.dart';

class ReadCaptions extends StatefulWidget {
  const ReadCaptions({super.key});
  @override
  State<ReadCaptions> createState() => _ReadCaptionsState();
}

class _ReadCaptionsState extends State<ReadCaptions> {
  static const words =
      'The ferry leaves from pier four at ten past six. '
      'Please have your ticket ready, and keep to the left on the stairs.';
  Timer? speaker;
  int come = 0;

  void listen() {
    speaker?.cancel();
    setState(() => come = 0);
    speaker = Timer.periodic(const Duration(milliseconds: 160), (speaker) {
      setState(() => come = min(come + 6, words.length));
      if (come == words.length) speaker.cancel();
    });
  }

  @override
  void dispose() {
    speaker?.cancel();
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
          AntArrivingText(words.substring(0, come), done: come == words.length),
          AntButton(
            onPressed: listen,
            child: Text(come == 0 ? 'Listen' : 'Listen again'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: ReadCaptions()),
  ),
);
```

## Parameters

- `text`: The text so far.
- `done`: Whether the text is complete.
- `isNew`: Whether the first words fade in too, for a paragraph that follows another.
- `textStyle`: The text style, over the `DefaultTextStyle`.

API: [AntArrivingText](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntArrivingText-class.html)

## Shared behaviour

- **Keyboard and focus.** The text takes no focus. Stopping it is up to a button beside it.
- **Screen readers.** The text can be read at any time. It does not announce itself word by word: let the page say when it begins and when it has ended.
- **Motion.** With Reduce Motion the words are there at once.
- **Direction and type.** Words come in from the side reading starts. Give each paragraph a part of its own, so a finished one is never laid out again.
