/// The controls of a video and of a sound.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../ground.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../theme.dart';
import 'button.dart';
import 'feedback.dart';
import 'icon_button.dart';
import 'menu.dart';
import 'pressable.dart';
import 'slider.dart';
import 'tooltip.dart';

export 'package:ui_core/ui_core.dart'
    show RawPlayback, RawPlayerChapter, RawPlayerTrack;

/// The controls over a video: play, a line to move along, the sound, speed,
/// subtitles, chapters and the whole window.
///
/// It plays nothing. Give it the [playback] of your player and do in the
/// callbacks what people ask for. What has no callback has no button and no key.
/// The controls go away while it plays, and come back with a move of the mouse,
/// a tap or a key. With a mouse they are in one row, and for a finger the large
/// ones are in the middle.
///
/// ```dart
/// MinimalVideoControls(playback: const RawPlayback(position: Duration(seconds: 12), duration: Duration(minutes: 4), isPlaying: true), onPlay: () {}, onPause: () {}, onSeek: (position) {}, child: const AspectRatio(aspectRatio: 16 / 9))
/// ```
class MinimalVideoControls extends StatefulWidget {
  /// Controls for [playback] over the picture [child].
  const MinimalVideoControls({
    super.key,
    required this.playback,
    required this.onPlay,
    required this.onPause,
    this.onSeek,
    this.onSpeedChanged,
    this.onVolumeChanged,
    this.onFullScreenChanged,
    this.onSubtitleChanged,
    this.subtitle,
    this.subtitles = const [],
    this.caption,
    this.chapters = const [],
    this.previewBuilder,
    this.actions = const [],
    this.errorText,
    this.onRetry,
    this.back = const Duration(seconds: 10),
    this.forward = const Duration(seconds: 10),
    this.hidesAfter = const Duration(seconds: 3),
    this.semanticLabel,
    this.style,
    required this.child,
  });

  /// Where your player is.
  final RawPlayback playback;

  /// Called to play.
  final VoidCallback onPlay;

  /// Called to pause.
  final VoidCallback onPause;

  /// Called to go to a position, once when people let go of the line.
  final ValueChanged<Duration>? onSeek;

  /// Called to play at another speed.
  final ValueChanged<double>? onSpeedChanged;

  /// Called to play louder or quieter, from 0 to 1.
  final ValueChanged<double>? onVolumeChanged;

  /// Called after the picture has filled the window, and after it is back. It
  /// does that by itself: hide the phone's status bar here, or ask the browser
  /// for its own full screen.
  final ValueChanged<bool>? onFullScreenChanged;

  /// Called with the id of the [subtitles] to show, or null for none.
  final ValueChanged<String?>? onSubtitleChanged;

  /// The id of the subtitles that are shown; null for none.
  final String? subtitle;

  /// The subtitles to choose from.
  final List<RawPlayerTrack> subtitles;

  /// What the subtitles say now. It stands over the picture, above the controls.
  final String? caption;

  /// The chapters, in order. The line has a gap where one begins.
  final List<RawPlayerChapter> chapters;

  /// Builds a small picture of a moment, over the line where people point.
  final Widget Function(BuildContext context, Duration position)?
  previewBuilder;

  /// Buttons of your app, such as one to cast, in the upper corner.
  final List<Widget> actions;

  /// What went wrong, in place of the controls in the middle.
  final String? errorText;

  /// Called by the button "Try again" under [errorText]; null for no button.
  final VoidCallback? onRetry;

  /// How far one step back goes.
  final Duration back;

  /// How far one step on goes.
  final Duration forward;

  /// How long the controls stay after people last did something; null keeps
  /// them.
  final Duration? hidesAfter;

  /// The name for a screen reader, such as the title; null says "Video".
  final String? semanticLabel;

  /// Its style, over [MinimalComponentThemes.media]. `backgroundColor` is
  /// behind the picture. Filling the window, it has no corners and no border.
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `shape`, `borderRadius`
  /// and `corners`.
  final MinimalStyle? style;

  /// The picture, in an [AspectRatio]. Keep the widget from one build to the
  /// next, as the `child` of a [ValueListenableBuilder] is: then it isn't built
  /// again as the position moves.
  final Widget child;

