import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../glyphs.dart';

import '../chrome_metrics.dart';
import '../parts/css_shadow.dart';
import '../parts/face.dart';
import '../theme.dart';
import 'button/button.dart';

import 'package:ui_core/ui_core.dart';

import '../parts/shared_words.dart';
import '../parts/styled.dart';
import '../parts/words.dart';

/// What a page shows while its content loads: a thin ring of the faint line
/// with a text-coloured arc turning on it, over [message] in the quiet text colour, centred
/// where the content will stand. Announced to a screen reader as a live region.
/// The arc holds still under Reduce Motion (`FrostedMotion.of`).
///
/// ```dart
/// FrostedLoadingState(message: Text('Loading your accounts'))
/// ```
class FrostedLoadingState extends StatelessWidget {
  /// Creates a [FrostedLoadingState].
  const FrostedLoadingState({this.message, this.style, super.key});

  /// The text under the ring.
  final Widget? message;

  /// This part's style, over the theme's `components.statusView`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.statusView],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final message =
        this.message ?? Text(RawWidgetsLocalizations.of(context).loadingLabel);
    final t = context.frostedTheme;
    return _Centred(
      mark: const _Ring(),
      title: frostedText(
        context,
        message,
        t.textTheme.titleMedium.c(t.colorScheme.textSecondary),
        textAlign: TextAlign.center,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties.add(
      DiagnosticsProperty<Widget>('message', message, defaultValue: null),
    );
  }
}

/// What a page shows when its content could not be reached, as the empty
/// state's sibling: the same glass tile, a band of the over hue along its top
/// edge in place of the spectrum, and in it the over mark on its tint, what went
/// wrong in [title] (the empty state's name type), one sentence of help in
/// [message], and the glass Try again when [onRetry] is given. Centred where
/// the content will stand, and announced as it appears.
///
/// ```dart
/// FrostedErrorState(title: Text("Couldn't load your accounts"), message: Text('Check your connection, then try again.'), onRetry: reload)
/// ```
class FrostedErrorState extends StatelessWidget {
  /// Creates a [FrostedErrorState].
  const FrostedErrorState({
    required this.title,
    this.message,
    this.onRetry,
    this.style,
    super.key,
  });

  /// What went wrong, in a few words.
  final Widget title;

  /// One sentence of help under it.
  final Widget? message;

  /// Retries; null draws no button.
  final VoidCallback? onRetry;

