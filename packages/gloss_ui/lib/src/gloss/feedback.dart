/// Banners, messages for an empty or failed page, the spinner and the progress
/// bar.
library;

import 'parts/part_style.dart';

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'button.dart';
import 'surface.dart';
import 'parts/content.dart';
import 'parts/glyph.dart';
import 'theme.dart';
import 'parts/corners.dart';

/// What kind of message a [GlossBanner] is.
enum GlossBannerTone {
  /// Something to know: grey.
  info,

  /// Something done: green.
  success,

  /// Something to watch: amber.
  warning,

  /// Something wrong: red.
  danger,
}

/// The colour of [tone] for its icon, border and text on [colors]. Success
/// stays green with any accent colour.
///
/// ```dart
/// final ink = glossToneColor(GlossTheme.of(context).colors, GlossBannerTone.success);
/// ```
Color glossToneColor(GlossColors colors, GlossBannerTone tone) =>
    _toneInk(colors, tone);

Color _toneInk(GlossColors c, GlossBannerTone tone) => switch (tone) {
  GlossBannerTone.info => c.textSecondary,
  GlossBannerTone.success =>
    c.brightness == Brightness.light
        ? const GlossColors.light().jadeText
        : const GlossColors.dark().jadeText,
  GlossBannerTone.warning =>
    c.brightness == Brightness.light
        ? const Color(0xFF8A5A00)
        : const Color(0xFFE9B85A),
  GlossBannerTone.danger => c.danger,
};

/// A recessed circle with a status icon in [color].
GlossSurfaceDecoration _socket(
  GlossColors c,
  Color color, {
  bool tinted = true,
}) {
  final well = GlossSurfaceDecoration.well(c);
  if (!tinted) return well.copyWith(foreground: color);
  final t = c.brightness == Brightness.light ? 0.10 : 0.16;
  return well.copyWith(
    top: Color.lerp(well.top, color, t),
    middle: Color.lerp(well.middle, color, t),
    bottom: Color.lerp(well.bottom, color, t * 0.7),
    foreground: color,
  );
}

GlossSurfaceDecoration _toneBead(GlossColors c, GlossBannerTone tone) =>
    _socket(c, _toneInk(c, tone), tinted: tone != GlossBannerTone.info);

IconData _toneGlyph(GlossBannerTone tone) => switch (tone) {
  GlossBannerTone.info => LucideIcons.info,
  GlossBannerTone.success => LucideIcons.check,
  GlossBannerTone.warning => LucideIcons.triangleAlert,
  GlossBannerTone.danger => LucideIcons.circleAlert,
};