  @override
  State<MinimalVideoControls> createState() => _MinimalVideoControlsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawPlayback>('playback', playback))
      ..add(ObjectFlagProperty.has('onPlay', onPlay))
      ..add(ObjectFlagProperty.has('onPause', onPause))
      ..add(ObjectFlagProperty.has('onSeek', onSeek))
      ..add(ObjectFlagProperty.has('onSpeedChanged', onSpeedChanged))
      ..add(ObjectFlagProperty.has('onVolumeChanged', onVolumeChanged))
      ..add(ObjectFlagProperty.has('onFullScreenChanged', onFullScreenChanged))
      ..add(ObjectFlagProperty.has('onSubtitleChanged', onSubtitleChanged))
      ..add(StringProperty('subtitle', subtitle, defaultValue: null))
      ..add(
        IterableProperty<String>(
          'subtitles',
          subtitles.map((track) => track.id),
          ifEmpty: null,
        ),
      )
      ..add(StringProperty('caption', caption, defaultValue: null))
      ..add(
        IterableProperty<String>(
          'chapters',
          chapters.map((chapter) => chapter.label),
          ifEmpty: null,
        ),
      )
      ..add(ObjectFlagProperty.has('previewBuilder', previewBuilder))
      ..add(IterableProperty<Widget>('actions', actions, ifEmpty: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(ObjectFlagProperty.has('onRetry', onRetry))
      ..add(DiagnosticsProperty<Duration>('back', back))
      ..add(DiagnosticsProperty<Duration>('forward', forward))
      ..add(
        DiagnosticsProperty<Duration>(
          'hidesAfter',
          hidesAfter,
          ifNull: 'the controls stay',
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

// What the controls show besides what ui_core's details have. They are built
// again when it changes, and not each time the position moves.
class _Extras extends InheritedWidget {
  const _Extras({required this.controls, required super.child});

  final MinimalVideoControls controls;

  static MinimalVideoControls of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Extras>()!.controls;

  @override
  bool updateShouldNotify(_Extras oldWidget) {
    final old = oldWidget.controls;
    return controls.caption != old.caption ||
        controls.errorText != old.errorText ||
        (controls.onRetry == null) != (old.onRetry == null) ||
        (controls.previewBuilder == null) != (old.previewBuilder == null) ||
        !listEquals(controls.actions, old.actions);
  }
}

class _MinimalVideoControlsState extends State<MinimalVideoControls> {
  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([widget.style, t.components.media], const {});
    final shape = so.outlineOr(t, RawCorner.medium, t.shapes.medium);
    final side =
        so.side ??
        (so.sideColor == null
            ? BorderSide.none
            : minimalLineSide(so.sideColor!, t.hairline));
    return Container(
      foregroundDecoration: minimalFrame(shape, side: side),
      child: minimalClip(
        shape,
        child: ColoredBox(
          color: so.backgroundColor ?? const Color(0xFF000000),
          child: _Extras(
            controls: widget,
            child: RawPlayerControls(
              playback: widget.playback,
              onPlay: widget.onPlay,
              onPause: widget.onPause,
              onSeek: widget.onSeek,
              onSpeedChanged: widget.onSpeedChanged,
              onVolumeChanged: widget.onVolumeChanged,
              onFullScreenChanged: widget.onFullScreenChanged,
              onSubtitleChanged: widget.onSubtitleChanged,
              subtitle: widget.subtitle,
              subtitles: widget.subtitles,
              chapters: widget.chapters,
              back: widget.back,
              forward: widget.forward,
              hidesAfter: widget.hidesAfter,
              hasError: widget.errorText != null,
              semanticLabel: widget.semanticLabel,
              controlsBuilder: _buildControls,
              overlayBuilder: _buildOverlay,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }

  // Everything over the picture is in the dark theme. An app that has none
  // gets Minimal's own colours for the dark, so that the controls can be seen.
  Widget _onPicture(Widget Function(BuildContext context) builder) =>
      MinimalBackgroundScope(
        background: MinimalBackground.media,
        child: Builder(
          builder: (context) {
            final t = MinimalTheme.of(context);
            if (!t.isLightAppearance) return builder(context);
            return MinimalTheme(
              data: t.copyWith(
                colors: MinimalThemeData.standard(Brightness.dark).colors,
              ),
              child: Builder(builder: builder),
            );
          },
        ),
      );

  Widget _buildControls(BuildContext context, RawPlayerDetails details) =>
      _onPicture(
        (context) => AnimatedOpacity(
          opacity: details.showsControls ? 1 : 0,
          duration: MinimalMotion.of(context).base,
          curve: MinimalMotion.of(context).curve,
          child: _OverPicture(details: details, controls: _Extras.of(context)),
        ),
      );

  Widget _buildOverlay(BuildContext context, RawPlayerDetails details) =>
      _onPicture(
        (context) =>
            _AlwaysOver(details: details, controls: _Extras.of(context)),
      );
}

/// The controls of a sound, such as a podcast or a song: play, a line to move
/// along, steps back and on, speed and loudness. Put it under the title, or in a
/// bar at the bottom of your app.
///
/// It plays nothing. Give it the [playback] of your player and do in the
/// callbacks what people ask for. What has no callback has no button and no key.
///
/// ```dart
/// MinimalAudioControls(playback: const RawPlayback(position: Duration(minutes: 18), duration: Duration(minutes: 44), isPlaying: false), onPlay: () {}, onPause: () {}, onSeek: (position) {}, onSpeedChanged: (speed) {})
/// ```
class MinimalAudioControls extends StatefulWidget {
  /// Controls for [playback].
  const MinimalAudioControls({
    super.key,
    required this.playback,
    required this.onPlay,
    required this.onPause,
    this.onSeek,
    this.onSpeedChanged,
    this.onVolumeChanged,
    this.onPrevious,
    this.onNext,
    this.back = const Duration(seconds: 15),
    this.forward = const Duration(seconds: 30),
    this.semanticLabel,
  });

  /// Where your player is.
  final RawPlayback playback;

  /// Called to play.
  final VoidCallback onPlay;

  /// Called to pause.
  final VoidCallback onPause;

  /// Called to go to a position, once when people let go of the line.
  final ValueChanged<Duration>? onSeek;

  /// Called to play at another speed.
  final ValueChanged<double>? onSpeedChanged;

  /// Called to play louder or quieter, from 0 to 1. Leave it out on a phone,
  /// which has keys for that.
  final ValueChanged<double>? onVolumeChanged;

  /// Called for the song or the episode before this one.
  final VoidCallback? onPrevious;

  /// Called for the next song or episode.
  final VoidCallback? onNext;

  /// How far one step back goes.
  final Duration back;

  /// How far one step on goes.
  final Duration forward;

  /// The name for a screen reader, such as the title; null says "Audio".
  final String? semanticLabel;

  @override
  State<MinimalAudioControls> createState() => _MinimalAudioControlsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawPlayback>('playback', playback))
      ..add(ObjectFlagProperty.has('onPlay', onPlay))
      ..add(ObjectFlagProperty.has('onPause', onPause))
      ..add(ObjectFlagProperty.has('onSeek', onSeek))
      ..add(ObjectFlagProperty.has('onSpeedChanged', onSpeedChanged))
      ..add(ObjectFlagProperty.has('onVolumeChanged', onVolumeChanged))
      ..add(ObjectFlagProperty.has('onPrevious', onPrevious))
      ..add(ObjectFlagProperty.has('onNext', onNext))
      ..add(DiagnosticsProperty<Duration>('back', back))
      ..add(DiagnosticsProperty<Duration>('forward', forward))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

class _MinimalAudioControlsState extends State<MinimalAudioControls> {
  @override
  Widget build(BuildContext context) => RawPlayerControls(
    playback: widget.playback,
    onPlay: widget.onPlay,
    onPause: widget.onPause,
    onSeek: widget.onSeek,
    onSpeedChanged: widget.onSpeedChanged,
    onVolumeChanged: widget.onVolumeChanged,
    onPrevious: widget.onPrevious,
    onNext: widget.onNext,
    back: widget.back,
    forward: widget.forward,
    semanticLabel: widget.semanticLabel,
    controlsBuilder: _build,
  );

  Widget _build(
    BuildContext context,
    RawPlayerDetails details,
  ) => LayoutBuilder(
    builder: (context, box) {
      final t = context.minimalTheme, playback = details.playback;
      final isLive = playback.isLive;
      final speed = details.setSpeed == null
          ? null
          : _SpeedButton(details: details);
      final sound = details.toggleMute == null
          ? null
          : _SoundButton(details: details);
      final steps = [
        if (details.previous case final previous?)
          _ActionButton(
            glyph: MinimalGlyphs.previous,
            label: RawWidgetsLocalizations.of(context).previousButtonLabel,
            onPressed: previous,
          ),
        if (details.skipBack case final skip?)
          _SkipButton(by: widget.back, isForward: false, onPressed: skip),
        _PlayButton(details: details, isFilled: true),
        if (details.skipForward case final skip?)
          _SkipButton(by: widget.forward, isForward: true, onPressed: skip),
        if (details.next case final next?)
          _ActionButton(
            glyph: MinimalGlyphs.next,
            label: RawWidgetsLocalizations.of(context).nextButtonLabel,
            onPressed: next,
          ),
      ];
      final quiet = _timeStyle(t).c(t.mutedForeground);
      if (isLive) {
        return _row([
          ...steps,
          const SizedBox(width: MinimalSpacing.s8),
          const _LiveMark(),
          const Spacer(),
          ?sound,
        ]);
      }
      final line = _Line(
        details: details,
        color: t.primary,
        reachesEdges: true,
      );
      final button = _cellOf(context).width;
      final needed =
          (steps.length + 2) * button +
          2 * math.max(button, _lengthWidth(context, details, quiet)) +
          4 * MinimalSpacing.s8 +
          200;
      if (box.maxWidth >= needed) {
        return _row([
          ...steps,
          const SizedBox(width: MinimalSpacing.s8),
          _Elapsed(details: details, style: quiet),
          const SizedBox(width: MinimalSpacing.s8),
          Expanded(child: line),
          const SizedBox(width: MinimalSpacing.s8),
          _LengthButton(details: details, style: quiet),
          ?speed,
          ?sound,
        ]);
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          line,
          Row(
            textDirection: TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Elapsed(details: details, style: quiet),
              const Spacer(),
              _LengthButton(
                details: details,
                style: quiet,
                alignment: Alignment.topRight,
              ),
            ],
          ),
          // The button that plays is in the middle, whatever is at the ends.
          _row([
            Expanded(
              child: Align(alignment: Alignment.centerLeft, child: speed),
            ),
            ...steps,
            Expanded(
              child: Align(alignment: Alignment.centerRight, child: sound),
            ),
          ]),
        ],
      );
    },
  );
}

// A row from left to right in every language, as the line over it runs.
Widget _row(List<Widget> children) =>
    Row(textDirection: TextDirection.ltr, children: children);

// Digits that are all as wide, so that a time doesn't move what is beside it.
TextStyle _timeStyle(MinimalThemeData t) =>
    t.bodySmall.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

double _textWidth(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width.ceilToDouble();
}

// The room that the length or the time that is left takes, whichever is wider.
double _lengthWidth(
  BuildContext context,
  RawPlayerDetails details,
  TextStyle style,
) => _textWidth(
  context,
  '−${RawWidgetsLocalizations.of(context).formatPlaybackTime(details.playback.duration ?? Duration.zero)}',
  style,
);

// How high a button is, and what it takes in a row: on a phone more, so that a
// finger meets it.
double _square(MinimalThemeData t) =>
    t.density.height(MinimalChromeMetrics.barControl);

Size _cellOf(BuildContext context) {
  final square = _square(context.minimalTheme);
  final target = RawTapTargets.of(context).sizeOn();
  return Size(math.max(square, target.width), math.max(square, target.height));
}

// How high a finger or a mouse can press the line.
double _lineHeight({required bool hasMouse}) => hasMouse ? 24 : 40;

// The controls while they are shown.
class _OverPicture extends StatelessWidget {
  const _OverPicture({required this.details, required this.controls});

  final RawPlayerDetails details;
  final MinimalVideoControls controls;

  @override
  Widget build(BuildContext context) {
    final hasMouse = details.hasMouse;
    final padding = _paddingOf(context, details);
    return Stack(
      children: [
        Positioned.fill(
          child: Padding(
            padding: padding,
            child: LayoutBuilder(
              builder: (context, box) =>
                  hasMouse ? _wide(context, box) : _touch(context, box),
            ),
          ),
        ),
      ],
    );
  }

  Widget? _fullScreen(BuildContext context) {
    final toggle = details.toggleFullScreen;
    if (toggle == null) return null;
    final words = RawWidgetsLocalizations.of(context);
    return _ActionButton(
      glyph: details.isFullScreen
          ? MinimalGlyphs.exitFullScreen
          : MinimalGlyphs.fullScreen,
      label: details.isFullScreen
          ? words.exitFullScreenButtonLabel
          : words.fullScreenButtonLabel,
      onPressed: toggle,
    );
  }

  Widget _line(BuildContext context) => _Line(
    details: details,
    color: context.minimalTheme.foreground,
    previewBuilder: controls.previewBuilder,
  );

  // One row under the line.
  Widget _wide(BuildContext context, BoxConstraints box) {
    final t = context.minimalTheme, isLive = details.playback.isLive;
    final style = _timeStyle(t).c(t.foreground);
    final button = _cellOf(context).width;
    final menus = _menusOf(context, details, controls);
    final widths = [for (final menu in menus) menu.width(context, style)];

    // What has no room goes into one menu, from the end of the row. The steps
    // have their keys too.
    final hasSound = details.toggleMute != null;
    var inRow = menus.length;
    var showsSteps = details.skipBack != null;
    var showsSound = hasSound, showsLength = !isLive;
    final length = _lengthWidth(context, details, style);
    final live = _textWidth(
      context,
      RawWidgetsLocalizations.of(context).liveLabel,
      style.medium,
    );
    double needed() =>
        button +
        (showsSteps ? 2 * button : 0) +
        MinimalSpacing.s8 +
        (isLive ? 16 + live : length) +
        (showsLength
            ? _textWidth(context, _slash, style) + math.max(length, button)
            : 0) +
        (inRow < menus.length || showsSound != hasSound ? button : 0) +
        widths.take(inRow).fold<double>(0, (sum, width) => sum + width) +
        (showsSound ? button : 0) +
        (details.toggleFullScreen == null ? 0 : button);
    while (needed() > box.maxWidth) {
      if (inRow > 0) {
        inRow--;
      } else if (showsSteps) {
        showsSteps = false;
      } else if (showsSound) {
        showsSound = false;
      } else if (showsLength) {
        showsLength = false;
      } else {
        break;
      }
    }
    final showsLoudness = showsSound && needed() + _loudness <= box.maxWidth;
    final hidden = [
      ...menus.skip(inRow),
      if (hasSound && !showsSound) _soundMenu(context, details),
    ];

    return Column(
      children: [
        if (controls.actions.isNotEmpty)
          Align(
            alignment: Alignment.topRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: controls.actions,
            ),
          ),
        const Spacer(),
        if (!isLive) _line(context),
        _row([
          _PlayButton(details: details),
          if (showsSteps) ...[
            _SkipButton(
              by: controls.back,
              isForward: false,
              onPressed: details.skipBack!,
            ),
            _SkipButton(
              by: controls.forward,
              isForward: true,
              onPressed: details.skipForward!,
            ),
          ],
          const SizedBox(width: MinimalSpacing.s8),
          if (isLive)
            const _LiveMark()
          else
            _Elapsed(details: details, style: style),
          if (showsLength) ...[
            ExcludeSemantics(
              child: Text(_slash, style: style.c(t.mutedForeground)),
            ),
            _LengthButton(details: details, style: style),
          ],
          const Spacer(),
          if (hidden.isNotEmpty) _MoreButton(menus: hidden),
          for (final menu in menus.take(inRow)) menu.button(context, style),
          if (showsSound) _SoundButton(details: details),
          if (showsLoudness) _Loudness(details: details),
          ?_fullScreen(context),
        ]),
      ],
    );
  }

  static const _slash = ' / ';

  // The large buttons in the middle, the line at the bottom.
  Widget _touch(BuildContext context, BoxConstraints box) {
    final t = context.minimalTheme, isLive = details.playback.isLive;
    final style = _timeStyle(t).c(t.foreground);
    final menus = [
      ..._menusOf(context, details, controls),
      if (details.toggleMute != null) _soundMenu(context, details),
    ];
    // In a low picture the three share the height with the rest.
    final gap = math.min(MinimalSpacing.s32, box.maxWidth / 12);
    return Stack(
      children: [
        if (controls.errorText == null)
          Positioned.fill(
            bottom: _liftOf(context, details, box.maxHeight),
            // What a key or two taps did is shown in their place for a moment.
            child: AnimatedOpacity(
              opacity: details.notice == null ? 1 : 0,
              duration: MinimalMotion.of(context).fast,
              alwaysIncludeSemantics: true,
              child: _row([
                const Spacer(),
                if (details.skipBack case final skip?) ...[
                  _SkipButton(
                    by: controls.back,
                    isForward: false,
                    isLarge: true,
                    onPressed: skip,
                  ),
                  SizedBox(width: gap),
                ],
                _PlayButton(details: details, isLarge: true),
                if (details.skipForward case final skip?) ...[
                  SizedBox(width: gap),
                  _SkipButton(
                    by: controls.forward,
                    isForward: true,
                    isLarge: true,
                    onPressed: skip,
                  ),
                ],
                const Spacer(),
              ]),
            ),
          ),
        Positioned(
          top: 0,
          right: 0,
          child: _row([
            ...controls.actions,
            if (menus.isNotEmpty) _MoreButton(menus: menus),
          ]),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _row([
                // As far in as the line.
                const SizedBox(width: _Line._thumb / 2),
                if (isLive)
                  const _LiveMark()
                else
                  _Elapsed(details: details, style: style),
                const Spacer(),
                if (!isLive)
                  _LengthButton(
                    details: details,
                    style: style,
                    alignment: Alignment.centerRight,
                  ),
                ?_fullScreen(context),
              ]),
              if (!isLive) _line(context),
            ],
          ),
        ),
      ],
    );
  }
}

// The space round the controls: more where the window has a camera or rounded
// corners.
EdgeInsets _paddingOf(BuildContext context, RawPlayerDetails details) {
  final side = details.hasMouse ? MinimalSpacing.s12 : MinimalSpacing.s8;
  final edge = details.isFullScreen
      ? MediaQuery.paddingOf(context)
      : EdgeInsets.zero;
  return EdgeInsets.fromLTRB(
    math.max(side, edge.left),
    math.max(MinimalSpacing.s8, edge.top),
    math.max(side, edge.right),
    math.max(details.hasMouse ? MinimalSpacing.s8 : 0, edge.bottom),
  );
}

// How high the line and the row at the bottom are.
double _barHeight(BuildContext context, RawPlayerDetails details) {
  final t = context.minimalTheme, style = _timeStyle(t);
  final text = MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14);
  return math.max(_cellOf(context).height, text * (style.height ?? 1.5)) +
      (details.playback.isLive ? 0 : _lineHeight(hasMouse: details.hasMouse));
}

// How much space the large buttons of a finger leave under them: in a low picture
// they are in the middle of what is above the line.
double _liftOf(BuildContext context, RawPlayerDetails details, double height) =>
    (300 - height).clamp(0, _barHeight(context, details) - MinimalSpacing.s8);

// What is over the picture also without the controls: the subtitles, what a key
// did, the ring while it waits, and what went wrong.
class _AlwaysOver extends StatelessWidget {
  const _AlwaysOver({required this.details, required this.controls});

  final RawPlayerDetails details;
  final MinimalVideoControls controls;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme, motion = MinimalMotion.of(context);
    final error = controls.errorText, caption = controls.caption;
    final notice = details.notice;
    final padding = _paddingOf(context, details);
    final shows = details.showsControls;
    final Widget middle;
    if (error != null) {
      middle = Container(
        key: const ValueKey('error'),
        constraints: const BoxConstraints(maxWidth: 360),
        padding: const EdgeInsets.all(MinimalSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: t.body.c(t.foreground),
                textAlign: TextAlign.center,
              ),
            ),
            if (controls.onRetry != null) ...[
              const SizedBox(height: MinimalSpacing.s12),
              MinimalButton(
                variant: MinimalButtonVariant.secondary,
                onPressed: () => controls.onRetry?.call(),
                child: Text(
                  RawWidgetsLocalizations.of(context).retryButtonLabel,
                ),
              ),
            ],
          ],
        ),
      );
    } else if (notice != null) {
      middle = _Notice(key: ValueKey(notice.kind), notice: notice);
    } else if (details.isWaiting && (details.hasMouse || !shows)) {
      middle = const MinimalCircularProgressIndicator(
        key: ValueKey('waiting'),
        size: 40,
        strokeWidth: 3,
      );
    } else {
      middle = const SizedBox.shrink();
    }
    // A step back shows at the left and one on at the right, as it was tapped.
    final side = switch (notice?.kind) {
      RawPlayerNoticeKind.back => -.66,
      RawPlayerNoticeKind.forward => .66,
      _ => 0.0,
    };
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: shows || error != null ? 1 : 0,
              duration: motion.base,
              curve: motion.curve,
              child: _Shade(isEverywhere: !details.hasMouse || error != null),
            ),
          ),
        ),
        if (caption != null && caption.trim().isNotEmpty)
          Positioned.fill(
            child: IgnorePointer(
              child: Padding(
                padding: EdgeInsets.only(
                  left: padding.left,
                  right: padding.right,
                ),
                child: _Caption(caption, details: details, padding: padding),
              ),
            ),
          ),
        Positioned.fill(
          child: IgnorePointer(
            ignoring: error == null,
            child: Align(
              alignment: Alignment(error == null ? side : 0, 0),
              child: AnimatedSwitcher(duration: motion.fast, child: middle),
            ),
          ),
        ),
      ],
    );
  }
}

