/// Progress, waiting and messages: [StudioProgressBar], [StudioSpinner],
/// [StudioLampRing], [StudioSkeleton], [StudioStatusView] and [StudioBanner].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'component_themes.dart';
import 'button.dart';
import 'surface.dart';
import 'theme.dart';
import 'lettering.dart';
import 'glyphs.dart';
import 'parts/on_glass.dart';

bool _still(BuildContext context) => rawReduceMotionOf(context);

/// A progress bar made of small lights. Without a [value] a short run of them
/// moves to and fro.
///
/// ```dart
/// StudioProgressBar(value: 0.4, semanticLabel: 'Uploading')
/// ```
class StudioProgressBar extends StatefulWidget {
  /// A progress bar at [value], from 0 to 1.
  const StudioProgressBar({
    super.key,
    this.value,
    this.semanticLabel,
    this.segments = 24,
    this.color,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.progressBar].
  final StudioStyle? style;

  /// How far it is, from 0 to 1; null when that isn't known.
  final double? value;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How many lights it has.
  final int segments;

  /// The colour of the lights; null uses the theme's.
  final Color? color;

  @override
  State<StudioProgressBar> createState() => _StudioProgressBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('value', value, defaultValue: null));
  }
}

class _StudioProgressBarState extends State<StudioProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _run();
  }

  @override
  void didUpdateWidget(StudioProgressBar old) {
    super.didUpdateWidget(old);
    _run();
  }

  void _run() {
    final wait = widget.value == null && !_still(context);
    if (wait && !_sweep.isAnimating) {
      _sweep.repeat(reverse: true);
    } else if (!wait && _sweep.isAnimating) {
      _sweep.stop();
    }
  }

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: widget.style,
    component: StudioTheme.of(context).components.progressBar,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    final value = widget.value;
    return RawProgressSemantics(
      semanticLabel: widget.semanticLabel,
      value: value,
      child: LimitedBox(
        maxWidth: 160,
        child: SizedBox(
          height: 14,
          child: StudioSurface(
            decoration:
                RawStyleOf([
                  widget.style,
                  StudioTheme.of(context).components.progressBar,
                ], const {}).reliefOn(
                  c.readoutDecoration.copyWith(
                    radius: StudioTheme.of(context).radiusCap + 1,
                  ),
                ),
            child: Padding(
              padding: const EdgeInsets.all(StudioMetrics.lip),
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _sweep,
                  builder: (context, _) => CustomPaint(
                    size: Size.infinite,
                    painter: _SegmentsPainter(
                      segments: widget.segments,
                      value: value,
                      sweep: _sweep.value,
                      lit: widget.color ?? c.readoutLit,
                      off: c.lampOff.withValues(alpha: 0.35),
                      rtl: Directionality.of(context) == TextDirection.rtl,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentsPainter extends CustomPainter {
  _SegmentsPainter({
    required this.segments,
    required this.value,
    required this.sweep,
    required this.lit,
    required this.off,
    required this.rtl,
  });

  final int segments;
  final double? value;
  final double sweep;
  final Color lit;
  final Color off;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    const gap = 2.0;
    final w = (size.width - gap * (segments - 1)) / segments;
    final run = math.max(3, segments ~/ 5);
    final from = value == null ? (sweep * (segments - run)).round() : 0;
    final to = value == null
        ? from + run
        : (value!.clamp(0, 1) * segments).round();
    for (var i = 0; i < segments; i++) {
      final at = rtl ? segments - 1 - i : i;
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(at * (w + gap), 0, w, size.height),
        const Radius.circular(1.5),
      );
      final on = i >= from && i < to;
      if (on) {
        paintSoftShadow(
          canvas,
          r,
          color: lit.withValues(alpha: 0.45),
          sigma: 2,
        );
      }
      canvas.drawRRect(r, Paint()..color = on ? lit : off);
    }
  }

  @override
  bool shouldRepaint(_SegmentsPainter old) =>
      old.value != value ||
      old.sweep != sweep ||
      old.lit != lit ||
      old.off != off ||
      old.segments != segments ||
      old.rtl != rtl;
}

/// A ring of small lights that are on up to [lit], as for progress in little
/// space.
///
/// ```dart
/// StudioLampRing(lit: 0.6, size: 32, semanticLabel: 'Exported')
/// ```
class StudioLampRing extends StatelessWidget {
  /// A ring that is lit up to [lit], from 0 to 1.
  const StudioLampRing({
    super.key,
    required this.lit,
    this.size = 32,
    this.lamps = 10,
    this.semanticLabel,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.lampRing].
  ///
  /// Doesn't use `depth`.
  final StudioStyle? style;

  /// How far it is lit, from 0 to 1.
  final double lit;

  /// The diameter.
  final double size;

  /// How many lights it has.
  final int lamps;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.lampRing,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    return RawProgressSemantics(
      semanticLabel: semanticLabel,
      value: lit,
      child: CustomPaint(
        size: Size.square(size),
        painter: _RingPainter(
          lamps: lamps,
          head: (lit.clamp(0, 1) * lamps).round(),
          trail: 0,
          lit: c.indicator,
          off: c.lampOff,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('lit', lit));
  }
}

/// A light that goes round a ring while something loads. With Reduce Motion it
/// stands still.
///
/// ```dart
/// const StudioSpinner(size: 24, semanticLabel: 'Loading')
/// ```
class StudioSpinner extends StatefulWidget {
  /// A spinner with a diameter of [size].
  const StudioSpinner({
    super.key,
    this.size = 32,
    this.semanticLabel,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.spinner].
  ///
  /// Doesn't use `depth`.
  final StudioStyle? style;

  /// The diameter.
  final double size;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  State<StudioSpinner> createState() => _StudioSpinnerState();
}

class _StudioSpinnerState extends State<StudioSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_still(context)) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: widget.style,
    component: StudioTheme.of(context).components.spinner,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    const lamps = 8;
    return Semantics(
      label: widget.semanticLabel,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _turn,
          builder: (context, _) => CustomPaint(
            size: Size.square(widget.size),
            painter: _RingPainter(
              lamps: lamps,
              head: (_turn.value * lamps).floor() + 1,
              trail: 3,
              lit: c.indicator,
              off: c.lampOff,
              chase: true,
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.lamps,
    required this.head,
    required this.trail,
    required this.lit,
    required this.off,
    this.chase = false,
  });

  final int lamps;
  final int head;
  final int trail;
  final Color lit;
  final Color off;
  final bool chase;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final dot = math.max(2.0, r * 0.22);
    final centre = size.center(Offset.zero);
    for (var i = 0; i < lamps; i++) {
      final angle = -math.pi / 2 + 2 * math.pi * i / lamps;
      final p = centre + Offset(math.cos(angle), math.sin(angle)) * (r - dot);
      double strength;
      if (chase) {
        final behind = (head - 1 - i) % lamps;
        strength = behind <= trail ? 1 - behind / (trail + 1) : 0;
      } else {
        strength = i < head ? 1 : 0;
      }
      if (strength > 0) {
        paintSoftShadow(
          canvas,
          RRect.fromRectXY(
            Rect.fromCircle(center: p, radius: dot * 1.6),
            dot * 1.6,
            dot * 1.6,
          ),
          color: lit.withValues(alpha: 0.35 * strength),
          sigma: 2,
        );
      }
      canvas.drawCircle(
        p,
        dot,
        Paint()..color = Color.lerp(off, lit, strength)!,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.head != head ||
      old.trail != trail ||
      old.lit != lit ||
      old.off != off ||
      old.lamps != lamps ||
      old.chase != chase;
}

/// A placeholder in the shape of content that still loads, which slowly gets
/// brighter and darker. With Reduce Motion it stays the same.
///
/// ```dart
/// const StudioSkeleton(width: 200, height: 16)
/// ```
class StudioSkeleton extends StatefulWidget {
  /// A placeholder of [width] by [height], as for a line of text or a picture.
  const StudioSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.skeleton].
  ///
  /// Doesn't use `depth`.
  final StudioStyle? style;

  /// The width; null fills the available width, or is 160 in a [Row], which
  /// sets no limit.
  final double? width;

  /// The height.
  final double height;

  /// The radius of its corners; null uses [StudioThemeData.radiusSmall].
  final double? radius;

  @override
  State<StudioSkeleton> createState() => _StudioSkeletonState();
}

class _StudioSkeletonState extends State<StudioSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breathe = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_still(context)) {
      _breathe.stop();
    } else if (!_breathe.isAnimating) {
      _breathe.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breathe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: widget.style,
    component: StudioTheme.of(context).components.skeleton,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final c = StudioTheme.of(context).colors;
    return ExcludeSemantics(
      child: LimitedBox(
        maxWidth: widget.width ?? 160,
        child: SizedBox(
          width: widget.width ?? double.infinity,
          height: widget.height,
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _breathe,
              builder: (context, _) => DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    widget.radius ?? StudioTheme.of(context).radiusSmall,
                  ),
                  color: Color.lerp(
                    c.displayLow,
                    c.display,
                    Curves.easeInOut.transform(_breathe.value),
                  ),
                  border: Border.all(color: c.displayLine),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _StatusKind { empty, error, loading }

/// A message in place of content: that there is nothing yet, that it failed
/// ([StudioStatusView.error]) or that it is loading
/// ([StudioStatusView.loading]). It has an icon, a title, a text and a button.
///
/// ```dart
/// StudioStatusView.error(title: Text('Upload failed'), message: Text('The connection dropped at 64%.'), actionLabel: Text('Try again'), onAction: retry)
/// ```
class StudioStatusView extends StatelessWidget {
  /// A message that there is nothing yet.
  const StudioStatusView({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.style,
  }) : _kind = _StatusKind.empty;

  /// Its style, over [StudioComponentThemes.statusView].
  final StudioStyle? style;

  /// A message that something failed.
  const StudioStatusView.error({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.style,
  }) : _kind = _StatusKind.error;

  /// A message that something is loading, with a spinner in place of the icon.
  const StudioStatusView.loading({
    super.key,
    required this.title,
    this.message,
    this.style,
  }) : icon = null,
       actionLabel = null,
       onAction = null,
       _kind = _StatusKind.loading;

  /// The title.
  final Widget title;

  /// A text below the title, as the reason or what to do.
  final Widget? message;

  /// The icon; null uses Studio's own.
  final Widget? icon;

  /// The label of the button. It only shows with an [onAction].
  final Widget? actionLabel;

  /// Called when the button is pressed.
  final VoidCallback? onAction;

  final _StatusKind _kind;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.statusView,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final error = _kind == _StatusKind.error;
    return Semantics(
      container: true,
      liveRegion: error,
      // What it says is read on glass (law 2), never on the bare metal.
      child: StudioSurface(
        decoration:
            RawStyleOf([
              style,
              StudioTheme.of(context).components.statusView,
            ], const {}).reliefOn(
              c.displayDecoration.copyWith(
                radius: StudioTheme.of(context).radiusDisplay,
              ),
            ),
        child: Padding(
          padding: const EdgeInsets.all(StudioSpacing.large),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(
                dimension: 72,
                child: StudioSurface(
                  // A round readout window, the state's glyph lit behind it:
                  // warm white, or red for a failure.
                  // In dark mode a smoked window, so it parts from the dark
                  // glass it is set in.
                  decoration: c.readoutDecoration.copyWith(
                    radius: 36,
                    fill: c.brightness == Brightness.dark
                        ? Color.lerp(c.readout, c.onDisplay, 0.12)
                        : null,
                    fillLow: c.brightness == Brightness.dark
                        ? Color.lerp(c.readoutLow, c.onDisplay, 0.07)
                        : null,
                  ),
                  child: Center(
                    child: _kind == _StatusKind.loading
                        ? const StudioSpinner(size: 32)
                        : IconTheme.merge(
                            data: IconThemeData(
                              size: StudioIconSizes.huge,
                              color: error
                                  ? c.redOnGlass()
                                  : c.onReadout.withValues(alpha: 0.8),
                            ),
                            child:
                                icon ??
                                (error
                                    ? const StudioGlyph(RawGlyph.warning)
                                    : const Icon(LucideIcons.inbox)),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: StudioSpacing.regular),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (error) ...[
                    StudioLamp(on: true, color: c.danger, size: 8),
                    const SizedBox(width: StudioSpacing.small),
                  ],
                  Flexible(
                    child: StudioSlotText(
                      title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.title.copyWith(color: c.onDisplay),
                    ),
                  ),
                ],
              ),
              if (message != null) ...[
                const SizedBox(height: StudioSpacing.small),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: StudioSlotText(
                    message!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.secondary.copyWith(
                      color: c.onDisplayMuted,
                    ),
                  ),
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: StudioSpacing.large),
                StudioButton(
                  StudioSlotText(actionLabel!),
                  icon: error ? const Icon(LucideIcons.rotateCw) : null,
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(EnumProperty<_StatusKind>('kind', _kind));
  }
}

/// A message across the page, with a light at its start that is red with
/// [danger], and optional buttons for an action and to close it.
///
/// ```dart
/// StudioBanner(message: Text('A new version of the mix is ready.'), actionLabel: Text('Listen'), onAction: listen, onClose: dismiss)
/// ```
class StudioBanner extends StatelessWidget {
  /// A banner with [message].
  const StudioBanner({
    super.key,
    required this.message,
    this.title,
    this.actionLabel,
    this.onAction,
    this.onClose,
    this.danger = false,
    this.closeLabel,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.banner].
  final StudioStyle? style;

  /// The message.
  final Widget message;

  /// A bold text before the message.
  final Widget? title;

  /// The label of the action's button. It only shows with an [onAction].
  final Widget? actionLabel;

  /// Called when the action's button is pressed.
  final VoidCallback? onAction;

  /// Called when the button to close is pressed; null has no such button.
  final VoidCallback? onClose;

  /// Whether it is a warning, with a red light.
  final bool danger;

  /// The name of the button to close, for a screen reader; null says "Close" in
  /// the user's language.
  final String? closeLabel;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.banner,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    return Semantics(
      container: true,
      liveRegion: true,
      child: StudioSurface(
        // Words are read on glass (law 2): the strip is a display's.
        decoration:
            RawStyleOf([
              style,
              StudioTheme.of(context).components.banner,
            ], const {}).reliefOn(
              c.displayDecoration.copyWith(
                radius: theme.radiusKey + StudioSpacing.small,
              ),
            ),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: StudioSpacing.regular,
            end: StudioSpacing.small,
            top: StudioSpacing.small,
            bottom: StudioSpacing.small,
          ),
          child: Row(
            children: [
              StudioLamp(on: true, color: danger ? c.danger : null, size: 8),
              const SizedBox(width: StudioSpacing.medium),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: StudioSpacing.small,
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        if (title != null)
                          studioSpanOf(
                            title!,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                            suffix: '  ',
                          ),
                        studioSpanOf(message),
                      ],
                    ),
                    style: theme.textTheme.body.copyWith(color: c.onDisplay),
                  ),
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(width: StudioSpacing.small),
                StudioButton.text(
                  StudioSlotText(actionLabel!),
                  onPressed: onAction,
                ),
              ],
              if (onClose != null)
                StudioIconButton(
                  icon: const StudioGlyph(RawGlyph.close),
                  tooltip:
                      closeLabel ??
                      RawWidgetsLocalizations.of(context).closeButtonLabel,
                  onPressed: onClose,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(FlagProperty('danger', value: danger, ifTrue: 'danger'));
  }
}
