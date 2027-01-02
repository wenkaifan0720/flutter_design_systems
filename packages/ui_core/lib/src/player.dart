/// Controls for a player of video or sound ([RawPlayerControls]).
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'internal/announce.dart';
import 'internal/back.dart';
import 'internal/browser_full_screen.dart';
import 'internal/flutter_portal.dart';
import 'internal/focus_visible.dart';
import 'internal/key_owner.dart';
import 'internal/open_surfaces.dart';
import 'internal/overlay_order.dart';
import 'internal/page_in_use.dart';
import 'internal/slider_track.dart';
import 'localizations.dart';
import 'slider.dart';

/// Where a player is and what it does, for [RawPlayerControls].
///
/// Make one from the player of your app each time it changes:
///
/// ```dart
/// const playback = RawPlayback(
///   position: Duration(seconds: 12),
///   duration: Duration(minutes: 4),
///   loaded: Duration(seconds: 40),
///   isPlaying: true,
/// );
/// ```
///
/// From the `VideoPlayerValue` of video_player, which a
/// [ValueListenableBuilder] gives you:
///
/// ```text
/// RawPlayback(
///   position: value.position,
///   duration: value.duration,
///   loaded: value.buffered.lastOrNull?.end,
///   isPlaying: value.isPlaying,
///   isWaiting: value.isBuffering || !value.isInitialized,
///   speed: value.playbackSpeed,
///   volume: value.volume,
/// )
/// ```
///
/// From an `AudioPlayer` of just_audio, built again by its `playerStateStream`,
/// its `durationStream` and its `positionStream`:
///
/// ```text
/// RawPlayback(
///   position: player.position,
///   duration: player.duration ?? Duration.zero,
///   loaded: player.bufferedPosition,
///   isPlaying: player.playing && player.processingState != ProcessingState.completed,
///   isWaiting: player.processingState == ProcessingState.buffering,
///   speed: player.speed,
///   volume: player.volume,
/// )
/// ```
///
/// From the `PlayerState` of media_kit:
///
/// ```text
/// RawPlayback(
///   position: state.position,
///   duration: state.duration,
///   loaded: state.buffer,
///   isPlaying: state.playing,
///   isWaiting: state.buffering,
///   speed: state.rate,
///   volume: state.volume / 100,
/// )
/// ```
///
/// {@category Data display}
@immutable
class RawPlayback {
  /// A film or a sound with an end.
  const RawPlayback({
    required this.position,
    required Duration this.duration,
    this.loaded,
    required this.isPlaying,
    this.isWaiting = false,
    this.speed = 1,
    this.volume = 1,
  });

  /// Something as it happens, such as a radio. It has no line and no times.
  const RawPlayback.live({
    required this.isPlaying,
    this.isWaiting = false,
    this.volume = 1,
  }) : position = Duration.zero,
       duration = null,
       loaded = null,
       speed = 1;

  /// How far it has played.
  final Duration position;

  /// How long it is: zero while your player doesn't know yet, and null for
  /// something live.
  final Duration? duration;

  /// Up to where it is loaded; null if your player doesn't say.
  final Duration? loaded;

  /// Whether it plays, also while it waits for more to load.
  final bool isPlaying;

  /// Whether it waits for more to load.
  final bool isWaiting;

  /// How fast it plays; 1 is as it was recorded.
  final double speed;

  /// How loud it is, from 0 to 1.
  final double volume;

  /// Whether it is live ([RawPlayback.live]).
  bool get isLive => duration == null;

  /// Whether it has stopped at its end.
  bool get isAtEnd {
    final end = duration;
    // A player stops up to a picture before the length it gave.
    return end != null &&
        end > Duration.zero &&
        !isPlaying &&
        end - position < const Duration(milliseconds: 250);
  }

  // Whether nothing but the place and what is loaded differs.
  bool _isSameBut(RawPlayback other) =>
      other.duration == duration &&
      other.isPlaying == isPlaying &&
      other.isWaiting == isWaiting &&
      other.speed == speed &&
      other.volume == volume &&
      other.isAtEnd == isAtEnd;

  @override
  bool operator ==(Object other) =>
      other is RawPlayback &&
      _isSameBut(other) &&
      other.position == position &&
      other.loaded == loaded;

  @override
  int get hashCode => Object.hash(
    position,
    duration,
    loaded,
    isPlaying,
    isWaiting,
    speed,
    volume,
  );

  @override
  String toString() =>
      'RawPlayback(${isLive ? 'live' : '$position of $duration'}'
      '${isPlaying ? ', playing' : ''}${isWaiting ? ', waiting' : ''}'
      '${speed == 1 ? '' : ', speed $speed'}'
      '${volume == 1 ? '' : ', volume $volume'})';
}

/// The subtitles in one language, for [RawPlayerControls.subtitles].
///
/// {@category Data display}
@immutable
class RawPlayerTrack {
  /// The subtitles [id], called [label].
  const RawPlayerTrack(this.id, {required this.label});

  /// What your app knows them by, such as a language ("en").
  final String id;

  /// The name that people read, in its own language ("English").
  final String label;

  @override
  bool operator ==(Object other) =>
      other is RawPlayerTrack && other.id == id && other.label == label;

  @override
  int get hashCode => Object.hash(id, label);
}

/// A chapter, for [RawPlayerControls.chapters].
///
/// {@category Data display}
@immutable
class RawPlayerChapter {
  /// The chapter that begins at [start], called [label].
  const RawPlayerChapter(this.start, {required this.label});

  /// Where it begins. It lasts until the next one.
  final Duration start;

  /// Its name.
  final String label;

  @override
  bool operator ==(Object other) =>
      other is RawPlayerChapter && other.start == start && other.label == label;

  @override
  int get hashCode => Object.hash(start, label);
}

/// What a [RawPlayerNotice] is about, for its icon.
///
/// {@category Data display}
enum RawPlayerNoticeKind {
  /// It plays again.
  play,

  /// It was paused.
  pause,

  /// It went back.
  back,

  /// It went on.
  forward,

  /// The sound is louder or quieter.
  volume,

  /// The sound is off.
  muted,

  /// The speed changed.
  speed,

  /// The subtitles changed.
  subtitle,

  /// Another chapter began.
  chapter,
}

/// What a key or a tap has just done, shown for a moment
/// ([RawPlayerDetails.notice]).
///
/// {@category Data display}
@immutable
class RawPlayerNotice {
  /// Made by the [RawPlayerControls].
  const RawPlayerNotice(this.kind, this.label);

  /// What it is about.
  final RawPlayerNoticeKind kind;

  /// What to show, such as "1.5×" or "20 seconds".
  final String label;
}