/// A message that stays on the page until it is dealt with, with an icon for
/// its tone and [actions] below. A screen reader reads warnings and errors when
/// they appear.
///
/// ```dart
/// GlossBanner(title: Text('Your week did not sync'), message: Text('Changes stay on this phone until it does.'), tone: GlossBannerTone.danger, actions: [GlossButton(child: Text('Try again'), onPressed: () {})])
/// ```
class GlossBanner extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  // The title's capitals stand level with the middle of the 32 bead beside
  // it: the label's line is 22 tall, so it drops 5.
  static const double _titleDrop = 5;

  /// A banner saying [title].
  const GlossBanner({
    super.key,
    required this.title,
    this.message,
    this.tone = GlossBannerTone.info,
    this.icon,
    this.actions = const [],
    this.live,
    this.style,
  });

  /// The news.
  final Widget title;

  /// More about it.
  final Widget? message;

  /// What kind of news.
  final GlossBannerTone tone;

  /// The icon; the tone's when null.
  final Widget? icon;

  /// Buttons below the text.
  final List<Widget> actions;

  /// Whether a screen reader reads it when it appears; null does so for
  /// warnings and errors.
  final bool? live;

  /// Its style, over [GlossThemeData.bannerStyle].
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).bannerStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.bannerStyle], const {});
    // A level porcelain plate (it holds news, it is not an object to lift),
    // glazed faintly in its tone, its rim in the tone too.
    final ink = _toneInk(c, tone);
    final porcelain =
        GlossSurfaceDecoration.porcelain(
          c,
          radius: glossCorner(theme, RawCorner.large),
        ).copyWith(
          shape: glossMould(layered, theme),
          side: layered.side,
          depth: layered.depth,
          shadows: layered.shadows,
          corners: glossCornersOf(
            theme,
            layered,
            RawCorner.large,
            Directionality.of(context),
          ),
        );
    final glaze = tone == GlossBannerTone.info
        ? 0.0
        : c.brightness == Brightness.light
        ? 0.06
        : 0.07;
    var plate = porcelain.copyWith(
      lift: 0,
      top: Color.lerp(porcelain.top, ink, glaze * 0.6),
      middle: Color.lerp(porcelain.middle, ink, glaze),
      bottom: Color.lerp(porcelain.bottom, ink, glaze),
    );
    if (layered.backgroundColor != null) {
      plate = plate.glazed(layered.backgroundColor!);
    }
    final bead = _toneBead(c, tone);
    final speaks =
        live ??
        (tone == GlossBannerTone.danger || tone == GlossBannerTone.warning);
    return Semantics(
      container: true,
      liveRegion: speaks,
      child: GlossSurface(
        decoration: plate.copyWith(
          foreground: c.text,
          edge: tone == GlossBannerTone.info
              ? null
              : ink.withValues(alpha: 0.4),
        ),
        child: Padding(
          padding: const EdgeInsets.all(GlossSpacing.regular),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox.square(
                dimension: 32,
                child: GlossSurface(
                  decoration: bead,
                  child: Center(
                    child: IconTheme.merge(
                      data: IconThemeData(size: 18, color: bead.foreground),
                      child: icon ?? GlossRoleIcon(_toneGlyph(tone)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: GlossSpacing.medium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: _titleDrop),
                      child: glossContent(
                        title,
                        style: theme.textTheme.label
                            .copyWith(color: c.text)
                            .merge(layered.textStyle),
                      ),
                    ),
                    if (message != null) ...[
                      const SizedBox(height: GlossMetrics.lineGap),
                      glossContent(message!, style: theme.textTheme.secondary),
                    ],
                    if (actions.isNotEmpty) ...[
                      // Words-only actions carry their own room in their
                      // slot: they stand under the message as a line of it.
                      SizedBox(
                        height:
                            actions.every(
                              (a) => a is GlossButton && a.isTextOnly,
                            )
                            ? 0
                            : GlossSpacing.medium,
                      ),
                      Wrap(
                        spacing: GlossSpacing.small,
                        runSpacing: GlossSpacing.small,
                        children: actions,
                      ),
                    ],
                  ],
                ),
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
      ..add(DiagnosticsProperty<Object?>('title', title))
      ..add(EnumProperty<GlossBannerTone>('tone', tone));
  }
}

/// What a [GlossStateView] says about a page.
enum GlossState {
  /// Nothing here yet.
  empty,

  /// It did not load.
  error,

  /// Loading.
  loading,

  /// It is done.
  success,
}

/// A message in the middle of a page that is empty, loading, failed or done,
/// with what to do next.
///
/// ```dart
/// GlossStateView(state: GlossState.empty, title: Text('No recipes yet'), message: Text('Save one and it lands here.'))
/// ```
class GlossStateView extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.stateViewStyle].
  final GlossStyle? style;

  /// A view of [state].
  const GlossStateView({
    this.style,
    super.key,
    required this.state,
    required this.title,
    this.message,
    this.icon,
    this.actions = const [],
  });

  /// The state.
  final GlossState state;

  /// What it means.
  final Widget title;

  /// More about it.
  final Widget? message;

  /// The icon; the state's when null.
  final Widget? icon;

  /// Buttons, the main one first.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).stateViewStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final bead = switch (state) {
      GlossState.empty => _socket(c, c.textSecondary, tinted: false),
      GlossState.error => _socket(c, c.danger),
      GlossState.success => _socket(c, c.jadeText),
      GlossState.loading => GlossSurfaceDecoration.well(c),
    };
    final glyph = switch (state) {
      GlossState.empty => LucideIcons.inbox,
      GlossState.error => LucideIcons.cloudOff,
      GlossState.success => LucideIcons.check,
      GlossState.loading => LucideIcons.loader,
    };
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Semantics(
          container: true,
          liveRegion: state == GlossState.error,
          child: Padding(
            padding: const EdgeInsets.all(GlossSpacing.large),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: 72,
                  child: state == GlossState.loading
                      ? const Center(child: GlossSpinner(size: 40))
                      : GlossSurface(
                          decoration: bead,
                          child: Center(
                            child: IconTheme.merge(
                              data: IconThemeData(
                                size: 30,
                                color: bead.foreground,
                              ),
                              child: icon ?? GlossRoleIcon(glyph),
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: GlossSpacing.regular),
                Semantics(
                  header: true,
                  child: glossContent(
                    title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.title,
                  ),
                ),
                if (message != null) ...[
                  const SizedBox(height: GlossSpacing.tight + 2),
                  glossContent(
                    message!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.body.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ],
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: GlossSpacing.large),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: GlossSpacing.small,
                    runSpacing: GlossSpacing.small,
                    children: actions,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<GlossState>('state', state))
      ..add(DiagnosticsProperty<Object?>('title', title));
  }
}

/// Turns [builder]'s child once every [period]; still with Reduce Motion on.
class _Turning extends StatefulWidget {
  const _Turning({required this.period, required this.builder});

  final Duration period;
  final Widget Function(BuildContext context, double t) builder;

  @override
  State<_Turning> createState() => _TurningState();
}

class _TurningState extends State<_Turning>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = rawReduceMotionOf(context);
    if (still || !TickerMode.valuesOf(context).enabled) {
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
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _turn,
    builder: (context, _) => widget.builder(context, _turn.value),
  );
}

