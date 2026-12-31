/// Buttons that need a slide or a long press.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'feedback.dart';
import 'parts/corners.dart';
import 'parts/error_well.dart';
import 'parts/gels.dart';
import 'parts/glyph.dart';
import 'parts/key_paint.dart';
import 'parts/whole_words.dart';
import 'surface.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawConfirmCallback, RawConfirmErrorCallback;

/// Slide to confirm, for a step that should never happen by accident, such as
/// paying. Letting go before the end cancels.
///
/// [onConfirm] may return a Future: progress shows until it completes, then a
/// check mark, or the start again if it fails. Give it a new key to start over.
///
/// It also works without sliding: press the handle, then the spot that opens at
/// the end. With the keyboard, use the arrow keys or End, then Enter.
///
/// ```dart
/// GlossSlideToConfirm(label: r'Slide to pay $48.00', doneLabel: r'Paid $48.00', onConfirm: () {})
/// ```
class GlossSlideToConfirm extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// Slides to call [onConfirm], with the text [label].
  const GlossSlideToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.workingLabel,
    this.doneLabel,
    this.icon,
    this.isDestructiveAction = false,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The text, saying what sliding does.
  final String label;

  /// Called at the end; null disables it. While its Future runs, it can't be
  /// used again.
  final RawConfirmCallback? onConfirm;

  /// The text while [onConfirm]'s Future runs; "Working" when null.
  final String? workingLabel;

  /// The text when it is done; "Done" when null.
  final String? doneLabel;

  /// The icon on the handle; an arrow when null.
  final Widget? icon;

  /// Whether it destroys something, which makes it red.
  final bool isDestructiveAction;

  /// Called with what [onConfirm] failed with; when null, Flutter reports the
  /// error.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [GlossThemeData.confirmStyle].
  ///
  /// Doesn't use `iconColor`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `iconSize`, `mouseCursor` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final height = glossGrownHeight(context, _groove);
    return RawSlideToConfirm(
      label: label,
      workingLabel: workingLabel,
      doneLabel: doneLabel,
      onConfirm: onConfirm,
      onError: onError,
      focusNode: focusNode,
      autofocus: autofocus,
      thumbExtent: height,
      builder: (context, details) => _draw(context, details, height),
    );
  }

  Widget _draw(BuildContext context, RawConfirmDetails details, double height) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final so = RawStyleOf([style, theme.confirmStyle], states);
    final direction = Directionality.of(context);
    final off = states.contains(WidgetState.disabled);
    final focused = states.contains(WidgetState.focused);
    final failed = details.state == RawWorkState.failed;
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    final corners = glossCornersOf(theme, so, RawCorner.full, direction);
    final mould = glossMould(so, theme);
    // Lit jade from inside while the keys are on it, as a field's well is; the
    // ruby gel under its glaze once it failed.
    final well = glossErrorWell(
      GlossSurfaceDecoration.well(c).copyWith(
        edge: so.sideColor ?? (focused && !failed ? c.focus : null),
        glow: focused && !failed ? glossFocusGlow(c) : null,
        lift: off ? -0.45 : -1,
        focus: c.focus.withValues(alpha: 0),
        shape: mould,
        side: so.side,
        depth: so.depth,
        shadows: so.shadows,
        corners: corners,
      ),
      c,
      error: failed,
      focused: focused,
    );
    final gel = _gelOf(c, so, danger: isDestructiveAction);
    final bead = height - 2 * _inset;
    final words = theme.textTheme.label.merge(so.textStyle);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: AnimatedGlossSurface(
        decoration: well,
        child: LayoutBuilder(
          builder: (context, box) {
            final at = (box.maxWidth - height) * details.progress;
            // In the middle, clear of the bead at both ends; words longer than
            // that take the room up to the end the bead isn't at.
            final clear = height + GlossSpacing.tight;
            final armed = details.isArmed;
            final atEnd = settled || armed && details.progress > 0.5;
            // Armed, the bead has stepped forward.
            final start = clear + (armed && !atEnd ? at : 0);
            final long =
                _widthOf(context, details.label, words) +
                    (failed ? _signSize(context) + GlossSpacing.small : 0) >
                box.maxWidth - 2 * start;
            final before = !long
                ? clear
                : atEnd
                ? GlossSpacing.regular
                : start;
            final after = long && !atEnd && !armed
                ? GlossSpacing.regular
                : clear;
            Widget line(TextStyle style) => Padding(
              padding: EdgeInsetsDirectional.only(
                start: before,
                end: after,
                top: GlossSpacing.small,
                bottom: GlossSpacing.small,
              ),
              child: ExcludeSemantics(
                child: _Words(details.label, style: style, failed: failed),
              ),
            );
            return Stack(
              alignment: Alignment.center,
              children: [
                line(
                  glossLetterpress(
                    words.copyWith(
                      color: off
                          ? c.textDisabled
                          : failed
                          ? c.danger
                          : so.foregroundColor ?? c.text,
                    ),
                    c,
                  ),
                ),
                if (details.progress > 0) ...[
                  PositionedDirectional(
                    start: GlossMetrics.borderPadding,
                    top: GlossMetrics.borderPadding,
                    bottom: GlossMetrics.borderPadding,
                    width: at + height - 2 * GlossMetrics.borderPadding,
                    // It wells up round the bead as the bead leaves its place.
                    child: Opacity(
                      opacity: (at / height * 4).clamp(0.0, 1.0),
                      child: GlossSurface(
                        decoration: gel.copyWith(
                          lift: 0,
                          shape: glossInsetMould(
                            mould,
                            GlossMetrics.borderPadding,
                          ),
                          corners: glossCornersInset(
                            corners,
                            GlossMetrics.borderPadding,
                          ),
                        ),
                      ),
                    ),
                  ),
                  // The same words in the gel's own colour, where it has come.
                  Positioned.fill(
                    child: ClipRect(
                      clipper: _Upto(at + height / 2, direction),
                      child: Center(child: line(_onGel(words, gel))),
                    ),
                  ),
                ],
                if (armed)
                  PositionedDirectional(
                    end: _inset,
                    width: bead,
                    height: bead,
                    child: _Socket(
                      corners: glossCornersInset(corners, _inset),
                      shape: glossInsetMould(mould, _inset),
                      color: isDestructiveAction ? c.danger : c.jadeText,
                    ),
                  ),
                PositionedDirectional(
                  start: _inset + at,
                  width: bead,
                  height: bead,
                  child: _bead(context, details, corners, mould),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _bead(
    BuildContext context,
    RawConfirmDetails details,
    BorderRadius? corners,
    OutlinedBorder? mould,
  ) {
    final theme = GlossTheme.of(context);
    final settled =
        details.state == RawWorkState.working ||
        details.state == RawWorkState.done;
    return AnimatedGlossSurface(
      decoration:
          glossKeyDecoration(
            theme,
            settled ? const {} : details.states,
            kind: GlossKeyKind.pearl,
            partStyle: const GlossStyle(),
          ).copyWith(
            shape: glossInsetMould(mould, _inset),
            corners: glossCornersInset(corners, _inset),
          ),
      child: Center(
        child: switch (details.state) {
          RawWorkState.working => const _Busy(),
          RawWorkState.done => _sign(
            _check,
            color: isDestructiveAction
                ? theme.colors.danger
                : theme.colors.jadeText,
          ),
          _ => _sign(icon ?? _forward),
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<RawConfirmCallback>.has('onConfirm', onConfirm))
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(ObjectFlagProperty<RawConfirmErrorCallback>.has('onError', onError))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}

/// Hold to confirm, for a step that should never happen by accident, such as
/// deleting. The button fills while it is pressed; letting go before the end
/// cancels.
///
/// [onConfirm] may return a Future: progress shows until it completes, then a
/// check mark or that it failed. Give it a new key to start over.
///
/// Holding Enter or Space works too, and a screen reader gets two steps in its
/// place.
///
/// ```dart
/// GlossHoldToConfirm(label: 'Hold to delete', isDestructiveAction: true, onConfirm: () {})
/// ```
class GlossHoldToConfirm extends StatelessWidget {
  /// A [GlossStyle] from plain values.
  static final styleFrom = glossStyleFrom;

  /// A button [label] that calls [onConfirm] once it is held long enough.
  const GlossHoldToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.duration = const Duration(milliseconds: 1100),
    this.workingLabel,
    this.doneLabel,
    this.icon,
    this.isDestructiveAction = false,
    this.onError,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The label, saying what holding does.
  final String label;

  /// Called once it is full; null disables the button. While its Future runs,
  /// it can't be used again.
  final RawConfirmCallback? onConfirm;

  /// How long it has to be held.
  final Duration duration;

  /// The label while [onConfirm]'s Future runs; "Working" when null.
  final String? workingLabel;

  /// The label when it is done; "Done" when null.
  final String? doneLabel;

  /// The icon before the label.
  final Widget? icon;

  /// Whether it destroys something, which makes it red.
  final bool isDestructiveAction;

  /// Called with what [onConfirm] failed with; when null, Flutter reports the
  /// error.
  final RawConfirmErrorCallback? onError;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [GlossThemeData.confirmStyle].
  ///
  /// Doesn't use `iconColor`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `iconSize`, `mouseCursor` and `tapTargetSize`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) => RawHoldToConfirm(
    label: label,
    workingLabel: workingLabel,
    doneLabel: doneLabel,
    duration: duration,
    onConfirm: onConfirm,
    onError: onError,
    focusNode: focusNode,
    autofocus: autofocus,
    builder: _draw,
  );

  Widget _draw(BuildContext context, RawConfirmDetails details) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final states = details.states;
    final so = RawStyleOf([style, theme.confirmStyle], states);
    final direction = Directionality.of(context);
    final state = details.state;
    final share = switch (state) {
      RawWorkState.waiting => details.progress.clamp(0.0, 1.0),
      RawWorkState.working || RawWorkState.done => 1.0,
      _ => 0.0,
    };
    final corners = glossCornersOf(theme, so, RawCorner.full, direction);
    final mould = glossMould(so, theme);
    final inner = glossCornersInset(corners, GlossMetrics.hairline);
    final gel = _gelOf(c, so, danger: isDestructiveAction);
    final key =
        glossKeyDecoration(
          theme,
          states,
          kind: GlossKeyKind.pearl,
          destructive: isDestructiveAction || state == RawWorkState.failed,
          partStyle: const GlossStyle(),
        ).copyWith(
          foreground: so.foregroundColor,
          edge: so.sideColor,
          side: so.side,
          depth: so.depth,
          shadows: so.shadows,
          shape: mould,
          corners: corners,
        );
    final words = theme.textTheme.label.merge(so.textStyle);

    // The sign and the words, as wide as the words at rest, so that a word of
    // help in their place moves nothing beside the key.
    Widget content(TextStyle style) {
      final sign = switch (state) {
        RawWorkState.waiting =>
          icon == null ? null : _sign(icon!, color: style.color),
        RawWorkState.done => _sign(_check, color: style.color),
        RawWorkState.failed => _sign(_error, color: style.color),
        _ => const _Busy(),
      };
      Widget line(Widget? sign, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: GlossSpacing.small,
        children: [
          ?sign,
          Flexible(child: _Words(text, style: style)),
        ],
      );
      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: GlossSpacing.large,
          vertical: GlossSpacing.small,
        ),
        child: ExcludeSemantics(
          child: Stack(
            alignment: Alignment.center,
            children: [
              Visibility.maintain(
                visible: false,
                child: line(
                  icon == null ? null : SizedBox(width: _signSize(context)),
                  label,
                ),
              ),
              line(sign, details.label),
            ],
          ),
        ),
      );
    }

    return RawTapTargetPadding(
      minSize: glossHitSize(context, so),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: _holdWidth,
          minHeight: glossGrownHeight(context, theme.controlHeight),
        ),
        child: AnimatedGlossSurface(
          decoration: glossSeated(context, key),
          child: Stack(
            alignment: Alignment.center,
            children: [
              content(words.copyWith(color: key.foreground)),
              if (share > 0)
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.all(GlossMetrics.hairline),
                    child: _Within(
                      corners: inner,
                      shape: glossInsetMould(mould, GlossMetrics.hairline),
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final at = box.maxWidth * share;
                          // Its tip is a drop's; the drop's other end is still
                          // before the key's start.
                          final drop = box.maxHeight;
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              PositionedDirectional(
                                start: -drop,
                                top: 0,
                                bottom: 0,
                                width: at + drop,
                                child: GlossSurface(
                                  decoration: gel.copyWith(
                                    lift: 0,
                                    corners: glossFillCorners(
                                      inner,
                                      box.maxHeight,
                                      box.maxWidth - at,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned.fill(
                                child: ClipRect(
                                  clipper: _Upto(at, direction),
                                  // Laid out as in the key itself.
                                  child: OverflowBox(
                                    maxWidth:
                                        box.maxWidth +
                                        2 * GlossMetrics.hairline,
                                    maxHeight: double.infinity,
                                    child: content(_onGel(words, gel)),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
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
      ..add(StringProperty('label', label))
      ..add(ObjectFlagProperty<RawConfirmCallback>.has('onConfirm', onConfirm))
      ..add(
        DiagnosticsProperty<Duration>(
          'duration',
          duration,
          defaultValue: const Duration(milliseconds: 1100),
        ),
      )
      ..add(StringProperty('workingLabel', workingLabel, defaultValue: null))
      ..add(StringProperty('doneLabel', doneLabel, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(ObjectFlagProperty<RawConfirmErrorCallback>.has('onError', onError))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}

// The groove's height, the room round the bead in it, and the least width of a
// key that is held.
const double _groove = 56;
const double _inset = 5;
const double _holdWidth = 160;

const Widget _forward = GlossRoleIcon(
  LucideIcons.arrowRight,
  role: RawGlyph.forward,
);
const Widget _check = GlossRoleIcon(LucideIcons.check);
const Widget _error = GlossRoleIcon(LucideIcons.circleAlert);

// A sign beside the words or on the bead, at the reader's text size.
double _signSize(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(20);

Widget _sign(Widget icon, {Color? color}) => IconTheme.merge(
  data: IconThemeData(size: 20, color: color, applyTextScaling: true),
  child: icon,
);

// The gel behind the bead and in the key: jade, ruby where something is
// deleted, or the style's own.
GlossSurfaceDecoration _gelOf(
  GlossColors c,
  RawStyleOf so, {
  required bool danger,
}) {
  final gel = danger
      ? GlossSurfaceDecoration.ruby(c)
      : GlossSurfaceDecoration.gel(c);
  final given = so.backgroundColor;
  if (given == null) return gel;
  final own = glossGelOf(given);
  return own.copyWith(
    foreground: RawPalette.readableTone(
      gel.foreground,
      on: [own.middle, own.bottom],
      ratio: 4.5,
    ),
  );
}

// Words on [gel], as on a gel key.
TextStyle _onGel(TextStyle words, GlossSurfaceDecoration gel) => words.copyWith(
  color: gel.foreground,
  shadows: [
    Shadow(
      color: gel.edge.withValues(alpha: 0.45),
      offset: const Offset(0, -1),
    ),
  ],
);

// Work under way, in the place of a sign.
class _Busy extends StatelessWidget {
  const _Busy();

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: GlossSpinner(size: _signSize(context)));
}

// The words in the middle of a groove or a key, on as many lines as large text
// takes.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.style, this.failed = false});

  final String text;
  final TextStyle style;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final words = GlossWholeWords(
      child: RawCapCenter(
        capHeightFactor: GlossTheme.of(context).typeface.capHeight,
        child: Text(text, textAlign: TextAlign.center, style: style),
      ),
    );
    if (!failed) return words;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: GlossSpacing.small,
      children: [
        _sign(_error, color: style.color),
        Flexible(child: words),
      ],
    );
  }
}

// How wide [words] are on one line.
double _widthOf(BuildContext context, String words, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(
      text: words,
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

// The place at the end that confirms, once the bead was pressed: a socket the
// bead would sit in, lit from inside.
class _Socket extends StatelessWidget {
  const _Socket({
    required this.corners,
    required this.shape,
    required this.color,
  });

  final BorderRadius? corners;
  final OutlinedBorder? shape;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = GlossTheme.of(context).colors;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      builder: (context, shown, child) => Opacity(
        opacity: shown,
        child: Transform.scale(
          scale: rawReduceMotionOf(context) ? 1 : 0.6 + 0.4 * shown,
          child: child,
        ),
      ),
      child: GlossSurface(
        decoration: GlossSurfaceDecoration.well(c).copyWith(
          glow: color.withValues(alpha: 0.4),
          edge: color,
          shape: shape,
          corners: corners,
        ),
        child: Center(child: _sign(_check, color: color)),
      ),
    );
  }
}

// What is inside a key's outline.
class _Within extends StatelessWidget {
  const _Within({
    required this.corners,
    required this.shape,
    required this.child,
  });

  final BorderRadius? corners;
  final OutlinedBorder? shape;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    if (shape case final shape?) {
      return ClipPath(
        clipper: ShapeBorderClipper(shape: shape, textDirection: direction),
        child: child,
      );
    }
    return ClipRRect(
      clipper: GlossCornerClipper(
        corners ?? const BorderRadius.all(Radius.circular(glossFullCorner)),
        direction,
      ),
      child: child,
    );
  }
}

// What is from the start up to [at].
class _Upto extends CustomClipper<Rect> {
  const _Upto(this.at, this.direction);

  final double at;
  final TextDirection direction;

  @override
  Rect getClip(Size size) => direction == TextDirection.rtl
      ? Rect.fromLTRB(size.width - at, 0, size.width, size.height)
      : Rect.fromLTRB(0, 0, at, size.height);

  @override
  bool shouldReclip(_Upto old) => old.at != at || old.direction != direction;
}