/// What [RawPlayerControls.controlsBuilder] gets to draw the controls.
///
/// A function is null where there is nothing for it to do, or your app gave no
/// callback for it: leave its button out.
///
/// {@category Data display}
class RawPlayerDetails {
  RawPlayerDetails._(this._state)
    : playback = _state.widget.playback,
      chapter = _state._chapter,
      showsControls = _state._showsControls,
      isFullScreen = _state._isFull,
      isWaiting = _state._waits,
      hasMouse = _state._hasMouse,
      showsTimeLeft = _state._showsTimeLeft,
      notice = _state._notice;

  final _RawPlayerControlsState _state;

  RawPlayerControls get _widget => _state.widget;

  /// Where the player is. The controls aren't built again when only the
  /// position moves: read that from [position].
  final RawPlayback playback;

  /// The position to show, which moves as it plays. While people drag along the
  /// line it is where they are, and until the player gets there.
  ValueListenable<Duration> get position => _state._position;

  /// The chapter at [position]; null without any.
  final RawPlayerChapter? chapter;

  /// Whether to show the controls. They can't be pressed or focused while this
  /// is false; fade them out.
  final bool showsControls;

  /// Whether the picture fills the window.
  final bool isFullScreen;

  /// Whether it has waited for so long that a ring should turn.
  final bool isWaiting;

  /// Whether there is a mouse, which wants smaller buttons and a slider for the
  /// sound.
  final bool hasMouse;

  /// Whether people want to see the time that is left in place of the length.
  final bool showsTimeLeft;

  /// What a key or a tap has just done, for a moment; else null.
  final RawPlayerNotice? notice;

  /// Whether the sound is off.
  bool get isMuted => playback.volume == 0;

  /// For the button that plays. Tab leads to it when the controls come back.
  FocusNode get playFocusNode => _state._play;

  /// Plays, or pauses. At the end it plays from the start.
  VoidCallback get playOrPause => _state._playOrPause;

  /// Goes back by [RawPlayerControls.back].
  VoidCallback? get skipBack =>
      _state._canSeek ? () => _state._skip(-_widget.back) : null;

  /// Goes on by [RawPlayerControls.forward].
  VoidCallback? get skipForward =>
      _state._canSeek ? () => _state._skip(_widget.forward) : null;

  /// Goes to a position.
  ValueChanged<Duration>? get seek => _state._canSeek ? _state._seek : null;

  /// The speeds to choose from ([RawPlayerControls.speeds]).
  List<double> get speeds => _widget.speeds;

  /// Plays at another speed, one of [speeds].
  ValueChanged<double>? get setSpeed =>
      playback.isLive ? null : _widget.onSpeedChanged;

  /// Makes it louder or quieter.
  ValueChanged<double>? get setVolume => _widget.onVolumeChanged;

  /// Turns the sound off, and on again as loud as before.
  VoidCallback? get toggleMute =>
      _widget.onVolumeChanged == null ? null : _state._toggleMute;

  /// Shows the subtitles with an id; null turns them off.
  ValueChanged<String?>? get setSubtitle =>
      _widget.subtitles.isEmpty ? null : _widget.onSubtitleChanged;

  /// Fills the window with the picture, or puts it back.
  VoidCallback? get toggleFullScreen =>
      _state._canFill ? _state._toggleFull : null;

  /// Goes to what comes before ([RawPlayerControls.onPrevious]).
  VoidCallback? get previous => _widget.onPrevious;

  /// Goes to what comes next ([RawPlayerControls.onNext]).
  VoidCallback? get next => _widget.onNext;

  /// Shows the time that is left, or the length again.
  VoidCallback get toggleTimeLeft => _state._toggleTimeLeft;

  /// A speed as people read it, such as "1.5×".
  String speedLabel(double speed) => _state._speedLabel(speed);

  @override
  String toString() => 'RawPlayerDetails($playback)';
}

/// The controls of a player of video or sound: play and pause, a line to move
/// along ([RawPlayerLine]), speed, sound, subtitles, chapters, full screen, and
/// all keys that people know from players in a browser.
///
/// It plays nothing. Give it the [playback] of your player, and do in the
/// callbacks what they ask for. What has no callback has no button and no key.
/// Over a picture ([child]) the controls go away while it plays and come back
/// with a move of the mouse, a tap or a key. Without a picture they stay.
///
/// ```dart
/// RawPlayerControls(
///   playback: playback,
///   onPlay: () {},
///   onPause: () {},
///   controlsBuilder: (context, details) => GestureDetector(
///     onTap: details.playOrPause,
///     child: Text(details.playback.isPlaying ? 'Pause' : 'Play'),
///   ),
///   child: const AspectRatio(aspectRatio: 16 / 9),
/// )
/// ```
///
/// {@category Data display}
class RawPlayerControls extends StatefulWidget {
  /// Controls for [playback], over [child] if there is a picture.
  const RawPlayerControls({
    super.key,
    required this.playback,
    required this.onPlay,
    required this.onPause,
    this.onSeek,
    this.onSpeedChanged,
    this.onVolumeChanged,
    this.onFullScreenChanged,
    this.onSubtitleChanged,
    this.onPrevious,
    this.onNext,
    this.subtitle,
    this.subtitles = const [],
    this.chapters = const [],
    this.speeds = const [0.5, 0.75, 1, 1.25, 1.5, 1.75, 2],
    this.back = const Duration(seconds: 10),
    this.forward = const Duration(seconds: 10),
    this.hidesAfter = const Duration(seconds: 3),
    this.hasError = false,
    this.semanticLabel,
    required this.controlsBuilder,
    this.overlayBuilder,
    this.child,
  });

  /// Where your player is.
  final RawPlayback playback;

  /// Called to play.
  final VoidCallback onPlay;

  /// Called to pause.
  final VoidCallback onPause;

  /// Called to go to a position, once when people let go of the line. Null for
  /// a player that can't.
  final ValueChanged<Duration>? onSeek;

  /// Called to play at another of the [speeds].
  final ValueChanged<double>? onSpeedChanged;

  /// Called to play louder or quieter, from 0 to 1.
  final ValueChanged<double>? onVolumeChanged;

  /// Called after the picture has filled the window, and after it is back at
  /// its place. Hide the phone's status bar here, turn the screen or ask the
  /// browser for its own full screen.
  ///
  /// The picture fills the window by itself and is the same widget there. The
  /// back button and Escape lead out, and so does leaving the browser's own full
  /// screen.
  final ValueChanged<bool>? onFullScreenChanged;

  /// Called with the id of the [subtitles] to show, or null for none.
  final ValueChanged<String?>? onSubtitleChanged;

  /// Called for what comes before in your app's list, such as a song.
  final VoidCallback? onPrevious;

  /// Called for what comes next in your app's list.
  final VoidCallback? onNext;