// What the subtitles say now: at the bottom, or above the controls.
class _Caption extends StatelessWidget {
  const _Caption(this.text, {required this.details, required this.padding});

  final String text;
  final RawPlayerDetails details;
  final EdgeInsets padding;

  static final _letter = RegExp(r'\p{L}', unicode: true);

  // Subtitles are often in another language than the app, so their first letter
  // says where they begin.
  TextDirection get _direction {
    final letter = _letter.stringMatch(text)?.runes.first ?? 0;
    final isRightToLeft =
        letter >= 0x590 && letter <= 0x8FF ||
        letter >= 0xFB1D && letter <= 0xFDFF ||
        letter >= 0xFE70 && letter <= 0xFEFC;
    return isRightToLeft ? TextDirection.rtl : TextDirection.ltr;
  }

  static const _space = EdgeInsets.symmetric(
    horizontal: MinimalSpacing.s8,
    vertical: MinimalSpacing.s4,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final t = context.minimalTheme, motion = MinimalMotion.of(context);
      final style = (details.isFullScreen && details.hasMouse ? t.h3 : t.body)
          .c(const Color(0xFFFFFFFF));
      final direction = _direction;
      final widest = math.min<double>(640, box.maxWidth);
      final shows = details.showsControls;
      var fits = true;
      if (shows && !details.hasMouse) {
        // The large buttons are in the middle. In a low picture there may be no
        // room under them, and a tap shows the subtitles again.
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: direction,
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: math.max(0, widest - _space.horizontal));
        final height = painter.height + _space.vertical;
        painter.dispose();
        final inner = box.maxHeight - padding.vertical;
        final buttons =
            padding.top +
            (inner - _liftOf(context, details, inner)) / 2 +
            MinimalIconSize.i32 / 2;
        fits =
            buttons + height <=
            box.maxHeight - padding.bottom - _barHeight(context, details);
      }
      return AnimatedOpacity(
        opacity: fits ? 1 : 0,
        duration: motion.base,
        curve: motion.curve,
        child: AnimatedPadding(
          duration: motion.base,
          curve: motion.curve,
          padding: EdgeInsets.only(
            bottom:
                padding.bottom +
                (shows ? _barHeight(context, details) : MinimalSpacing.s8),
          ),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              constraints: BoxConstraints(maxWidth: widest),
              padding: _space,
              decoration: minimalFrame(
                t.shapes.mark,
                fill: const Color(0xB8000000),
              ),
              child: Text(
                text,
                style: style,
                textAlign: TextAlign.center,
                textDirection: direction,
              ),
            ),
          ),
        ),
      );
    },
  );
}

