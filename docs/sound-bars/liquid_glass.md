# Sound bars in Liquid Glass

Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself.

**Use them** for a voice message, a memo or a podcast.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/liquid_glass.md) for a value people set, such as the volume.
- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/liquid_glass.md) for how much of a task is left.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Play a voice message

```dart
import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
    child: Row(
      spacing: 12,
      children: [
        GlassButton.round(
          diameter: 36,
          semanticLabel: player != null ? 'Pause' : 'Play',
          onPressed: playOrPause,
          icon: GlassSwap.symbol(
            value: player != null,
            builder: (context, playing) => Icon(
              playing ? CupertinoIcons.pause_fill : CupertinoIcons.play_fill,
              size: 16,
            ),
          ),
        ),
        Expanded(
          child: GlassSoundBars(
            levels: levels,
            position: position,
            duration: length,
            onSeek: (to) => setState(() => position = to),
          ),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: PlayMessage()),
  ),
);
```

## Parameters

- `levels`: How loud it is through its length, each from 0 to 1, as many as there are.
- `position`: How far it has played.
- `duration`: How long it is.
- `onSeek`: Told where to play from; it can't be moved through when null.
- `height`: How high the loudest bar is.
- `color`: The colour of the bars that have played.
- `aheadColor`: The colour of the bars still to come.

API: [GlassSoundBars](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassSoundBars-class.html)

## Shared behaviour

- **Keyboard and focus.** The bars are one Tab stop. The arrow keys move through the message; Home and End go to its start and its end.
- **Screen readers.** They are read as a slider, "Voice message", with the time played and the whole length.
- **Motion.** With Reduce Motion the bars change their size at once.
- **Direction and type.** In right-to-left text the message plays from the right. As many bars are drawn as fit the width.