  /// The id of the subtitles that are shown; null for none.
  final String? subtitle;

  /// The subtitles to choose from.
  final List<RawPlayerTrack> subtitles;

  /// The chapters, in order.
  final List<RawPlayerChapter> chapters;

  /// The speeds to choose from, in order.
  final List<double> speeds;

  /// How far one step back goes.
  final Duration back;

  /// How far one step on goes.
  final Duration forward;

  /// How long the controls stay over a picture that plays after people last did
  /// something; null keeps them.
  ///
  /// They also stay while it is paused or waits, while a menu is open, a button
  /// has the keyboard's focus or the pointer on it, and with a screen reader.
  final Duration? hidesAfter;

  /// Whether the player has failed. The controls stay then.
  final bool hasError;

  /// The name for a screen reader, such as the title of the film. Null uses
  /// [RawWidgetsLocalizations.videoLabel], or
  /// [RawWidgetsLocalizations.audioLabel] without a picture.
  final String? semanticLabel;

  /// Builds the controls, over the whole picture.
  ///
  /// It isn't called again while only the position moves, if it is the same
  /// function: a method of your state, and not one written in its `build`.
  final Widget Function(BuildContext context, RawPlayerDetails details)
  controlsBuilder;

  /// Builds what is over the picture also without the controls: the subtitles,
  /// the ring while it waits and the [RawPlayerDetails.notice].
  final Widget Function(BuildContext context, RawPlayerDetails details)?
  overlayBuilder;

  /// The picture, in an [AspectRatio]; null for sound. Keep the widget from one
  /// build to the next, so that it isn't built with every move of the position.
  final Widget? child;

  @override
  State<RawPlayerControls> createState() => _RawPlayerControlsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawPlayback>('playback', playback))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPlay', onPlay))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPause', onPause))
      ..add(ObjectFlagProperty<ValueChanged<Duration>>.has('onSeek', onSeek))
      ..add(ObjectFlagProperty.has('onSpeedChanged', onSpeedChanged))
      ..add(ObjectFlagProperty.has('onVolumeChanged', onVolumeChanged))
      ..add(ObjectFlagProperty.has('onFullScreenChanged', onFullScreenChanged))
      ..add(ObjectFlagProperty.has('onSubtitleChanged', onSubtitleChanged))
      ..add(ObjectFlagProperty.has('onPrevious', onPrevious))
      ..add(ObjectFlagProperty.has('onNext', onNext))
      ..add(StringProperty('subtitle', subtitle, defaultValue: null))
      ..add(
        IterableProperty<String>(
          'subtitles',
          subtitles.map((t) => t.id),
          ifEmpty: null,
        ),
      )
      ..add(
        IterableProperty<String>(
          'chapters',
          chapters.map((c) => c.label),
          ifEmpty: null,
        ),
      )
      ..add(IterableProperty<double>('speeds', speeds))
      ..add(DiagnosticsProperty<Duration>('back', back))
      ..add(DiagnosticsProperty<Duration>('forward', forward))
      ..add(
        DiagnosticsProperty<Duration>(
          'hidesAfter',
          hidesAfter,
          ifNull: 'the controls stay',
        ),
      )
      ..add(FlagProperty('hasError', value: hasError, ifTrue: 'has failed'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty.has('controlsBuilder', controlsBuilder))
      ..add(ObjectFlagProperty.has('overlayBuilder', overlayBuilder));
  }
}

/// What the builders of a [RawPlayerLine] get.
///
/// {@category Data display}
@immutable
class RawPlayerLineDetails {
  const RawPlayerLineDetails._({
    required this.position,
    required this.fraction,
    required this.loadedFraction,
    required this.pointed,
    required this.pointedFraction,
    required this.chapter,
    required this.chapterFractions,
    required this.states,
    required this.inset,
  });

  /// Where the thumb is.
  final Duration position;

  /// Where the thumb is, from 0 at the left to 1 at the right.
  final double fraction;

  /// Up to where it is loaded, from 0 to 1.
  final double loadedFraction;

  /// Where the mouse points, or people are dragging the thumb; else null.
  final Duration? pointed;

  /// [pointed] as a part of the line, from 0 to 1.
  final double? pointedFraction;

  /// The chapter at [pointed]; null without any.
  final RawPlayerChapter? chapter;

  /// Where a chapter begins, from 0 to 1, for a gap or a mark. The start of the
  /// line isn't among them.
  final List<double> chapterFractions;

  /// The line's states: hovered, focused, pressed and dragged, or disabled
  /// while it can't be moved.
  final Set<WidgetState> states;

  /// The space that the line leaves at both ends, so that the thumb stays
  /// inside: half of [RawPlayerLine.thumbSize].
  final double inset;
}

/// Builds the line, the thumb or the time over them in a [RawPlayerLine].
///
/// {@category Data display}
typedef RawPlayerLineBuilder = Widget Function(
  BuildContext context,
  RawPlayerLineDetails details,
);

/// The line of a player: how far it has played and is loaded, and a thumb to
/// drag. Use it in [RawPlayerControls.controlsBuilder].
///
/// The player goes there once, when people let go; Escape takes the thumb back.
/// The line runs from left to right in every language, as time does in all
/// players.
///
/// A screen reader says the position when it comes to the line, and not again
/// with every second.
///
/// ```dart
/// RawPlayerControls(
///   playback: playback,
///   onPlay: () {},
///   onPause: () {},
///   onSeek: (position) {},
///   controlsBuilder: (context, details) => Align(
///     alignment: Alignment.bottomCenter,
///     child: RawPlayerLine(
///       details: details,
///       trackBuilder: (context, line) => Align(
///         alignment: Alignment.centerLeft,
///         widthFactor: 1,
///         child: FractionallySizedBox(
///           widthFactor: line.fraction,
///           child: const ColoredBox(
///             color: Color(0xFF2563EB),
///             child: SizedBox(width: double.infinity, height: 4),
///           ),
///         ),
///       ),
///     ),
///   ),
/// )
/// ```
///
/// {@category Data display}
class RawPlayerLine extends StatefulWidget {
  /// The line of the player with these [details].
  const RawPlayerLine({
    super.key,
    required this.details,
    required this.trackBuilder,
    this.thumbBuilder,
    this.bubbleBuilder,
    this.thumbSize = const Size(40, 40),
  });

  /// What [RawPlayerControls.controlsBuilder] got.
  final RawPlayerDetails details;

  /// Builds the line, in the whole box.
  final RawPlayerLineBuilder trackBuilder;

  /// Builds the thumb, in the middle of a box of [thumbSize].
  final RawPlayerLineBuilder? thumbBuilder;

