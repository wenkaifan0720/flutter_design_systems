# Sound bars in HyperOS

Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself.

**Use them** for a voice message, a memo or a podcast.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/hyper.md) for a value people set, such as the volume.
- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/hyper.md) for how much of a task is left.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Play a voice message

The part that has played is in the accent, the rest is grey.

```dart
import 'dart:async';

import 'package:hyper_design_ui/hyper_design_ui.dart';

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
              HyperIconButton(
                icon: HyperSwap(
                  value: player != null,
                  builder: (context, playing) =>
                      HyperIcon(playing ? HyperIcons.pause : HyperIcons.play),
                ),
                semanticLabel: player != null ? 'Pause' : 'Play',
                onPressed: playOrPause,
              ),
              Expanded(
                child: HyperSoundBars(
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
  const HyperApp(
    home: Center(child: PlayMessage()),
  ),
);
```

## Parameters

- `levels`: How loud the sound is over its length, from 0 to 1.
- `position`: How much has been played.
- `duration`: How long the sound is.
- `onSeek`: Called with the place to play from; null: it can't be changed.
- `semanticLabel`: The name for a screen reader; null says that it is a voice message or a recording, in the app's language.
- `style`: Its style, over `HyperThemeData.soundBarsStyle`: the bars that were played (`RawStyle.foregroundColor`) and the others (`RawStyle.backgroundColor`).

API: [HyperSoundBars](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperSoundBars-class.html)

## Shared behaviour

- **Keyboard and focus.** The bars are one Tab stop. The arrow keys move through the message; Home and End go to its start and its end.
- **Screen readers.** It is a slider named "Voice message" that says the time played and the whole length.
- **Motion.** The bars take their new size at once with Reduce Motion.
- **Direction and type.** In right-to-left text the message plays from the right. As many bars are drawn as fit the width.
