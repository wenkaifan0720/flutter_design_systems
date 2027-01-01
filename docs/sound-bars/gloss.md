# Sound bars in Gloss

Sound bars draw how loud a recording is from moment to moment, fill up as it plays, and take the reader to any place in it. The part plays and records nothing itself.

**Use them** for a voice message, a memo or a podcast.

**Use instead:**

- [Slider](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/gloss.md) for a value people set, such as the volume.
- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/gloss.md) for how much of a task is left.

Package: [`gloss_ui`](https://pub.dev/packages/gloss_ui), added with `flutter pub add gloss_ui`. Setup, styles and palettes: [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss.md).

## Play a voice message

```dart
import 'dart:async';

import 'package:gloss_ui/gloss_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
              GlossIconButton(
                tooltip: player != null ? 'Pause' : 'Play',
                onPressed: playOrPause,
                icon: GlossSwap(
                  value: player != null,
                  builder: (context, playing) =>
                      Icon(playing ? LucideIcons.pause : LucideIcons.play),
                ),
              ),
              Expanded(
                child: GlossSoundBars(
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
  const GlossApp(
    home: Center(child: PlayMessage()),
  ),
);
```

## Parameters

- `levels`: How loud it is over its length, each 0 to 1.
- `position`: How far it has played.
- `duration`: How long the whole message is.
- `onSeek`: Called with the place to play from; null doesn't allow moving through it.

API: [GlossSoundBars](https://pub.dev/documentation/gloss_ui/latest/gloss_ui/GlossSoundBars-class.html)

## Shared behaviour

- **Keyboard and focus.** The bars are one Tab stop. The arrow keys move through the message; Home and End go to its start and its end.
- **Screen readers.** They are read as a slider, "Voice message", with the time played and the whole length.
- **Motion.** With Reduce Motion the bars change their size at once.
- **Direction and type.** In right-to-left text the message plays from the right. As many bars are drawn as fit the width.
