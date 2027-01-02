# Player controls in Minimal

Player controls are what people press to play a video or a sound: play and pause, a line to move along, steps back and on, speed, loudness, subtitles, chapters and the whole window. They play nothing themselves. Your app gives them the position of its player, such as video_player, media_kit or just_audio, and does what people ask for.

**Use them** over a film, a lecture or a recorded meeting, and for a podcast or a song.

**Use instead:**

- [Sound bars](https://wenkaifan0720.github.io/flutter_design_systems/docs/sound-bars/minimal.md) for a short voice message, whose loudness shows where somebody speaks.
- [Media with fallback](https://wenkaifan0720.github.io/flutter_design_systems/docs/media/minimal.md) for a picture.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Watch a recording

```dart
import 'dart:async';

import 'package:minimal_ui/minimal_ui.dart';

class WatchRecording extends StatefulWidget {
  const WatchRecording({super.key});
  @override
  State<WatchRecording> createState() => _WatchRecordingState();
}

class _WatchRecordingState extends State<WatchRecording> {
  static const length = Duration(minutes: 3);
  static const chapters = [
    RawPlayerChapter(Duration.zero, label: 'Hello'),
    RawPlayerChapter(Duration(seconds: 50), label: 'The new harbour'),
    RawPlayerChapter(Duration(minutes: 2), label: 'Questions'),
  ];
  static const lines = {
    'en': ['Good morning.', 'We open in May.', 'What does it cost?'],
    'de': ['Guten Morgen.', 'Wir öffnen im Mai.', 'Was kostet es?'],
  };

  // In your app this is a player, such as a VideoPlayerController.
  Timer? clock;
  Duration position = const Duration(seconds: 42);
  double speed = 1, volume = 1;
  String? language = 'en';

  void play() => setState(() {
    clock ??= Timer.periodic(const Duration(milliseconds: 200), (_) {
      setState(() => position += Duration(milliseconds: (200 * speed).round()));
      if (position < length) return;
      position = length;
      pause();
    });
  });

  void pause() => setState(() {
    clock?.cancel();
    clock = null;
  });

  @override
  void dispose() {
    clock?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chapter = chapters.lastIndexWhere((c) => c.start <= position);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: MinimalVideoControls(
        semanticLabel: 'The harbour, a talk',
        playback: RawPlayback(
          position: position,
          duration: length,
          loaded: const Duration(seconds: 110),
          isPlaying: clock != null,
          speed: speed,
          volume: volume,
        ),
        onPlay: play,
        onPause: pause,
        onSeek: (to) => setState(() => position = to),
        onSpeedChanged: (to) => setState(() => speed = to),
        onVolumeChanged: (to) => setState(() => volume = to),
        onFullScreenChanged: (fills) {},
        chapters: chapters,
        subtitles: const [
          RawPlayerTrack('en', label: 'English'),
          RawPlayerTrack('de', label: 'Deutsch'),
        ],
        subtitle: language,
        onSubtitleChanged: (to) => setState(() => language = to),
        caption: lines[language]?[chapter],
        // The picture of your player, such as VideoPlayer(controller).
        child: const AspectRatio(
          aspectRatio: 16 / 9,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFE8B98A),
                  Color(0xFF8A7B8F),
                  Color(0xFF2F4858),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: WatchRecording()),
  ),
);
```

## Hear an episode

```dart
import 'dart:async';

import 'package:minimal_ui/minimal_ui.dart';

class HearEpisode extends StatefulWidget {
  const HearEpisode({super.key});
  @override
  State<HearEpisode> createState() => _HearEpisodeState();
}

class _HearEpisodeState extends State<HearEpisode> {
  static const length = Duration(minutes: 44, seconds: 10);

  // In your app this is a player, such as an AudioPlayer.
  Timer? clock;
  Duration position = const Duration(minutes: 18, seconds: 40);
  double speed = 1;

  void play() => setState(() {
    clock ??= Timer.periodic(const Duration(milliseconds: 200), (_) {
      setState(() => position += Duration(milliseconds: (200 * speed).round()));
      if (position < length) return;
      position = length;
      pause();
    });
  });

  void pause() => setState(() {
    clock?.cancel();
    clock = null;
  });

  @override
  void dispose() {
    clock?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: MinimalCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Salt in the air', style: t.label),
            Text('Harbour voices, episode 12', style: t.caption),
            const SizedBox(height: 8),
            MinimalAudioControls(
              semanticLabel: 'Salt in the air',
              playback: RawPlayback(
                position: position,
                duration: length,
                isPlaying: clock != null,
                speed: speed,
              ),
              onPlay: play,
              onPause: pause,
              onSeek: (to) => setState(() => position = to),
              onSpeedChanged: (to) => setState(() => speed = to),
            ),
          ],
        ),
      ),
    );
  }
}

void main() => runApp(
  const MinimalApp(
    home: Center(child: HearEpisode()),
  ),
);
```

## Parameters

- `playback`: Where your player is.
- `onPlay`: Called to play.
- `onPause`: Called to pause.
- `onSeek`: Called to go to a position, once when people let go of the line.
- `onSpeedChanged`: Called to play at another speed.
- `onVolumeChanged`: Called to play louder or quieter, from 0 to 1.
- `onFullScreenChanged`: Called after the picture has filled the window, and after it is back.
- `onSubtitleChanged`: Called with the id of the `subtitles` to show, or null for none.
- `subtitle`: The id of the subtitles that are shown; null for none.
- `subtitles`: The subtitles to choose from.
- `caption`: What the subtitles say now.
- `chapters`: The chapters, in order.
- `previewBuilder`: Builds a small picture of a moment, over the line where people point.
- `actions`: Buttons of your app, such as one to cast, in the upper corner.
- `errorText`: What went wrong, in place of the controls in the middle.
- `onRetry`: Called by the button "Try again" under `errorText`; null for no button.
- `back`: How far one step back goes.
- `forward`: How far one step on goes.
- `hidesAfter`: How long the controls stay after people last did something; null keeps them.
- `semanticLabel`: The name for a screen reader, such as the title; null says "Video".
- `MinimalAudioControls.onPrevious`: Called for the song or the episode before this one.
- `MinimalAudioControls.onNext`: Called for the next song or episode.
- `MinimalAudioControls.back`: How far one step back goes.
- `MinimalAudioControls.forward`: How far one step on goes.

API: [MinimalVideoControls](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalVideoControls-class.html)

## Shared behaviour

- **Mouse and touch.** A click on the picture plays or pauses, and a double click fills the window. A tap shows or hides the controls, and two taps at the left or right go ten seconds back or on.
- **Keyboard and focus.** After a click, or with Tab, the keys are those of players in a browser: Space or K plays, the left and right arrows go five seconds and J and L ten, the up and down arrows change the loudness, M mutes, C shows subtitles, F fills the window, and 0 to 9 go to a tenth of the film. What a key did is shown for a moment.
- **Screen readers.** The player has a name, the line says the position and the length, and what a key did is said. The controls stay while a screen reader is on.
- **Motion.** With Reduce Motion the controls come and go at once.
- **Direction and type.** The line runs from left to right in every language, as in other players. Large text moves what has no room into one menu. Subtitles grow with the text.
