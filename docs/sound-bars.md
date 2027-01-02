# Sound bars

Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself.

**Use them** for a voice message, a memo or a podcast.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider.md) for a value people set, such as the volume.
- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress.md) for how much of a task is left.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/cupertino.md).

## Play a voice message

```dart
import 'dart:async';

import 'package:ant_design_ui/ant_design_ui.dart';

class PlayMessage extends StatefulWidget {
  const PlayMessage({super.key});
  @override
  State<PlayMessage> createState() => _PlayMessageState();
}

class _PlayMessageState extends State<PlayMessage> {
  static const length = Duration(seconds: 12);
  static const levels = [
    .2, .5, .8, .4, .6, .9, .7, .3, .2, .1, .4, .7, .9, .6, .5, .8, .4, .2, //
    .1, .3, .6, .8, .5, .7, .9, .4, .3, .6, .2, .1, .5, .7, .4, .3, .2, .1,
  ];
  Timer? player;
  Duration position = Duration.zero;

  void playOrPause() => setState(() {
    if (player != null) return stop();
    player = Timer.periodic(const Duration(milliseconds: 50), (_) {
      setState(() {
        position += const Duration(milliseconds: 50);
        if (position < length) return;
        position = Duration.zero;
        stop();
      });
    });
  });

  void stop() {
    player?.cancel();
    player = null;
  }

  @override
  void dispose() {
    stop();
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
          Row(
            spacing: 12,
            children: [
              AntButton.icon(
                icon: AntSwap(
                  value: player != null,
                  builder: (context, playing) => AntIcon(
                    playing
                        ? AntIcons.pauseOutlined
                        : AntIcons.caretRightOutlined,
                  ),
                ),
                semanticLabel: player != null ? 'Pause' : 'Play',
                onPressed: playOrPause,
              ),
              Expanded(
                child: AntSoundBars(
                  levels: levels,
                  position: position,
                  duration: length,
                  onSeek: (to) => setState(() => position = to),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: PlayMessage()),
  ),
);
```

## Parameters

- `levels`: How loud the sound is, from its start to its end, each from 0 to 1.
- `position`: The current position of the player.
- `duration`: The length of the sound.
- `onSeek`: Called with the new position; null means it can't be changed.
- `semanticLabel`: The name for a screen reader; "Voice message" or "Recording" in the app's language when null.

API: [AntSoundBars](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSoundBars-class.html)

## Shared behaviour

- **Keyboard and focus.** The bars are one Tab stop. The arrow keys move through the message; Home and End go to its start and its end.
- **Screen readers.** They are read as a slider, "Voice message", with the time played and the whole length.
- **Motion.** With Reduce Motion the bars change their size at once.
- **Direction and type.** In right-to-left text the message plays from the right. As many bars are drawn as fit the width.
