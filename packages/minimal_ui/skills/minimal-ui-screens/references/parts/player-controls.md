# Player controls: `MinimalVideoControls`

Player controls are what people press to play a video or a sound: play and pause, a line to move along, steps back and on, speed, loudness, subtitles, chapters and the whole window. They play nothing themselves. Your app gives them the position of its player, such as video_player, media_kit or just_audio, and does what people ask for.

**Use them** over a film, a lecture or a recorded meeting, and for a podcast or a song.

**Use instead:**

- [`MinimalSoundBars`](sound-bars.md) for a short voice message, whose loudness shows where somebody speaks.
- [`MinimalMedia`](media.md) for a picture.

## How it is made

`MinimalVideoControls(…)`

- `required RawPlayback playback`: Where your player is.
- `required VoidCallback onPlay`: Called to play.
- `required VoidCallback onPause`: Called to pause.
- `ValueChanged<Duration>? onSeek`: Called to go to a position, once when people let go of the line.
- `ValueChanged<double>? onSpeedChanged`: Called to play at another speed.
- `ValueChanged<double>? onVolumeChanged`: Called to play louder or quieter, from 0 to 1.
- `ValueChanged<bool>? onFullScreenChanged`: Called after the picture has filled the window, and after it is back.
- `ValueChanged<String?>? onSubtitleChanged`: Called with the id of the `subtitles` to show, or null for none.
- `String? subtitle`: The id of the subtitles that are shown; null for none.
- `List<RawPlayerTrack> subtitles = const []`: The subtitles to choose from.
- `String? caption`: What the subtitles say now.
- `List<RawPlayerChapter> chapters = const []`: The chapters, in order.
- `Widget Function(BuildContext, Duration)? previewBuilder`: Builds a small picture of a moment, over the line where people point.
- `List<Widget> actions = const []`: Buttons of your app, such as one to cast, in the upper corner.
- `String? errorText`: What went wrong, in place of the controls in the middle.
- `VoidCallback? onRetry`: Called by the button "Try again" under `errorText`; null for no button.
- `Duration back = const Duration(seconds: 10)`: How far one step back goes.
- `Duration forward = const Duration(seconds: 10)`: How far one step on goes.
- `Duration? hidesAfter = const Duration(seconds: 3)`: How long the controls stay after people last did something; null keeps them.
- `String? semanticLabel`: The name for a screen reader, such as the title; null says "Video".
- `required Widget child`: The picture, in an `AspectRatio`.

## Its pieces

`MinimalAudioControls(…)`: The controls of a sound, such as a podcast or a song: play, a line to move along, steps back and on, speed and loudness.

- `required RawPlayback playback`: Where your player is.
- `required VoidCallback onPlay`: Called to play.
- `required VoidCallback onPause`: Called to pause.
- `ValueChanged<Duration>? onSeek`: Called to go to a position, once when people let go of the line.
- `ValueChanged<double>? onSpeedChanged`: Called to play at another speed.
- `ValueChanged<double>? onVolumeChanged`: Called to play louder or quieter, from 0 to 1.
- `VoidCallback? onPrevious`: Called for the song or the episode before this one.
- `VoidCallback? onNext`: Called for the next song or episode.
- `Duration back = const Duration(seconds: 15)`: How far one step back goes.
- `Duration forward = const Duration(seconds: 30)`: How far one step on goes.
- `String? semanticLabel`: The name for a screen reader, such as the title; null says "Audio".

`RawPlayback(…)`: Where a player is and what it does, for `RawPlayerControls`.

- `required Duration position`: How far it has played.
- `required Duration duration`: How long it is: zero while your player doesn't know yet, and null for something live.
- `Duration? loaded`: Up to where it is loaded; null if your player doesn't say.
- `required bool isPlaying`: Whether it plays, also while it waits for more to load.
- `bool isWaiting = false`: Whether it waits for more to load.
- `double speed = 1`: How fast it plays; 1 is as it was recorded.
- `double volume = 1`: How loud it is, from 0 to 1.

`RawPlayback.live(…)`: Something as it happens, such as a radio. Without `position`, `duration`, `loaded`, `speed`.

`RawPlayerChapter(start, …)`: A chapter, for `RawPlayerControls.chapters`.

- `Duration start`: Where it begins.
- `required String label`: Its name.

`RawPlayerTrack(id, …)`: The subtitles in one language, for `RawPlayerControls.subtitles`.

- `String id`: What your app knows them by, such as a language ("en").
- `required String label`: The name that people read, in its own language ("English").

Used with it: [`MinimalCard`](card.md).

## Watch a recording

Play it and wait three seconds: the controls go away. Move the mouse, or tap, and they are back. Point at the line to see the time and the chapter there. Then press F: the picture fills the window of your app, here the preview. Escape leads back. This example runs a clock and plays nothing.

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
```

## Hear an episode

Go 30 seconds on, then make it faster. Press the length to see the time that is left. In a narrow place the line stands above the buttons.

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
```
