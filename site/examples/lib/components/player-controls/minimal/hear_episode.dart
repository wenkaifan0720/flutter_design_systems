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