/// A spinner. With Reduce Motion on, it stands still.
///
/// ```dart
/// const GlossSpinner()
/// ```
class GlossSpinner extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Its style, over [GlossThemeData.spinnerStyle].
  final GlossStyle? style;

  /// A spinner [size] across.
  const GlossSpinner({
    this.style,
    super.key,
    this.size = 24,
    this.semanticLabel,
  });

  /// Its width and height.
  final double size;

  /// The name for a screen reader; ui_core's word for loading when null.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([style, GlossTheme.of(context).spinnerStyle], const {}),
    _buildPart,
  );

  Widget _buildPart(BuildContext context) {
    final c = GlossTheme.of(context).colors;
    return Semantics(
      label: semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: _Turning(
          period: const Duration(milliseconds: 1100),
          builder: (context, t) =>
              CustomPaint(painter: _RingPainter(c, t == 0 ? 0.33 : t)),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('size', size));
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.c, this.t);

  final GlossColors c;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final groove = math.max(3.0, s * 0.16);
    final centre = size.center(Offset.zero);
    final r = (s - groove) / 2;
    final ring = Rect.fromCircle(center: centre, radius: r);
    final light = c.brightness == Brightness.light;
    // The groove: one dark channel, in the rim's shade at its top and
    // catching the light toward its foot.
    canvas.drawCircle(
      centre,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = groove
        // In dark mode the channel's foot catches more light than the page,
        // so the ring reads on a dark page too.
        ..shader = RawGradient.linear(ring.topCenter, ring.bottomCenter, [
          Color.lerp(c.well, c.wellShade, light ? 0.35 : 0.5)!,
          light
              ? Color.lerp(c.well, c.lip, 0.45)!
              : Color.lerp(c.page, const Color(0xFFFFFFFF), 0.14)!,
        ]),
    );
    // The drop: a jade arc fading in from its tail, its head round and lit.
    // The arc's ends are cut square (a round cap at the tail would fall
    // outside the sweep and paint a bright nub); the head is drawn whole.
    final start = t * math.pi * 2 - math.pi / 2;
    const sweep = math.pi * 0.62;
    // In dark mode the gel's lit top, so the drop stands out of the dark ring.
    final drop = light ? c.jade : c.jadeTop;
    final width = groove * 0.82;
    // The canvas turns, not the gradient: a browser keeps each different one.
    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..rotate(start)
      ..drawArc(
        ring.shift(-centre),
        0,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..shader = RawSweepGradient(
            endAngle: sweep,
            colors: [drop.withValues(alpha: 0), drop, drop],
            stops: const [0, 0.7, 1],
          ).createShader(ring.shift(-centre)),
      )
      ..restore();
    // The head: round, whole, in the drop's own colour (a highlight dot on
    // so small a bead reads as a speck beside it).
    final head =
        centre + Offset(math.cos(start + sweep), math.sin(start + sweep)) * r;
    canvas.drawCircle(head, width / 2, Paint()..color = drop);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.t != t || old.c != c;
}

