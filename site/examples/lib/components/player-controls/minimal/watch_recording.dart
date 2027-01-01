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