// Darkens the picture under the controls: at the bottom, where they are with a
// mouse, or everywhere.
class _Shade extends StatelessWidget {
  const _Shade({required this.isEverywhere});

  final bool isEverywhere;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0, .45, 1],
        colors: [
          Color(isEverywhere ? 0x73000000 : 0x00000000),
          Color(isEverywhere ? 0x73000000 : 0x00000000),
          const Color(0xBF000000),
        ],
      ),
    ),
  );
}

// What a key or a tap has just done.
class _Notice extends StatelessWidget {
  const _Notice({super.key, required this.notice});

  final RawPlayerNotice notice;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    const ink = Color(0xFFFFFFFF);
    final glyph = switch (notice.kind) {
      RawPlayerNoticeKind.play => MinimalGlyphs.play,
      RawPlayerNoticeKind.pause => MinimalGlyphs.pause,
      RawPlayerNoticeKind.back => MinimalGlyphs.skipBack,
      RawPlayerNoticeKind.forward => MinimalGlyphs.skipForward,
      RawPlayerNoticeKind.volume => MinimalGlyphs.sound,
      RawPlayerNoticeKind.muted => MinimalGlyphs.muted,
      RawPlayerNoticeKind.subtitle => MinimalGlyphs.subtitles,
      RawPlayerNoticeKind.chapter => MinimalGlyphs.chapters,
      RawPlayerNoticeKind.speed => null,
    };
    // The icon alone says that it plays.
    final says =
        notice.kind != RawPlayerNoticeKind.play &&
        notice.kind != RawPlayerNoticeKind.pause;
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 240),
        padding: const EdgeInsets.all(MinimalSpacing.s12),
        decoration: minimalFrame(t.shapes.small, fill: const Color(0xB8000000)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (glyph != null)
              MinimalGlyph(glyph, size: MinimalIconSize.i24, color: ink),
            if (glyph != null && says)
              const SizedBox(height: MinimalSpacing.s4),
            if (says)
              Text(
                notice.label,
                style: _timeStyle(t).medium.c(ink),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),
    );
  }
}