/// A progress bar. Without a [value] it shows that something is under way.
///
/// ```dart
/// const GlossProgressBar(value: 0.4)
/// ```
class GlossProgressBar extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A bar at [value], 0 to 1, or null when it isn't known.
  const GlossProgressBar({
    super.key,
    this.value,
    this.semanticLabel,
    this.height = 12,
    this.style,
  });

  /// The progress, 0 to 1; null when it isn't known.
  final double? value;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its height.
  final double height;

  /// Its style, over [GlossThemeData.progressBarStyle] and then
  /// [GlossThemeData.progressStyle].
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => glossPartBody(
    context,
    RawStyleOf([
      style,
      GlossTheme.of(context).progressBarStyle,
      GlossTheme.of(context).progressStyle,
    ], const {}),
    _buildPart,
    decorate: false,
  );

  Widget _buildPart(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([
      style,
      theme.progressBarStyle,
      theme.progressStyle,
    ], const {});
    // An app's corners for the groove, the gel inside concentric with it.
    final groove = glossCornersOf(
      theme,
      layered,
      RawCorner.full,
      Directionality.of(context),
      alwaysRound: true,
    );
    final inner = glossCornersInset(groove, GlossMetrics.borderPadding);
    var gel = GlossSurfaceDecoration.gel(c)
        .copyWith(lift: 0, lens: 0.65, corners: inner);
    if (layered.backgroundColor != null) {
      gel = gel.glazed(layered.backgroundColor!);
    }
    final known = value?.clamp(0.0, 1.0);
    return RawProgressSemantics(
      semanticLabel:
          semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
      value: known,
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          child: GlossSurface(
            decoration: GlossSurfaceDecoration.well(c)
                .copyWith(corners: groove),
            child: Padding(
              padding: const EdgeInsets.all(GlossMetrics.borderPadding),
              child: known != null
                  ? LayoutBuilder(
                      builder: (context, box) => Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: known),
                          duration: const Duration(milliseconds: 380),
                          curve: Curves.easeOutCubic,
                          builder: (context, t, _) => FractionallySizedBox(
                            widthFactor: t,
                            heightFactor: 1,
                            child: t <= 0.001
                                ? null
                                : GlossSurface(
                                    // Short of the groove's end, the gel's tip
                                    // keeps its own round end.
                                    decoration: gel.copyWith(
                                      corners: glossFillCorners(
                                        inner,
                                        box.maxHeight,
                                        (1 - t) * box.maxWidth,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    )
                  : LayoutBuilder(
                      builder: (context, box) => _Turning(
                        period: const Duration(milliseconds: 1500),
                        builder: (context, t) {
                          final slug = box.maxWidth * 0.32;
                          final eased = Curves.easeInOutCubic.transform(
                            t == 0 ? 0.35 : t,
                          );
                          final x = -slug + (box.maxWidth + slug) * eased;
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(height),
                            clipper: inner == null
                                ? null
                                : GlossCornerClipper(
                                    inner,
                                    Directionality.of(context),
                                  ),
                            child: Stack(
                              children: [
                                PositionedDirectional(
                                  start: x,
                                  top: 0,
                                  bottom: 0,
                                  width: slug,
                                  child: GlossSurface(decoration: gel),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('value', value, defaultValue: null));
  }
}