  /// This part's style, over the theme's `components.statusView`: its own
  /// surface's fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.statusView],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final wide = FrostedBreakpoints.isWide(context);
    final gap = wide
        ? FrostedChromeMetrics.emptyGapWide
        : FrostedChromeMetrics.emptyGap;
    final words = message;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Center(
        child: _StateTile(
          rim: BoxDecoration(gradient: _overRim(t)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _errorMark(t),
              const SizedBox(height: FrostedSpacing.s16),
              frostedText(
                context,
                title,
                t.textTheme.headlineMedium.tracked(-0.025),
                textAlign: TextAlign.center,
              ),
              if (words != null) ...[
                SizedBox(height: gap),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: wide
                        ? FrostedChromeMetrics.emptyTextWidthWide
                        : FrostedChromeMetrics.emptyTextWidth,
                  ),
                  child: frostedText(
                    context,
                    words,
                    t.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              if (onRetry != null) ...[
                SizedBox(height: gap + FrostedChromeMetrics.emptyTextGap),
                FrostedButton.glass(
                  icon: const Icon(FrostedGlyphs.rotateCw),
                  onPressed: onRetry,
                  child: Text(FrostedSharedLocalizations.of(context).tryAgain),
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
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry));
  }
}

/// Which of a [FrostedStatusView]'s three states it shows.
enum FrostedStatus {
  /// The content is on its way.
  loading,

  /// The content could not be reached.
  error,

  /// What was asked is done.
  success,
}

/// One view for the three states a page or a panel passes through, centred
/// where its content stands: [FrostedStatusView.loading] (the ring turning
/// over its text, as [FrostedLoadingState]), [FrostedStatusView.error]
/// (the over mark, what went wrong and Try again, as [FrostedErrorState])
/// and [FrostedStatusView.success] (the money-in green's round with a
/// check, what is done, and the next act). Each is announced as it appears.
///
/// ```dart
/// FrostedStatusView.loading(message: Text('Loading your files'))
/// ```
///
/// ```dart
/// FrostedStatusView.error(title: Text("Couldn't load your files"), message: Text('Check your connection, then try again.'), onRetry: reload)
/// ```
///
/// ```dart
/// FrostedStatusView.success(title: Text('Sent'), message: Text('Ines will see it in her inbox.'), action: FrostedButton(onPressed: close, child: Text('Done')))
/// ```
class FrostedStatusView extends StatelessWidget {
  /// The content on its way: the turning ring over [message] (the
  /// localized "Loading" by default).
  const FrostedStatusView.loading({this.message, this.style, super.key})
    : status = FrostedStatus.loading,
      title = null,
      onRetry = null,
      action = null;

  /// The content out of reach: the over mark, [title], one sentence of help
  /// in [message], and Try again when [onRetry] is given, bare beside the
  /// loading and success states ([FrostedErrorState] is the list's tile).
  const FrostedStatusView.error({
    required Widget this.title,
    this.message,
    this.onRetry,
    this.style,
    super.key,
  }) : status = FrostedStatus.error,
       action = null;

  /// Done: [title], one sentence in [message], and the next act in
  /// [action] (a [FrostedButton]).
  const FrostedStatusView.success({
    required Widget this.title,
    this.message,
    this.action,
    this.style,
    super.key,
  }) : status = FrostedStatus.success,
       onRetry = null;

  /// Which state it shows.
  final FrostedStatus status;

  /// What happened, in a few words (error and success).
  final Widget? title;

  /// One sentence under it; for loading, the text under the ring.
  final Widget? message;

  /// Retries (error).
  final VoidCallback? onRetry;

  /// The next act (success).
  final Widget? action;

  /// This part's style, over the theme's `components.statusView`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.statusView],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    switch (status) {
      case FrostedStatus.loading:
        return FrostedLoadingState(message: message);
      case FrostedStatus.error:
        return _Centred(
          mark: _errorMark(t),
          title: frostedText(
            context,
            title!,
            t.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          message: message,
          action: onRetry == null
              ? null
              : FrostedButton.glass(
                  icon: const Icon(FrostedGlyphs.rotateCw),
                  onPressed: onRetry,
                  child: Text(FrostedSharedLocalizations.of(context).tryAgain),
                ),
        );
      case FrostedStatus.success:
        const d = FrostedChromeMetrics.stateMark;
        return _Centred(
          mark: SizedBox.square(
            dimension: d,
            child: FrostedGlass(
              material: FrostedMaterial.paint,
              radius: BorderRadius.circular(d / 2),
              color: t.colorScheme.moneyInTint,
              child: Center(
                child: FrostedGlyph(
                  RawGlyph.check,
                  size: FrostedChromeMetrics.stateMarkGlyph,
                  color: t.colorScheme.moneyIn,
                ),
              ),
            ),
          ),
          title: frostedText(
            context,
            title!,
            t.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          message: message,
          action: action,
        );
    }
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(EnumProperty<FrostedStatus>('status', status))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('message', message, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onRetry', onRetry));
  }
}

/// What a list shows when nothing is in it: a
/// glass tile with the spectrum along its top edge holding the prism (a beam of
/// text colour meeting a glass prism and leaving it as four fans of colour), the
/// [title] in the name type, one [body] sentence in the quiet text colour at most 300
/// wide (420 on the desktop), and the one next act ([actionLabel], the text colour
/// button with its [actionIcon]).
///
/// ```dart
/// FrostedEmptyState(title: Text('No results for “sushi”'), body: Text('Only money that came in is searched while Money in is on.'), actionLabel: Text('Clear filters'), actionIcon: Icon(FrostedGlyphs.close), onAction: clear)
/// ```
class FrostedEmptyState extends StatelessWidget {
  /// Creates a [FrostedEmptyState].
  const FrostedEmptyState({
    required this.title,
    this.body,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.actionKey,
    this.style,
    super.key,
  });

  /// The state's head.
  final Widget title;

  /// One sentence under the title.
  final Widget? body;

  /// The next act's word, its glyph, and what it does; no button without a
  /// word.
  final Widget? actionLabel;

  /// The act's glyph.
  final Widget? actionIcon;

  /// What the act does; null leaves no act.
  final VoidCallback? onAction;

  /// A key for the act, where a tap lands: an app's walk names it by it.
  final Key? actionKey;

  /// This part's style, over the theme's `components.statusView`: its own
  /// surface's fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and
  /// `shadows`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.statusView],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final wide = FrostedBreakpoints.isWide(context);
    return Semantics(
      container: true,
      label: RawWidgetsLocalizations.of(context).noResultsLabel,
      explicitChildNodes: true,
      child: _StateTile(
        rim: BoxDecoration(gradient: t.glass.spectrumRim),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FrostedSpectrumArt(wide: wide),
            SizedBox(
              height: wide
                  ? FrostedChromeMetrics.emptyGapWide +
                        FrostedChromeMetrics.emptyArtGapWide
                  : FrostedChromeMetrics.emptyGap +
                        FrostedChromeMetrics.emptyArtGap,
            ),
            frostedText(
              context,
              title,
              t.textTheme.headlineMedium.tracked(-0.025),
              textAlign: TextAlign.center,
            ),
            if (body != null) ...[
              SizedBox(
                height: wide
                    ? FrostedChromeMetrics.emptyGapWide
                    : FrostedChromeMetrics.emptyGap,
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: wide
                      ? FrostedChromeMetrics.emptyTextWidthWide
                      : FrostedChromeMetrics.emptyTextWidth,
                ),
                child: frostedText(
                  context,
                  body!,
                  t.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
            if (actionLabel != null) ...[
              SizedBox(
                height:
                    (wide
                        ? FrostedChromeMetrics.emptyGapWide
                        : FrostedChromeMetrics.emptyGap) +
                    FrostedChromeMetrics.emptyTextGap,
              ),
              FrostedButton(
                key: actionKey,
                icon: actionIcon,
                onPressed: onAction,
                child: actionLabel!,
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(DiagnosticsProperty<Widget>('body', body, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>(
          'actionLabel',
          actionLabel,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<Widget>(
          'actionIcon',
          actionIcon,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onAction', onAction))
      ..add(
        DiagnosticsProperty<Key>('actionKey', actionKey, defaultValue: null),
      );
  }
}

/// The empty state's art: a beam of the text colour from the left meeting a prism of
/// glass edged in the spectrum, and leaving it to the right as four fans of
/// lilac, rose, peach and mint on a tint of white; 220 by 120 on a phone, 330
/// by 180 at desktop width ([wide] pins one), scaled down to the width it is
/// given. Decoration: it says nothing.
///
/// ```dart
/// FrostedSpectrumArt()
/// ```
class FrostedSpectrumArt extends StatelessWidget {
  /// Creates a [FrostedSpectrumArt].
  const FrostedSpectrumArt({this.wide, super.key});

  /// Pins the desktop's size (true) or the phone's (false); null follows
  /// the window.
  final bool? wide;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final field = (wide ?? FrostedBreakpoints.isWide(context))
        ? FrostedChromeMetrics.emptyArtWide
        : FrostedChromeMetrics.emptyArt;
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) {
          final w = math.min(field.width, box.maxWidth);
          return SizedBox(
            width: w,
            height: field.height * w / field.width,
            child: CustomPaint(
              painter: _FrostedPainter(
                ink: t.colorScheme.textPrimary,
                glassFrom: t.isDark ? t.glass.plane : const Color(0xFFFFFFFF),
                glassTo: t.isDark
                    ? t.colorScheme.surfaceAlt
                    : const Color(0xFFEEEDF8),
                fan: t.isDark ? t.colorScheme.surface : const Color(0xFFFFFFFF),
                spectrum: t.glass.spectrumStops,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<bool>('wide', wide, defaultValue: null));
  }
}

/// The empty state's drawing, in its 220 by 120 box.
class _FrostedPainter extends CustomPainter {
  const _FrostedPainter({
    required this.ink,
    required this.glassFrom,
    required this.glassTo,
    required this.fan,
    required this.spectrum,
  });

  final Color ink;
  final Color glassFrom;
  final Color glassTo;
  final Color fan;

  /// The rim's stops: the edge's four colours are its second to fifth.
  final List<Color> spectrum;

  static const double _w = 220;
  static const double _h = 120;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / _w, size.height / _h);
    final lilac = spectrum[1];
    final rose = spectrum[2];
    final peach = spectrum[3];
    final mint = spectrum[4];
    // The beam: the ink from nothing at the left to a fifth at the prism,
    // ending on its face rather than running on into the glass.
    canvas.drawLine(
      const Offset(0, 66),
      const Offset(88, 62.3),
      Paint()
        ..shader = LinearGradient(
          colors: [ink.withValues(alpha: 0), ink.withValues(alpha: 0.22)],
        ).createShader(const Rect.fromLTWH(0, 0, 86, 1))
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    // A fade that eases out, (1 - s)², with no slope where it ends: a
    // straight ramp to 0 leaves a line where it stops, and the rays and the
    // wash under them stopping on one line read as a cut.
    List<Color> eased(Color c, double a) => [
      for (final m in const [1.0, .5625, .25, .0625, 0.0])
        c.withValues(alpha: a * m),
    ];
    // The four fans leaving the prism, gone before the art's edge.
    void tri(Color c, double a, List<Offset> p) => canvas.drawPath(
      Path()
        ..moveTo(p[0].dx, p[0].dy)
        ..lineTo(p[1].dx, p[1].dy)
        ..lineTo(p[2].dx, p[2].dy)
        ..close(),
      Paint()
        ..shader = LinearGradient(
          colors: eased(c, a),
          stops: const [0.15, 0.3, 0.45, 0.6, 0.75],
        ).createShader(const Rect.fromLTRB(132, 0, 220, 1)),
    );
    tri(lilac, 0.22, const [Offset(132, 58), Offset(220, 34), Offset(220, 52)]);
    tri(rose, 0.2, const [Offset(133, 62), Offset(220, 54), Offset(220, 70)]);
    tri(peach, 0.2, const [Offset(133, 66), Offset(220, 72), Offset(220, 88)]);
    tri(mint, 0.2, const [Offset(132, 70), Offset(220, 90), Offset(220, 106)]);
    // The wash of white the fans stand on.
    canvas.drawPath(
      Path()
        ..moveTo(128, 40)
        ..lineTo(220, 30)
        ..lineTo(220, 110)
        ..lineTo(128, 92)
        ..close(),
      Paint()
        // Feathered on every side: its start at full strength stood as a
        // pale box with a hard top corner off the prism's face.
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6)
        ..shader = LinearGradient(
          // Gone before the art's edge, and past the rays' end: by night
          // the wash (the surface, lighter than the night glass) ran out on
          // the edge, then on the rays' own line.
          colors: eased(fan, 0.9 * 0.6),
          stops: const [0, 0.22, 0.44, 0.66, 0.88],
        ).createShader(const Rect.fromLTWH(128, 0, 92, 1)),
    );
    // The prism: glass with its corners softened, edged in the spectrum.
    final prism = Path()
      ..moveTo(110, 14)
      ..lineTo(150, 102)
      ..quadraticBezierTo(151, 106, 147, 106)
      ..lineTo(73, 106)
      ..quadraticBezierTo(69, 106, 70, 102)
      ..close();
    canvas.drawPath(
      prism,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            glassFrom.withValues(alpha: 0.95),
            glassTo.withValues(alpha: 0.7),
          ],
        ).createShader(const Rect.fromLTRB(80, 14, 150, 106)),
    );
    canvas.drawPath(
      prism,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [lilac, rose, peach, mint],
          stops: const [0, 0.4, 0.7, 1],
        ).createShader(const Rect.fromLTRB(76, 16, 152, 104)),
    );
    // The highlight down its left face.
    canvas.drawLine(
      const Offset(110, 22),
      const Offset(118, 40),
      Paint()
        ..color = fan.withValues(alpha: 0.9)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FrostedPainter old) =>
      old.ink != ink ||
      old.glassFrom != glassFrom ||
      old.glassTo != glassTo ||
      old.fan != fan ||
      old.spectrum != spectrum;
}

/// The failed tile's rim: the spectrum's band in the over hue, fading in and
/// out at the same stops. Its colour is the over tint's own, opaque: the
/// light red the tint is made of, lighter than the over text colour, so the edge
/// reads as light caught in red glass (law 2: in light mode no edge is a dark
/// line), not as a line of text colour.
LinearGradient _overRim(FrostedThemeData t) {
  final band = t.colorScheme.overTint.withValues(alpha: 1);
  return LinearGradient(
    colors: [band.withValues(alpha: 0), band, band, band.withValues(alpha: 0)],
    stops: const [0.04, 0.18, 0.82, 0.96],
  );
}

/// The over mark a failed state stands under: the warning glyph in the over
/// text colour on its tint, round.
Widget _errorMark(FrostedThemeData t) {
  const d = FrostedChromeMetrics.stateMark;
  return SizedBox.square(
    dimension: d,
    child: FrostedGlass(
      material: FrostedMaterial.paint,
      radius: BorderRadius.circular(d / 2),
      color: t.colorScheme.overTint,
      child: Center(
        child: FrostedGlyph(
          RawGlyph.warning,
          size: FrostedChromeMetrics.stateMarkGlyph,
          color: t.colorScheme.over,
        ),
      ),
    ),
  );
}

/// The glass tile an empty or a failed list stands in: a pane with the tile's edge as a
/// ring just outside it and the tile's lift, [rim] along its top edge (the
/// spectrum for an empty list, the over hue for a failed one) and [child]
/// centred in it.
class _StateTile extends StatelessWidget {
  const _StateTile({required this.rim, required this.child});

  final Decoration rim;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final wide = FrostedBreakpoints.isWide(context);
    // .glass-tile { box-shadow: var(--edge), var(--lift) }: the edge a ring
    // just outside the glass, as a tile's, taking no room (a face's edge
    // stood the tile 2 taller, its words 1 low).
    return FrostedGlass(
      material: FrostedMaterial.pane,
      radius: BorderRadius.circular(FrostedBreakpoints.tileRadius(context)),
      shadows: [
        frostedShadow(
          color: t.glass.edge,
          spread: FrostedChromeMetrics.outline,
        ),
        ...t.shadows.tile,
      ],
      clipChild: true,
      child: Stack(
        // The column takes the tile's width, so its parts stand centred in
        // it (`.empty { text-align: center }`), not at its start.
        fit: StackFit.passthrough,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: FrostedChromeMetrics.heroRim,
            child: IgnorePointer(child: DecoratedBox(decoration: rim)),
          ),
          Padding(
            padding: wide
                ? FrostedChromeMetrics.emptyInsetWide
                : FrostedChromeMetrics.emptyInset,
            child: child,
          ),
        ],
      ),
    );
  }
}

/// A state's mark over its text and its act, centred where the content
/// will stand.
class _Centred extends StatelessWidget {
  const _Centred({
    required this.mark,
    required this.title,
    this.message,
    this.action,
  });

  final Widget mark;
  final Widget title;
  final Widget? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Center(
        child: Padding(
          padding: FrostedChromeMetrics.emptyInset,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              mark,
              const SizedBox(height: FrostedSpacing.s16),
              title,
              if (message != null) ...<Widget>[
                const SizedBox(height: FrostedChromeMetrics.emptyGap),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: FrostedChromeMetrics.emptyTextWidth,
                  ),
                  child: frostedText(
                    context,
                    message!,
                    t.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              if (action != null) ...<Widget>[
                const SizedBox(
                  height:
                      FrostedChromeMetrics.emptyGap +
                      FrostedChromeMetrics.emptyTextGap,
                ),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A thin ring with a text-coloured arc turning on it, once a second; still when
/// animation is off.
class _Ring extends StatefulWidget {
  const _Ring();

  @override
  State<_Ring> createState() => _RingState();
}

class _RingState extends State<_Ring> with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Turning while anything moves. Here, not in didChangeDependencies:
    // iOS's Reduce Motion builds this again but calls no
    // didChangeDependencies.
    if (!FrostedMotion.of(context).moves) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
    final t = context.frostedTheme;
    return RotationTransition(
      turns: _turn,
      child: CustomPaint(
        size: const Size.square(FrostedChromeMetrics.loadingRing),
        painter: _RingPainter(
          track: t.colorScheme.borderStrong,
          arc: t.colorScheme.textPrimary,
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.track, required this.arc});

  final Color track;
  final Color arc;

  @override
  void paint(Canvas canvas, Size size) {
    const w = FrostedChromeMetrics.loadingStroke;
    final rect = Rect.fromLTWH(w / 2, w / 2, size.width - w, size.height - w);
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = w,
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi / 2,
      false,
      Paint()
        ..color = arc
        ..style = PaintingStyle.stroke
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.track != track || old.arc != arc;
}