// An icon button in the ink of what it stands on, with its name for a mouse.
class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.glyph,
    required this.label,
    required this.onPressed,
  });

  final RawGlyph glyph;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => MinimalTooltip(
    message: label,
    child: MinimalIconButton(
      MinimalGlyph(glyph),
      semanticLabel: label,
      onPressed: onPressed,
      style: MinimalStyle(
        foregroundColor: WidgetStatePropertyAll(
          context.minimalTheme.foreground,
        ),
      ),
    ),
  );
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({
    required this.details,
    this.isLarge = false,
    this.isFilled = false,
  });

  final RawPlayerDetails details;
  final bool isLarge;
  final bool isFilled;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme, playback = details.playback;
    final words = RawWidgetsLocalizations.of(context);
    final (glyph, label) = playback.isPlaying
        ? (MinimalGlyphs.pause, words.pauseButtonLabel)
        : playback.isAtEnd
        ? (MinimalGlyphs.playAgain, words.playAgainButtonLabel)
        : (MinimalGlyphs.play, words.playButtonLabel);
    final ink = isFilled ? t.background : t.foreground;
    final icon = isLarge ? MinimalIconSize.i32 : MinimalIconSize.i20;
    final button = MinimalIconButton(
      // Waiting, it still pauses. Over a picture with a mouse the ring turns in
      // the middle.
      details.isWaiting && (isLarge || isFilled)
          ? ExcludeSemantics(
              child: MinimalCircularProgressIndicator(
                size: icon,
                strokeWidth: isLarge ? 3 : 2,
                style: MinimalStyle(
                  foregroundColor: WidgetStatePropertyAll(ink),
                  backgroundColor: WidgetStatePropertyAll(
                    ink.withValues(alpha: .25),
                  ),
                ),
              ),
            )
          : MinimalGlyph(glyph),
      semanticLabel: label,
      focusNode: details.playFocusNode,
      onPressed: details.playOrPause,
      size: isFilled ? MinimalButtonSize.large : MinimalButtonSize.medium,
      style: MinimalStyle(
        foregroundColor: WidgetStatePropertyAll(ink),
        backgroundColor: isFilled ? WidgetStatePropertyAll(t.foreground) : null,
        iconSize: WidgetStatePropertyAll(icon),
        fixedSize: isLarge
            ? const WidgetStatePropertyAll(Size.square(64))
            : null,
        shape: isFilled || isLarge
            ? const WidgetStatePropertyAll(CircleBorder())
            : null,
      ),
    );
    final padded = isFilled
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: MinimalSpacing.s4),
            child: button,
          )
        : button;
    return isLarge ? padded : MinimalTooltip(message: label, child: padded);
  }
}

