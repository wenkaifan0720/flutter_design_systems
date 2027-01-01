/// A film and a sound that run on a clock.
library;

import 'dart:async';

import 'package:minimal_ui/minimal_ui.dart';

/// The controls of a video, or those of a sound.
class KitPlayerDemo extends StatefulWidget {
  /// Controls of a video, or of a sound with [isSound].
  const KitPlayerDemo({super.key, this.isSound = false});

  /// Whether it is a sound.
  final bool isSound;

  @override
  State<KitPlayerDemo> createState() => _KitPlayerDemoState();
}

class _KitPlayerDemoState extends State<KitPlayerDemo> {
  static const _length = Duration(minutes: 9, seconds: 8);

  Timer? _clock;
  Duration _position = const Duration(minutes: 3, seconds: 2);
  double _speed = 1, _volume = 1;
  String? _subtitle;

  RawPlayback get _playback => RawPlayback(
    position: _position,
    duration: _length,
    loaded: const Duration(minutes: 5),
    isPlaying: _clock != null,
    speed: _speed,
    volume: _volume,
  );

  void _play() => setState(() {
    _clock ??= Timer.periodic(const Duration(milliseconds: 250), (_) {
      setState(
        () => _position += Duration(milliseconds: (250 * _speed).round()),
      );
      if (_position < _length) return;
      _position = _length;
      _pause();
    });
  });

  void _pause() => setState(() {
    _clock?.cancel();
    _clock = null;
  });

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.isSound
      ? MinimalAudioControls(
          playback: _playback,
          onPlay: _play,
          onPause: _pause,
          onSeek: (to) => setState(() => _position = to),
          onSpeedChanged: (to) => setState(() => _speed = to),
        )
      : MinimalVideoControls(
          playback: _playback,
          onPlay: _play,
          onPause: _pause,
          onSeek: (to) => setState(() => _position = to),
          onSpeedChanged: (to) => setState(() => _speed = to),
          onVolumeChanged: (to) => setState(() => _volume = to),
          onFullScreenChanged: (_) {},
          onSubtitleChanged: (to) => setState(() => _subtitle = to),
          subtitle: _subtitle,
          subtitles: const [RawPlayerTrack('en', label: 'English')],
          caption: _subtitle == null ? null : 'We open at eight.',
          chapters: const [
            RawPlayerChapter(Duration.zero, label: 'Before sunrise'),
            RawPlayerChapter(Duration(minutes: 4), label: 'The harbour'),
            RawPlayerChapter(Duration(minutes: 7), label: 'Breakfast'),
          ],
          child: const AspectRatio(aspectRatio: 16 / 9),
        );
}
