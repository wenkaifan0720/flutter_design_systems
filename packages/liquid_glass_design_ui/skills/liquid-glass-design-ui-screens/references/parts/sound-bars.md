# Sound bars: `GlassSoundBars`

Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself.

**Use them** for a voice message, a memo or a podcast.

**Use instead:**

- [`GlassSlider`](slider.md) for a value people set, such as the volume.
- [`GlassProgressBar`](linear-progress.md) for how much of a task is left.

## How it is made

`GlassSoundBars(…)`

- `required List<double> levels`: How loud it is through its length, each from 0 to 1, as many as there are.
- `required Duration position`: How far it has played.
- `required Duration duration`: How long it is.
- `ValueChanged<Duration>? onSeek`: Told where to play from; it can't be moved through when null.
- `double height = 32`: How high the loudest bar is.
- `Color? color`: The colour of the bars that have played.
- `Color? aheadColor`: The colour of the bars still to come.
- `String? semanticLabel`: What a screen reader calls it; a voice message or a recording, in the app's language, when null.
- `Brightness? brightness`: Light or dark; null follows the platform.

`GlassSoundBars.recording(…)`: Sound coming in now, at `level`: a red bar comes in at the end ten times a second and the others move over. Also takes `required double level`. Without `levels`, `position`, `duration`, `onSeek`, `aheadColor`.

Used with it: [`GlassButton`](button.md), [`GlassSwap`](swap.md).

## Play a voice message

Play the message, then tap further along to move to that place. This example runs a clock and makes no sound.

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
```