class _SkipButton extends StatelessWidget {
  const _SkipButton({
    required this.by,
    required this.isForward,
    required this.onPressed,
    this.isLarge = false,
  });

  final Duration by;
  final bool isForward;
  final bool isLarge;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = RawWidgetsLocalizations.of(context);
    final seconds = by.inSeconds;
    final label =
        '${isForward ? words.skipForwardLabel : words.skipBackLabel}, '
        '${words.secondCountLabel(seconds)}';
    final size = isLarge ? MinimalIconSize.i32 : MinimalIconSize.i24;
    final button = MinimalIconButton(
      ExcludeSemantics(
        child: Stack(
          alignment: Alignment.center,
          children: [
            MinimalGlyph(
              isForward ? MinimalGlyphs.skipForward : MinimalGlyphs.skipBack,
              size: size,
              color: t.foreground,
            ),
            // Three digits don't fit into the circle.
            if (seconds < 100)
              Text(
                words.formatDecimal(seconds),
                textScaler: TextScaler.noScaling,
                style: t.caption.copyWith(
                  color: t.foreground,
                  fontSize: size * .36,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0,
                ),
              ),
          ],
        ),
      ),
      semanticLabel: label,
      onPressed: onPressed,
      style: MinimalStyle(
        iconSize: WidgetStatePropertyAll(size),
        fixedSize: isLarge
            ? const WidgetStatePropertyAll(Size.square(48))
            : null,
        shape: isLarge ? const WidgetStatePropertyAll(CircleBorder()) : null,
      ),
    );
    return isLarge ? button : MinimalTooltip(message: label, child: button);
  }
}

// How far it has played. A screen reader has that on the line.
class _Elapsed extends StatelessWidget {
  const _Elapsed({required this.details, required this.style});

  final RawPlayerDetails details;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return ExcludeSemantics(
      child: ValueListenableBuilder(
        valueListenable: details.position,
        builder: (context, position, _) => Text(
          words.formatPlaybackTime(position),
          style: style,
          textDirection: TextDirection.ltr,
          maxLines: 1,
          softWrap: false,
        ),
      ),
    );
  }
}

// The length, or the time that is left: a press changes between them.
class _LengthButton extends StatelessWidget {
  const _LengthButton({
    required this.details,
    required this.style,
    this.alignment = Alignment.centerLeft,
  });

  final RawPlayerDetails details;
  final TextStyle style;

  /// Where the text is in what can be pressed.
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    final length = details.playback.duration ?? Duration.zero;
    Widget button(String text, String label) => MinimalPressable(
      semanticLabel: label,
      onPressed: details.toggleTimeLeft,
      outset: const EdgeInsets.all(MinimalSpacing.s4),
      tapAlignment: alignment,
      child: ExcludeSemantics(
        child: Text(
          text,
          style: style,
          textDirection: TextDirection.ltr,
          maxLines: 1,
          softWrap: false,
        ),
      ),
    );
    if (!details.showsTimeLeft) {
      final text = words.formatPlaybackTime(length);
      return button(text, text);
    }
    return ValueListenableBuilder(
      valueListenable: details.position,
      builder: (context, position, _) {
        final left = position > length ? Duration.zero : length - position;
        return button(
          '−${words.formatPlaybackTime(left)}',
          words.timeLeftLabel(left),
        );
      },
    );
  }
}