  /// Builds the time over the line where people point, with a small picture of
  /// that moment if you have one. It stays between the ends of the line.
  final RawPlayerLineBuilder? bubbleBuilder;

  /// The size of the thumb's box, which is also as high as the line can be
  /// pressed.
  final Size thumbSize;

  @override
  State<RawPlayerLine> createState() => _RawPlayerLineState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawPlayerDetails>('details', details))
      ..add(ObjectFlagProperty.has('trackBuilder', trackBuilder))
      ..add(ObjectFlagProperty.has('thumbBuilder', thumbBuilder))
      ..add(ObjectFlagProperty.has('bubbleBuilder', bubbleBuilder))
      ..add(
        DiagnosticsProperty<Size>(
          'thumbSize',
          thumbSize,
          defaultValue: const Size(40, 40),
        ),
      );
  }
}

class _RawPlayerLineState extends State<RawPlayerLine> {
  // Where the mouse is, from 0 to 1.
  double? _pointed;
  double? _before;

  // While a screen reader is on the line, the position that it has said.
  bool _isRead = false;
  Duration? _said;

  _RawPlayerControlsState get _player => widget.details._state;

  void _hover(PointerEvent event) {
    if (event.kind == PointerDeviceKind.touch) return;
    final width = context.size?.width ?? 0;
    setState(() {
      _pointed = rawSliderFractionAt(
        event.localPosition.dx,
        width,
        widget.thumbSize.width,
      ).clamp(0.0, 1.0);
    });
  }

  static Duration _durationOf(double value) =>
      Duration(milliseconds: value.round());

  void _end(double value) {
    // Escape took it back.
    if (value == _before) {
      _player._letGo();
    } else {
      _said = _durationOf(value);
      _player._seek(_durationOf(value));
    }
    _before = null;
  }

  @override
  Widget build(BuildContext context) {
    final player = _player;
    return ListenableBuilder(
      listenable: Listenable.merge([
        player._position,
        player._loaded,
        player._held,
        player._line,
      ]),
      builder: (context, _) => _buildLine(context, player),
    );
  }