// In place of the line and the times of something live.
class _LiveMark extends StatelessWidget {
  const _LiveMark();

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: t.destructive,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: MinimalSpacing.s8),
        Text(
          RawWidgetsLocalizations.of(context).liveLabel,
          style: t.bodySmall.medium.c(t.foreground),
        ),
      ],
    );
  }
}

// A choice of the player: a button of its own where there is room, and else an
// entry of the one menu.
class _PlayerMenu {
  const _PlayerMenu({
    required this.label,
    required this.value,
    required this.items,
    this.glyph,
    this.onPressed,
  });

  final String label;

  /// What is chosen, in the one menu.
  final String value;
  final List<MinimalMenuItem> items;

  /// Its icon; null shows [value].
  final RawGlyph? glyph;

  /// In place of [items], for what is only on or off.
  final VoidCallback? onPressed;

  double width(BuildContext context, TextStyle style) => math.max(
    _cellOf(context).width,
    glyph != null
        ? 0
        : _textWidth(context, value, style.medium) + 2 * MinimalSpacing.s8,
  );

  Widget button(BuildContext context, TextStyle style) {
    final t = context.minimalTheme, height = _square(t);
    return MinimalTooltip(
      message: label,
      child: MinimalMenu(
        semanticLabel: glyph == null ? '$label, $value' : label,
        items: items,
        child: glyph != null
            ? SizedBox.square(
                dimension: height,
                child: Center(child: MinimalGlyph(glyph!, color: t.foreground)),
              )
            : ExcludeSemantics(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: height,
                    minWidth: height,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: MinimalSpacing.s8,
                    ),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: Text(
                        value,
                        style: style.medium,
                        maxLines: 1,
                        softWrap: false,
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

_PlayerMenu _speedMenu(BuildContext context, RawPlayerDetails details) {
  final words = RawWidgetsLocalizations.of(context);
  return _PlayerMenu(
    label: words.speedLabel,
    value: details.speedLabel(details.playback.speed),
    items: [
      for (final speed in details.speeds)
        MinimalMenuItem(
          speed == 1 ? words.normalSpeedLabel : details.speedLabel(speed),
          selected: speed == details.playback.speed,
          onPressed: () => details.setSpeed?.call(speed),
        ),
    ],
  );
}

// From the one that stays longest in the row to the one that leaves it first.
List<_PlayerMenu> _menusOf(
  BuildContext context,
  RawPlayerDetails details,
  MinimalVideoControls controls,
) {
  final words = RawWidgetsLocalizations.of(context);
  return [
    if (details.setSubtitle != null)
      _PlayerMenu(
        label: words.subtitlesLabel,
        value:
            controls.subtitles
                .where((track) => track.id == controls.subtitle)
                .firstOrNull
                ?.label ??
            words.subtitlesOffLabel,
        glyph: MinimalGlyphs.subtitles,
        items: [
          MinimalMenuItem(
            words.subtitlesOffLabel,
            selected: controls.subtitle == null,
            onPressed: () => details.setSubtitle?.call(null),
          ),
          for (final track in controls.subtitles)
            MinimalMenuItem(
              track.label,
              selected: track.id == controls.subtitle,
              onPressed: () => details.setSubtitle?.call(track.id),
            ),
        ],
      ),
    if (details.setSpeed != null) _speedMenu(context, details),
    if (controls.chapters.isNotEmpty && details.seek != null)
      _PlayerMenu(
        label: words.chaptersLabel,
        value: details.chapter?.label ?? '',
        glyph: MinimalGlyphs.chapters,
        items: [
          for (final chapter in controls.chapters)
            MinimalMenuItem(
              '${words.formatPlaybackTime(chapter.start)}  ${chapter.label}',
              selected: chapter == details.chapter,
              onPressed: () => details.seek?.call(chapter.start),
            ),
        ],
      ),
  ];
}

_PlayerMenu _soundMenu(BuildContext context, RawPlayerDetails details) {
  final words = RawWidgetsLocalizations.of(context);
  return _PlayerMenu(
    label: details.isMuted ? words.unmuteButtonLabel : words.muteButtonLabel,
    value: '',
    glyph: details.isMuted ? MinimalGlyphs.muted : MinimalGlyphs.sound,
    items: const [],
    onPressed: details.toggleMute,
  );
}

// One menu for what has no room of its own. Each entry opens its own list at the
// same place.
class _MoreButton extends StatelessWidget {
  const _MoreButton({required this.menus});

  final List<_PlayerMenu> menus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final label = MinimalLocalizations.of(context).moreActions;
    return MinimalTooltip(
      message: label,
      child: Builder(
        builder: (context) => MinimalMenu(
          semanticLabel: label,
          items: [
            for (final menu in menus)
              MinimalMenuItem(
                menu.value.isEmpty
                    ? menu.label
                    : '${menu.label} · ${menu.value}',
                icon: MinimalGlyph(menu.glyph ?? MinimalGlyphs.speed),
                onPressed: menu.onPressed ?? () => _open(context, menu),
              ),
          ],
          child: SizedBox.square(
            dimension: _square(t),
            child: Center(
              child: MinimalGlyph(RawGlyph.more, color: t.foreground),
            ),
          ),
        ),
      ),
    );
  }

  void _open(BuildContext context, _PlayerMenu menu) {
    final box = context.findRenderObject();
    if (!context.mounted || box is! RenderBox) return;
    showMinimalMenu(
      context,
      anchor: box.localToGlobal(Offset.zero) & box.size,
      semanticLabel: menu.label,
      items: menu.items,
    );
  }
}

class _SpeedButton extends StatelessWidget {
  const _SpeedButton({required this.details});

  final RawPlayerDetails details;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return _speedMenu(
      context,
      details,
    ).button(context, _timeStyle(t).c(t.foreground));
  }
}

class _SoundButton extends StatelessWidget {
  const _SoundButton({required this.details});

  final RawPlayerDetails details;

  @override
  Widget build(BuildContext context) {
    final words = RawWidgetsLocalizations.of(context);
    return _ActionButton(
      glyph: details.isMuted ? MinimalGlyphs.muted : MinimalGlyphs.sound,
      label: details.isMuted ? words.unmuteButtonLabel : words.muteButtonLabel,
      onPressed: details.toggleMute!,
    );
  }
}

// How wide the slider for the sound is, with the space after it.
const double _loudness = 72 + MinimalSpacing.s12;

class _Loudness extends StatelessWidget {
  const _Loudness({required this.details});

  final RawPlayerDetails details;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final words = RawWidgetsLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: MinimalSpacing.s12),
      child: SizedBox(
        width: _loudness - MinimalSpacing.s12,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: MinimalSlider(
            label: Text(words.volumeLabel),
            showLabel: false,
            value: details.playback.volume.clamp(0, 1),
            format: words.formatPercent,
            onChanged: details.setVolume,
            style: MinimalStyle(
              backgroundColor: WidgetStatePropertyAll(t.foreground),
              foregroundColor: WidgetStatePropertyAll(t.foreground),
              side: const WidgetStatePropertyAll(BorderSide.none),
              sideColor: WidgetStatePropertyAll(
                t.foreground.withValues(alpha: .3),
              ),
              fixedSize: const WidgetStatePropertyAll(Size.square(12)),
            ),
          ),
        ),
      ),
    );
  }
}

// The line with its thumb, and the time where people point.
class _Line extends StatelessWidget {
  const _Line({
    required this.details,
    required this.color,
    this.reachesEdges = false,
    this.previewBuilder,
  });

  final RawPlayerDetails details;

  /// What has played.
  final Color color;

  /// Whether the line begins where the text under it does, and not as far in as
  /// the icons of the buttons.
  final bool reachesEdges;

  final Widget Function(BuildContext context, Duration position)?
  previewBuilder;

  static const double _thumb = 14;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return RawPlayerLine(
      details: details,
      thumbSize: Size(_thumb, _lineHeight(hasMouse: details.hasMouse)),
      trackBuilder: (context, line) => CustomPaint(
        size: Size.infinite,
        painter: _LinePainter(
          line,
          color: color,
          reachesEdges: reachesEdges,
          rest: t.foreground,
          ring: t.ring,
          ringWidth: t.focusWidth,
        ),
      ),
      bubbleBuilder: (context, line) {
        final words = RawWidgetsLocalizations.of(context);
        final preview = previewBuilder?.call(context, line.pointed!);
        return Padding(
          padding: const EdgeInsets.only(bottom: MinimalSpacing.s4),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: MinimalSpacing.s8,
              vertical: MinimalSpacing.s4,
            ),
            decoration: minimalFrame(
              t.shapes.small,
              fill: t.card,
              side: minimalLineSide(t.border, t.hairline),
              shadows: t.shadowMd,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (preview != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: MinimalSpacing.s4,
                    ),
                    child: minimalClip(t.shapes.mark, child: preview),
                  ),
                if (line.chapter case final chapter?)
                  Text(
                    chapter.label,
                    style: t.caption.c(t.foreground),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                Text(
                  words.formatPlaybackTime(line.pointed!),
                  style: t.caption
                      .copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      )
                      .c(
                        line.chapter == null ? t.foreground : t.mutedForeground,
                      ),
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(
    this.line, {
    required this.color,
    required this.reachesEdges,
    required this.rest,
    required this.ring,
    required this.ringWidth,
  });

  final RawPlayerLineDetails line;
  final Color color;
  final bool reachesEdges;
  final Color rest;
  final Color ring;
  final double ringWidth;

  static const double _height = 4;
  static const double _gap = 3;

  @override
  void paint(Canvas canvas, Size size) {
    final left = line.inset, width = size.width - 2 * line.inset;
    final middle = size.height / 2;
    double at(double fraction) => left + width * fraction;
    final over = reachesEdges ? left : 0.0;
    final starts = [0.0, ...line.chapterFractions, 1.0];
    void bar(double from, double to, Color color) {
      if (to <= from) return;
      for (var i = 0; i + 1 < starts.length; i++) {
        final isFirst = i == 0, isLast = i + 2 == starts.length;
        final start = at(starts[i]) + (isFirst ? -over : _gap / 2);
        final end = at(starts[i + 1]) + (isLast ? over : -_gap / 2);
        final a = from == 0 ? start : math.max(start, at(from));
        final b = to == 1 ? end : math.min(end, at(to));
        if (b <= a) continue;
        canvas
          ..save()
          ..clipRect(Rect.fromLTRB(a, 0, b, size.height))
          ..drawRRect(
            RRect.fromRectAndCorners(
              Rect.fromLTRB(
                start,
                middle - _height / 2,
                end,
                middle + _height / 2,
              ),
              topLeft: Radius.circular(isFirst ? _height / 2 : 0),
              bottomLeft: Radius.circular(isFirst ? _height / 2 : 0),
              topRight: Radius.circular(isLast ? _height / 2 : 0),
              bottomRight: Radius.circular(isLast ? _height / 2 : 0),
            ),
            Paint()..color = color,
          )
          ..restore();
      }
    }

    bar(line.fraction, 1, rest.withValues(alpha: .2));
    bar(line.fraction, line.loadedFraction, rest.withValues(alpha: .28));
    bar(0, line.fraction, color);

    if (line.states.contains(WidgetState.disabled)) return;
    final thumb = Offset(at(line.fraction), middle);
    final radius = line.states.contains(WidgetState.dragged)
        ? line.inset + 1
        : line.inset;
    canvas.drawCircle(thumb, radius, Paint()..color = color);
    if (line.states.contains(WidgetState.focused)) {
      canvas.drawCircle(
        thumb,
        radius + 2 + ringWidth / 2,
        Paint()
          ..color = ring
          ..style = PaintingStyle.stroke
          ..strokeWidth = ringWidth,
      );
    }
  }

  @override
  bool shouldRepaint(_LinePainter oldDelegate) => true;
}