  Widget _buildLine(BuildContext context, _RawPlayerControlsState player) {
    final direction = Directionality.of(context);
    final words = RawWidgetsLocalizations.of(context);
    final end = player._end, max = end.inMilliseconds.toDouble();
    double fractionOf(Duration at) =>
        max == 0 ? 0 : clampDouble(at.inMilliseconds / max, 0, 1);

    final at = player._position.value, isHeld = player._held.value != null;
    final value = clampDouble(at.inMilliseconds.toDouble(), 0, max);
    final fraction = fractionOf(at);
    final canSeek = player._canSeek;
    final pointedFraction = isHeld
        ? fraction
        : canSeek
        ? _pointed
        : null;
    final pointed = isHeld
        ? at
        : pointedFraction == null
        ? null
        : end * pointedFraction;

    final isRead = _isRead || player._line.hasFocus;
    final said = !isRead || isHeld ? _said = at : _said ??= at;

    RawPlayerLineDetails detailsOf(RawSliderDetails slider) =>
        RawPlayerLineDetails._(
          position: at,
          fraction: fraction,
          loadedFraction: fractionOf(player._loaded.value ?? Duration.zero),
          pointed: pointed,
          pointedFraction: pointedFraction,
          chapter: pointed == null ? null : player._chapterAt(pointed),
          chapterFractions: [
            for (final chapter in player.widget.chapters)
              if (chapter.start > Duration.zero && chapter.start < end)
                fractionOf(chapter.start),
          ],
          states: slider.states,
          inset: slider.inset,
        );
    RawSliderPartBuilder? drawn(RawPlayerLineBuilder? builder) =>
        builder == null
        ? null
        : (context, slider) => Directionality(
            textDirection: direction,
            child: builder(context, detailsOf(slider)),
          );

    Widget line = RawSlider(
      value: value,
      max: max,
      step: 5000,
      onChanged: canSeek ? (value) => player._hold(_durationOf(value)) : null,
      onChangeStart: (value) => _before = value,
      onChangeEnd: _end,
      focusNode: player._line,
      thumbSize: widget.thumbSize,
      mouseCursor: canSeek ? SystemMouseCursors.click : null,
      semanticLabel: words.playbackLineLabel,
      semanticFormatterCallback: (to) => words.playbackPositionLabel(
        _durationOf(clampDouble(said.inMilliseconds + to - value, 0, max)),
        end,
      ),
      trackBuilder: drawn(widget.trackBuilder)!,
      thumbBuilder: drawn(widget.thumbBuilder),
    );
    line = Directionality(textDirection: TextDirection.ltr, child: line);
    if (widget.bubbleBuilder case final builder? when pointed != null) {
      line = Stack(
        clipBehavior: Clip.none,
        children: [
          line,
          Positioned.fill(
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: CustomSingleChildLayout(
                  delegate: _OverLine(
                    pointedFraction!,
                    widget.thumbSize.width / 2,
                  ),
                  child: builder(
                    context,
                    detailsOf(
                      RawSliderDetails(
                        value: value,
                        min: 0,
                        max: max,
                        fraction: fraction,
                        states: {if (isHeld) WidgetState.dragged},
                        axis: Axis.horizontal,
                        inset: widget.thumbSize.width / 2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      line = Stack(clipBehavior: Clip.none, children: [line]);
    }
    return MouseRegion(
      opaque: false,
      onEnter: _hover,
      onHover: _hover,
      onExit: (_) => setState(() => _pointed = null),
      child: MergeSemantics(
        child: Semantics(
          onDidGainAccessibilityFocus: () => _isRead = true,
          onDidLoseAccessibilityFocus: () => _isRead = false,
          child: line,
        ),
      ),
    );
  }
}

// Over the line at a part of it, and never past its ends.
class _OverLine extends SingleChildLayoutDelegate {
  const _OverLine(this.fraction, this.inset);

  final double fraction;
  final double inset;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: constraints.maxWidth);

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    clampDouble(
      inset + fraction * (size.width - 2 * inset) - childSize.width / 2,
      0,
      math.max(0, size.width - childSize.width),
    ),
    -childSize.height,
  );

  @override
  bool shouldRelayout(_OverLine oldDelegate) =>
      oldDelegate.fraction != fraction || oldDelegate.inset != inset;
}

// What the controls are made of besides the position.
typedef _Facts = ({
  Object controls,
  Object? overlay,
  bool hasPicture,
  bool canSeek,
  bool canSpeed,
  bool canVolume,
  bool canFill,
  bool canSubtitle,
  bool hasPrevious,
  bool hasNext,
  String? subtitle,
  Duration back,
  Duration forward,
  bool hides,
  bool hasError,
  String? label,
});

class _RawPlayerControlsState extends State<RawPlayerControls> {
  // The focus is here after a click on the picture, and when the controls with
  // the focus have gone.
  final _node = FocusNode(debugLabel: 'RawPlayerControls');
  final _controls = FocusNode(
    debugLabel: 'RawPlayerControls controls',
    canRequestFocus: false,
    skipTraversal: true,
  );
  final _play = FocusNode(debugLabel: 'RawPlayerControls play');
  final _line = FocusNode(debugLabel: 'RawPlayerLine');
  final _hearing = RawFocusVisible.hold();

  // The picture with its controls, here or filling the window.
  final _area = GlobalKey();
  final _fullScreen = OverlayPortalController(debugLabel: 'RawPlayerControls');
  late final _back = RawBackHold(() => _fill(false));
  VoidCallback? _stopHearing;
  OverlayEntry? _standIn;
  Size _place = Size.zero;
  bool _isFull = false;

  // Built anew only if something other than the position has changed.
  Widget? _built;

  late final _position = ValueNotifier(widget.playback.position);
  late final _loaded = ValueNotifier(widget.playback.loaded);
  RawPlayerChapter? _chapter;

  // Where people are on the line, and where it is to go from where, until the
  // player is there.
  final _held = ValueNotifier<Duration?>(null);
  Duration? _target;
  Duration _from = Duration.zero;
  Timer? _seekOver;

  // Whether something was done lately, so that the controls show.
  bool _awake = true;
  Timer? _sleep;
  final _surfaces = <Object>{};
  bool _isOverControl = false, _hasReader = false;
  late bool _hasMouse;
  bool _isTouched = false;
  Offset? _pointer;

  bool _waits = false;
  Timer? _wait;

  RawPlayerNotice? _notice;
  Timer? _noticeOver;
  Duration _skipped = Duration.zero;

  // The taps and clicks on the picture.
  Timer? _click, _tapOver;
  int? _side;
  bool _wasAwake = false, _isSkipping = false;

  late double _loud = widget.playback.volume > 0 ? widget.playback.volume : 1;
  late String? _lastSubtitle = widget.subtitle;
  bool _showsTimeLeft = false;

  RawPlayback get _now => widget.playback;
  Duration get _end => _now.duration ?? Duration.zero;
  bool get _canSeek => widget.onSeek != null && _end > Duration.zero;
  bool get _canFill =>
      widget.onFullScreenChanged != null && widget.child != null;
  bool get _hides => widget.child != null && widget.hidesAfter != null;

  bool get _showsControls =>
      !_hides || _awake || !_now.isPlaying || widget.hasError || _hasReader;

  // Whether they stay though nothing was done for a while.
  bool get _isInUse =>
      _isOverControl ||
      _held.value != null ||
      _now.isWaiting ||
      _surfaces.isNotEmpty ||
      _controls.hasFocus && RawFocusVisible.shown ||
      !isInFront(context);

  RawWidgetsLocalizations get _words => RawWidgetsLocalizations.of(context);

  static _Facts _factsOf(RawPlayerControls widget) => (
    controls: widget.controlsBuilder,
    overlay: widget.overlayBuilder,
    hasPicture: widget.child != null,
    canSeek: widget.onSeek != null,
    canSpeed: widget.onSpeedChanged != null,
    canVolume: widget.onVolumeChanged != null,
    canFill: widget.onFullScreenChanged != null,
    canSubtitle: widget.onSubtitleChanged != null,
    hasPrevious: widget.onPrevious != null,
    hasNext: widget.onNext != null,
    subtitle: widget.subtitle,
    back: widget.back,
    forward: widget.forward,
    hides: widget.hidesAfter != null,
    hasError: widget.hasError,
    label: widget.semanticLabel,
  );

  @override
  void initState() {
    super.initState();
    _chapter = _chapterAt(_now.position);
    RendererBinding.instance.mouseTracker.addListener(_mouseChanged);
    _hasMouse = _seesMouse;
    SemanticsBinding.instance.addSemanticsEnabledListener(_readerChanged);
    _waitChanged();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _built = null;
    _hasReader = _reads;
    _showsTimeLeft =
        PageStorage.maybeOf(context)?.readState(context, identifier: _timeLeft)
            as bool? ??
        _showsTimeLeft;
    _arm();
  }

  static const _timeLeft = 'RawPlayerControls.showsTimeLeft';

  @override
  void didUpdateWidget(RawPlayerControls oldWidget) {
    super.didUpdateWidget(oldWidget);
    final was = oldWidget.playback;
    if (_now.volume > 0) _loud = _now.volume;
    _lastSubtitle = widget.subtitle ?? _lastSubtitle;
    _loaded.value = _now.loaded;
    if (!_now._isSameBut(was) ||
        !identical(widget.child, oldWidget.child) ||
        _factsOf(widget) != _factsOf(oldWidget) ||
        !listEquals(widget.subtitles, oldWidget.subtitles) ||
        !listEquals(widget.chapters, oldWidget.chapters) ||
        !listEquals(widget.speeds, oldWidget.speeds)) {
      _built = null;
    }
    _settle();
    if (_now.isWaiting != was.isWaiting) _waitChanged();
    if (_now.isPlaying != was.isPlaying ||
        _now.isWaiting != was.isWaiting ||
        widget.hasError != oldWidget.hasError ||
        widget.hidesAfter != oldWidget.hidesAfter) {
      if (!_now.isPlaying || widget.hasError) _awake = true;
      _arm();
    }
    if (_isFull && !_canFill) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_canFill) _fill(false);
      });
    }
  }

  @override
  void dispose() {
    SemanticsBinding.instance.removeSemanticsEnabledListener(_readerChanged);
    RendererBinding.instance.mouseTracker.removeListener(_mouseChanged);
    for (final timer in [
      _sleep,
      _seekOver,
      _wait,
      _noticeOver,
      _click,
      _tapOver,
    ]) {
      timer?.cancel();
    }
    _back.release();
    _stopHearing?.call();
    _removeStandIn();
    _hearing.release();
    _node.dispose();
    _controls.dispose();
    _play.dispose();
    _line.dispose();
    _position.dispose();
    _loaded.dispose();
    _held.dispose();
    super.dispose();
  }

  void _change([VoidCallback? change]) {
    if (!mounted) return;
    setState(() {
      change?.call();
      _built = null;
    });
  }

  // On the web nothing but this tells of a screen reader.
  bool get _reads =>
      MediaQuery.accessibleNavigationOf(context) ||
      kIsWeb && SemanticsBinding.instance.semanticsEnabled;

  void _readerChanged() {
    if (mounted && _reads != _hasReader) _change(() => _hasReader = _reads);
  }

  // A mouse isn't known before it moves. A computer has one, until a finger
  // touches its screen.
  bool get _seesMouse =>
      RendererBinding.instance.mouseTracker.mouseIsConnected ||
      !_isTouched &&
          switch (defaultTargetPlatform) {
            TargetPlatform.macOS ||
            TargetPlatform.windows ||
            TargetPlatform.linux => true,
            _ => false,
          };

  void _mouseChanged() {
    if (_seesMouse == _hasMouse) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && _seesMouse != _hasMouse) {
          _change(() => _hasMouse = _seesMouse);
        }
      })
      ..ensureVisualUpdate();
  }

  // ---------------------------------------------------------------- position

  RawPlayerChapter? _chapterAt(Duration at) {
    RawPlayerChapter? found;
    for (final chapter in widget.chapters) {
      if (chapter.start > at) break;
      found = chapter;
    }
    return found;
  }

  void _settle() {
    final now = _now.position;
    if (_target case final target?
        when (now - target).abs() <= (now - _from).abs()) {
      _target = null;
      _seekOver?.cancel();
    }
    final at = _held.value ?? _target ?? now;
    _position.value = at;
    final chapter = _chapterAt(at);
    if (chapter != _chapter) {
      _chapter = chapter;
      _built = null;
    }
  }

  void _seek(Duration to) {
    final end = _end;
    final target = to < Duration.zero
        ? Duration.zero
        : to > end
        ? end
        : to;
    _seekOver?.cancel();
    // A player that doesn't follow.
    _seekOver = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _target = null);
      _settle();
    });
    setState(() {
      _from = _now.position;
      _target = target;
    });
    _held.value = null;
    _position.value = target;
    final chapter = _chapterAt(target);
    if (chapter != _chapter) _change(() => _chapter = chapter);
    widget.onSeek?.call(target);
    _arm();
  }

  void _hold(Duration at) {
    _held.value = at;
    _settle();
    _wake();
  }

  void _letGo() {
    _held.value = null;
    _settle();
    _arm();
  }

  void _skip(Duration by, {bool shows = false}) {
    if (!_canSeek) return;
    if (shows) {
      final goesOn =
          _notice?.kind ==
              (by.isNegative
                  ? RawPlayerNoticeKind.back
                  : RawPlayerNoticeKind.forward) &&
          _skipped != Duration.zero;
      final sum = goesOn ? _skipped + by : by;
      _tell(
        by.isNegative ? RawPlayerNoticeKind.back : RawPlayerNoticeKind.forward,
        _words.secondCountLabel(sum.inSeconds.abs()),
      );
      _skipped = sum;
    }
    _seek(_position.value + by);
  }

  void _goTo(Duration to) {
    final back = to < _position.value;
    _seek(to);
    _tell(
      back ? RawPlayerNoticeKind.back : RawPlayerNoticeKind.forward,
      _words.formatPlaybackTime(_position.value),
    );
  }

  void _stepChapter(int way) {
    final at = _position.value, all = widget.chapters;
    var next = way > 0
        ? all.indexWhere((chapter) => chapter.start > at)
        : all.lastIndexWhere((chapter) => chapter.start <= at);
    if (way < 0 &&
        next > 0 &&
        at - all[next].start < const Duration(seconds: 3)) {
      next--;
    }
    if (next < 0) {
      if (way < 0) _goTo(Duration.zero);
      return;
    }
    _seek(all[next].start);
    _tell(RawPlayerNoticeKind.chapter, all[next].label);
  }

  // ------------------------------------------------------- what people can do

  void _playOrPause() {
    if (_now.isPlaying) return widget.onPause();
    if (_now.isAtEnd && _canSeek) _seek(Duration.zero);
    widget.onPlay();
  }

  void _toggleMute() {
    final loud = _now.volume == 0;
    widget.onVolumeChanged?.call(loud ? _loud : 0);
  }

  void _toggleTimeLeft() {
    _change(() => _showsTimeLeft = !_showsTimeLeft);
    PageStorage.maybeOf(context)
        ?.writeState(context, _showsTimeLeft, identifier: _timeLeft);
  }

  String _speedLabel(double speed) => '${_words.formatDecimal(speed)}×';

  void _stepSpeed(int way) {
    final speeds = [...widget.speeds]..sort();
    final now = _now.speed;
    final next = way > 0
        ? speeds.where((speed) => speed > now).firstOrNull
        : speeds.where((speed) => speed < now).lastOrNull;
    if (next != null) widget.onSpeedChanged!(next);
    _tell(RawPlayerNoticeKind.speed, _speedLabel(next ?? now));
  }

  void _toggleSubtitle() {
    final tracks = widget.subtitles;
    final String? next;
    if (widget.subtitle != null) {
      next = null;
    } else {
      final locale = Localizations.maybeLocaleOf(context)?.languageCode;
      bool has(String? id) => tracks.any((track) => track.id == id);
      next = has(_lastSubtitle)
          ? _lastSubtitle
          : has(locale)
          ? locale
          : tracks.first.id;
    }
    widget.onSubtitleChanged!(next);
    _tell(
      RawPlayerNoticeKind.subtitle,
      next == null
          ? '${_words.subtitlesLabel}: ${_words.subtitlesOffLabel}'
          : tracks.firstWhere((track) => track.id == next).label,
    );
  }

  void _tell(RawPlayerNoticeKind kind, String label) {
    _noticeOver?.cancel();
    _noticeOver = Timer(const Duration(milliseconds: 800), () {
      _change(() => _notice = null);
    });
    _skipped = Duration.zero;
    _change(() => _notice = RawPlayerNotice(kind, label));
    rawAnnounce(context, label);
  }

  void _waitChanged() {
    _wait?.cancel();
    if (!_now.isWaiting) {
      if (_waits) _built = null;
      _waits = false;
      return;
    }
    _wait = Timer(const Duration(milliseconds: 400), () {
      _change(() => _waits = true);
    });
  }

  // ---------------------------------------------------- the controls come and go

  void _wake() {
    if (!_awake) _change(() => _awake = true);
    _arm();
  }

  void _arm() {
    _sleep?.cancel();
    if (!_hides || !_awake || !_now.isPlaying) return;
    _sleep = Timer(widget.hidesAfter!, () => _isInUse ? _arm() : _goAway());
  }

  void _goAway() {
    if (!mounted || !_hides || !_awake || !_now.isPlaying) return;
    _sleep?.cancel();
    // The keys go on with the player.
    if (_controls.hasFocus) _node.requestFocus();
    _change(() {
      _awake = false;
      _isOverControl = false;
    });
  }

  void _surfaceChanged(Object surface, {required bool isOpen}) {
    isOpen ? _surfaces.add(surface) : _surfaces.remove(surface);
    if (mounted) _arm();
  }

  void _hover(PointerHoverEvent event) {
    // Something moved under a pointer that rests, or a finger left a page in a
    // browser.
    if (event.position == _pointer || event.kind == PointerDeviceKind.touch) {
      return;
    }
    _pointer = event.position;
    _wake();
  }

  void _enter(PointerEnterEvent event) {
    if (event.kind == PointerDeviceKind.touch) return;
    _wake();
  }

  void _leave(PointerExitEvent event) {
    _pointer = null;
    _isOverControl = false;
    if (!_isInUse) _goAway();
  }

  void _tapPicture(TapUpDetails details) {
    final isMouse =
        details.kind == PointerDeviceKind.mouse ||
        details.kind == PointerDeviceKind.trackpad;
    if (isMouse) return _clickPicture();
    final width = _area.currentContext?.size?.width ?? 0,
        x = details.localPosition.dx;
    final side = x < width / 3
        ? -1
        : x > width * 2 / 3
        ? 1
        : 0;
    final again = _tapOver != null && side == _side;
    _tapOver?.cancel();
    _tapOver = null;
    if (again && side != 0 && _canSeek) {
      // As they were before the first of the taps.
      if (!_isSkipping) _wasAwake ? _wake() : _goAway();
      _isSkipping = true;
      _skip(side < 0 ? -widget.back : widget.forward, shows: true);
    } else {
      _isSkipping = false;
      _wasAwake = _showsControls;
      _wasAwake ? _goAway() : _wake();
    }
    _side = side;
    _tapOver = Timer(
      _isSkipping ? const Duration(milliseconds: 800) : kDoubleTapTimeout,
      () => _tapOver = null,
    );
  }

  // A click on a button gives the player its keys too, as in a browser, unless
  // somebody is writing.
  void _pressed(PointerDownEvent event) {
    if (event.kind == PointerDeviceKind.touch && !_isTouched) {
      _isTouched = true;
      _mouseChanged();
    }
    if (event.kind == PointerDeviceKind.mouse &&
        !_node.hasFocus &&
        !isTextFocused) {
      _node.requestFocus();
    }
  }

  void _clickPicture() {
    _node.requestFocus();
    if (!_canFill) return _playOrPause();
    // Played and paused again at once, a double click is a gap in the sound.
    if (_click == null) {
      _click = Timer(kDoubleTapTimeout, () {
        _click = null;
        if (mounted) _playOrPause();
      });
    } else {
      _click!.cancel();
      _click = null;
      _toggleFull();
    }
  }

  // ------------------------------------------------------------------- keys

  static final _physical = {
    PhysicalKeyboardKey.keyK: 'K',
    PhysicalKeyboardKey.keyJ: 'J',
    PhysicalKeyboardKey.keyL: 'L',
    PhysicalKeyboardKey.keyM: 'M',
    PhysicalKeyboardKey.keyC: 'C',
    PhysicalKeyboardKey.keyF: 'F',
  };

  // The Latin letter of a key, or the one that is at its place where the
  // keyboard writes others.
  static String? _letterOf(KeyEvent event) {
    final label = event.logicalKey.keyLabel.toUpperCase();
    if (label.length == 1 && label.codeUnitAt(0) < 128) return label;
    return _physical[event.physicalKey];
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || _surfaces.isNotEmpty || isTextFocused) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (!_showsControls &&
        key == LogicalKeyboardKey.tab &&
        _node.hasPrimaryFocus) {
      _focusPlay();
      return KeyEventResult.handled;
    }
    final repeats = event is KeyRepeatEvent;
    final action = _actionOf(event);
    if (action == null) return KeyEventResult.ignored;
    final (run, canRepeat) = action;
    if (!repeats || canRepeat) {
      _wake();
      run();
    }
    return KeyEventResult.handled;
  }

  // What a key does, and whether also while it is held.
  (VoidCallback, bool)? _actionOf(KeyEvent event) {
    final key = event.logicalKey;
    final isLeft = key == LogicalKeyboardKey.arrowLeft,
        isRight = key == LogicalKeyboardKey.arrowRight;
    if (isShortcutHeld) {
      final keys = HardwareKeyboard.instance;
      final isMac =
          defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.iOS;
      final isChapter =
          (isLeft || isRight) &&
          !keys.isMetaPressed &&
          keys.isAltPressed == isMac &&
          keys.isControlPressed != isMac;
      return isChapter && _canSeek && widget.chapters.isNotEmpty
          ? (() => _stepChapter(isRight ? 1 : -1), true)
          : null;
    }
    void toggle() {
      final plays = _now.isPlaying;
      _playOrPause();
      _tell(
        plays ? RawPlayerNoticeKind.pause : RawPlayerNoticeKind.play,
        plays ? _words.pauseButtonLabel : _words.playButtonLabel,
      );
    }

    switch (key) {
      case LogicalKeyboardKey.escape:
        return _isFull ? (() => _fill(false), false) : null;
      case LogicalKeyboardKey.space:
        // On a button it presses that.
        return _node.hasPrimaryFocus || _line.hasPrimaryFocus
            ? (toggle, false)
            : null;
      case LogicalKeyboardKey.mediaPlayPause:
        return (toggle, false);
      case LogicalKeyboardKey.mediaPlay:
        return (() => _now.isPlaying ? null : toggle(), false);
      case LogicalKeyboardKey.mediaPause || LogicalKeyboardKey.mediaStop:
        return (() => _now.isPlaying ? toggle() : null, false);
      case LogicalKeyboardKey.mediaTrackNext:
        return widget.onNext == null ? null : (widget.onNext!, false);
      case LogicalKeyboardKey.mediaTrackPrevious:
        return widget.onPrevious == null ? null : (widget.onPrevious!, false);
      case LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.arrowDown:
        if (_leavesArrows || widget.onVolumeChanged == null) return null;
        final by = key == LogicalKeyboardKey.arrowUp ? .05 : -.05;
        return (
          () {
            // In whole steps of five.
            final to = clampDouble(
              ((_now.volume + by) * 20).round() / 20,
              0,
              1,
            );
            if (to != _now.volume) widget.onVolumeChanged!(to);
            _tell(
              to == 0 ? RawPlayerNoticeKind.muted : RawPlayerNoticeKind.volume,
              _words.formatPercent(to),
            );
          },
          true,
        );
    }
    if (_letterOf(event) case final letter?) {
      switch (letter) {
        case 'K':
          return (toggle, false);
        case 'M' when widget.onVolumeChanged != null:
          return (
            () {
              final isLoud = _now.volume > 0;
              _toggleMute();
              isLoud
                  ? _tell(RawPlayerNoticeKind.muted, _words.mutedLabel)
                  : _tell(
                      RawPlayerNoticeKind.volume,
                      _words.formatPercent(_loud),
                    );
            },
            false,
          );
        case 'C'
            when widget.onSubtitleChanged != null &&
                widget.subtitles.isNotEmpty:
          return (_toggleSubtitle, false);
        case 'F' when _canFill:
          return (_toggleFull, false);
      }
    }
    if (event.character case '<' || '>'
        when widget.onSpeedChanged != null && !_now.isLive) {
      return (() => _stepSpeed(event.character == '>' ? 1 : -1), true);
    }
    if (!_canSeek) return null;
    const step = Duration(seconds: 5);
    if ((isLeft || isRight) && !_leavesArrows) {
      return (() => _skip(isRight ? step : -step, shows: true), true);
    }
    switch (key) {
      case LogicalKeyboardKey.home:
        return (() => _goTo(Duration.zero), false);
      case LogicalKeyboardKey.end:
        return (() => _goTo(_end), false);
      case LogicalKeyboardKey.mediaRewind:
        return (() => _skip(-widget.back, shows: true), true);
      case LogicalKeyboardKey.mediaFastForward:
        return (() => _skip(widget.forward, shows: true), true);
    }
    switch (_letterOf(event)) {
      case 'J':
        return (() => _skip(-widget.back, shows: true), true);
      case 'L':
        return (() => _skip(widget.forward, shows: true), true);
    }
    if (event.character case final text? when text.length == 1) {
      final digit = text.codeUnitAt(0) - 0x30;
      if (digit >= 0 && digit <= 9) {
        return (() => _goTo(_end * (digit / 10)), false);
      }
    }
    return null;
  }

  // On a television the arrows go from button to button.
  bool get _leavesArrows =>
      MediaQuery.navigationModeOf(context) == NavigationMode.directional;

  void _focusPlay() {
    _wake();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _play.context != null) _play.requestFocus();
    });
  }

  void _focusChanged(bool _) {
    // Tab came from outside while they were away.
    if (_node.hasPrimaryFocus &&
        !_showsControls &&
        RawFocusVisible.keyboardArrival) {
      _focusPlay();
    }
  }

  // ------------------------------------------------------------- full screen

  void _toggleFull() => _fill(!_isFull);

  void _fill(bool full) {
    if (!mounted || full == _isFull) return;
    if (full) {
      _place =
          (_area.currentContext?.findRenderObject() as RenderBox?)?.size ??
          Size.zero;
      _standInForPage();
      _fullScreen.show();
      _back.hold(ModalRoute.of(context));
      _stopHearing = BrowserFullScreen.hear(() => _fill(false));
    } else {
      _fullScreen.hide();
      _back.release();
      _stopHearing?.call();
      _removeStandIn();
    }
    _change(() => _isFull = full);
    _wake();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_node.hasFocus) _node.requestFocus();
    });
    widget.onFullScreenChanged?.call(full);
  }

  // A screen reader reads what fills the window as a part of its place on the
  // page. The page is hidden from it now, so this holds the place, from the same
  // frame on: with a later one the picture would move to it in what the reader
  // hears ([losesWhatMoves]).
  void _standInForPage() {
    final place = _area.currentContext;
    if (place == null || _standIn != null) return;
    Object? identifier;
    place.visitAncestorElements((element) {
      final widget = element.widget;
      if (widget is Semantics) {
        identifier = widget.properties.traversalParentIdentifier;
      }
      return identifier == null && !identical(element, context);
    });
    if (identifier == null) return;
    _standIn = OverlayEntry(
      builder: (_) => IgnorePointer(
        child: Semantics(
          container: true,
          traversalParentIdentifier: identifier,
          child: const SizedBox.shrink(),
        ),
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(_standIn!);
  }

  void _removeStandIn() {
    _standIn
      ?..remove()
      ..dispose();
    _standIn = null;
  }

  // ------------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final area = KeyedSubtree(
      key: _area,
      child: _built ??= _buildArea(context),
    );
    if (widget.child == null) return area;
    return FlutterPortal(
      child: OverlayPortal(
        controller: _fullScreen,
        overlayLocation: OverlayChildLocation.rootOverlay,
        overlayChildBuilder: (context) => BlockSemantics(
          blocking: _standIn != null,
          child: HeardWhenMoved(
            child: FocusScope(
              debugLabel: 'RawPlayerControls full screen',
              child: ColoredBox(
                color: const Color(0xFF000000),
                child: Overlay.wrap(child: area),
              ),
            ),
          ),
        ),
        child: _isFull ? SizedBox.fromSize(size: _place) : area,
      ),
    );
  }

  Widget _buildArea(BuildContext context) {
    final details = RawPlayerDetails._(this), picture = widget.child;
    final shows = details.showsControls;
    final label =
        widget.semanticLabel ??
        (picture == null ? _words.audioLabel : _words.videoLabel);
    Widget controls = Focus(
      focusNode: _controls,
      includeSemantics: false,
      onFocusChange: (_) => _arm(),
      child: MouseRegion(
        opaque: false,
        hitTestBehavior: HitTestBehavior.deferToChild,
        onEnter: (_) => _isOverControl = true,
        onExit: (_) => _isOverControl = false,
        child: Builder(
          builder: (context) => widget.controlsBuilder(context, details),
        ),
      ),
    );
    Widget? overlay;
    if (widget.overlayBuilder case final builder?) {
      overlay = Builder(builder: (context) => builder(context, details));
    }
    if (picture == null) {
      controls = Semantics(
        container: true,
        explicitChildNodes: true,
        label: label,
        child: overlay == null
            ? controls
            : Stack(
                children: [
                  controls,
                  Positioned.fill(child: overlay),
                ],
              ),
      );
    } else {
      controls = MouseRegion(
        cursor: shows ? MouseCursor.defer : SystemMouseCursors.none,
        onEnter: _enter,
        onHover: _hover,
        onExit: _leave,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Semantics(
              container: true,
              label: label,
              child: ExcludeSemantics(child: picture),
            ),
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapUp: _tapPicture,
              ),
            ),
            if (overlay != null) Positioned.fill(child: overlay),
            Positioned.fill(
              child: IgnorePointer(
                ignoring: !shows,
                child: ExcludeFocus(
                  excluding: !shows,
                  child: ExcludeSemantics(excluding: !shows, child: controls),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return OpenSurfaces(
      onChanged: _surfaceChanged,
      child: Focus(
        focusNode: _node,
        skipTraversal: shows,
        includeSemantics: false,
        onKeyEvent: _key,
        onFocusChange: _focusChanged,
        child: Listener(
          // Without a picture nothing behind the controls counts as hit.
          behavior: HitTestBehavior.translucent,
          onPointerDown: _pressed,
          child: controls,
        ),
      ),
    );
  }
}
