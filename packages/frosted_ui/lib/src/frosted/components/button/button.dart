import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show RawLinearGradient, RawCorner, RawPaintsNothing;

import '../../chrome_metrics.dart';
import '../../internal/in_field.dart';
import '../../parts/act_row.dart';
import '../../parts/words.dart';
import '../../parts/cap.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/footer_band.dart';
import '../../parts/ink_on.dart';
import '../../parts/measure.dart';
import '../../parts/own_pointer.dart';
import '../../parts/own_size.dart';
import '../../parts/styled.dart';
import '../../merge.dart';
import '../../theme.dart';
import '../glass.dart';
import '../pressable/pressable.dart';

// The faces a [FrostedButton] wears, one per constructor.
enum _Face { ink, glass, quiet, danger }

/// The size of a [FrostedButton].
enum FrostedButtonSize {
  /// The medium height of the theme's [FrostedControlHeights]: 44 at standard density.
  regular,

  /// The small height of the theme's [FrostedControlHeights], 32 at standard density, for the header of a card or a
  /// line of text.
  small,
}

// The light over a glass act shaded on another glass, in light mode: from
// above, fading out before its foot.
const LinearGradient _shadedLight = RawLinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0x66FFFFFF), Color(0x00FFFFFF)],
);

/// A button with a [child], usually a [Text], and perhaps an [icon].
///
/// It is as wide as its label, or with [expand] as wide as the space. A small one ([size]) is for the header of a card.
/// With null as [onPressed] it is disabled.
///
/// ```dart
/// FrostedButton(expand: true, onPressed: review, child: Text('Review transfer'))
/// ```
///
/// ```dart
/// FrostedButton.glass(icon: Icon(FrostedGlyphs.close), onPressed: clear, child: Text('Clear filters'))
/// ```
///
/// ```dart
/// FrostedButton.glass(size: FrostedButtonSize.small, onPressed: seeAll, child: Text('See all'))
/// ```
///
/// ```dart
/// FrostedButton.quiet(onPressed: skip, child: Text('Skip for now'))
/// ```
///
/// ```dart
/// FrostedButton.destructive(icon: Icon(FrostedGlyphs.delete), onPressed: delete, child: Text('Delete task'))
/// ```
class FrostedButton extends StatelessWidget {
  /// The main button of a page or a sheet: dark, with light text.
  const FrostedButton({
    required this.child,
    required this.onPressed,
    this.icon,
    this.expand = false,
    this.semanticLabel,
    this.size = FrostedButtonSize.regular,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : _face = _Face.ink;

  /// A button of lesser importance, on glass, as "Cancel".
  const FrostedButton.glass({
    required this.child,
    required this.onPressed,
    this.icon,
    this.expand = false,
    this.semanticLabel,
    this.size = FrostedButtonSize.regular,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : _face = _Face.glass;

  /// A button that is only text until the pointer is over it, it has the focus or it is pressed, as "Not now". It is as
  /// high as the others.
  const FrostedButton.quiet({
    required this.child,
    required this.onPressed,
    this.icon,
    this.expand = false,
    this.semanticLabel,
    this.size = FrostedButtonSize.regular,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : _face = _Face.quiet;

  /// A button for something that can't be undone, as "Delete": red text on glass with a little red.
  const FrostedButton.destructive({
    required this.child,
    required this.onPressed,
    this.icon,
    this.expand = false,
    this.semanticLabel,
    this.size = FrostedButtonSize.regular,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : _face = _Face.danger;

  /// The label. A [Text] gets the button's text style; any other widget stays as it is.
  final Widget child;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  final _Face _face;

  /// The icon before the label.
  final Widget? icon;

  /// Whether it is as wide as the space, and a little higher. In a window from 600 wide it is at most 320 wide.
  final bool expand;

  /// What a screen reader reads when the label alone isn't clear, as "Edit budget"; null reads the label.
  final String? semanticLabel;

  /// Its size.
  final FrostedButtonSize size;

  /// Its style, over [FrostedComponentThemes.button].
  ///
  /// The height comes from `fixedSize` or `minimumSize`, and `maximumSize` limits it. The tap target stays at least 40
  /// high.
  ///
  /// ```dart
  /// FrostedButton.glass(
  ///   onPressed: save,
  ///   style: FrostedStyle(
  ///     shape: WidgetStatePropertyAll(
  ///       RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  ///     ),
  ///   ),
  ///   child: Text('Save'),
  /// )
  /// ```
  ///
  /// Doesn't use `iconColor`. Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final enabled = onPressed != null;
    // In a row of acts every act shows the size the largest asks for: one
    // top and one bottom along the row, whatever each one's variant.
    final shown = FrostedActRow.shown(context, FrostedActRow.ask(this));
    final small = shown == FrostedActSize.small;
    final wide = shown == FrostedActSize.wide;
    final layers = FrostedStyleLayers(
      style,
      t.components.button,
      const <WidgetState>{},
      t,
    );
    final steps = t.controlHeights.atDensity(t.density);
    // Large text grows the pill by its words' extra line: at 200% the words
    // filled a 44 pill to its rim. A style's size sets the pill's height
    // (FrostedStyleLayers.heightOr).
    final height = FrostedInField.heightOf(
      context,
      frostedGrownHeight(
        context,
        // The theme's scale at its density: small, medium or large.
        layers.heightOr(
          small
              ? steps.small
              : wide
              ? steps.large
              : steps.medium,
        ),
        t.textTheme.labelLarge.at(
          small
              ? FrostedChromeMetrics.buttonSmallFontSize
              : wide
              ? FrostedChromeMetrics.buttonWideFontSize
              : t.textTheme.labelLarge.fontSize!,
        ),
      ),
    );
    final inset = t.density
        .padding(
          EdgeInsets.symmetric(
            horizontal: small
                ? FrostedChromeMetrics.buttonSmallInset
                : FrostedChromeMetrics.buttonInset,
          ),
        )
        .left;
    // On another glass (a sheet, a dialog, a card) the capsule is shaded a
    // step with the page's ink, not raised white: a white step vanished on a
    // light sheet and left only the word to read as the button.
    // It chooses whether to sit into the glass under it (FrostedMerge); its
    // capsule's glass follows its choice.
    final standing = FrostedMerge.resolve(context, kind: FrostedButton);
    final seated = FrostedOnGlass.of(context) && standing == FrostedMerge.merge;
    final shaded = seated && !frostedOpaqueAt(context);
    // Every act is a pill unless a style cuts it to an outline of its own:
    // the ink act too, a square one among them.
    OutlinedBorder? cutOf(FrostedStyleLayers s) => s.cut(FrostedCorners.full);

    // Out of use, the ink act is faint glass, its word in the text colour at
    // half strength: dimmed whole, the ink pill read as a grey smudge and
    // took its white word under 3:1; in the quiet ink at full strength it
    // read as a glass act still in use. At half strength it reads off and
    // still at 3:1.
    final faint = _face == _Face.ink && !enabled;
    // The destructive act's tint, over the page, and its word in the danger
    // ink.
    final tint = t.colorScheme.dangerSubtle;
    final dangerInk = t.colorScheme.danger;
    Widget draw(Set<WidgetState> states) {
      final s = layers.at(states);
      final cut = cutOf(s);
      final round = FrostedStyleLayers.radiusOf(cut, height, height / 2);
      final radius = BorderRadius.circular(round);
      final ink =
          s.foreground ??
          (faint
              ? t.colorScheme.textPrimary.withValues(
                  alpha: t.colorScheme.textPrimary.a * .5,
                )
              : switch (_face) {
                  _Face.ink => t.colorScheme.onButton,
                  _Face.glass || _Face.quiet => t.colorScheme.textPrimary,
                  _Face.danger => dangerInk,
                });
      final plain = small
          ? t.textTheme.labelLarge
                .at(FrostedChromeMetrics.buttonSmallFontSize)
                .c(ink)
          : wide
          ? t.textTheme.labelLarge
                .at(FrostedChromeMetrics.buttonWideFontSize)
                .c(ink)
          : t.textTheme.labelLarge.c(ink);
      // The ink act's word reads at its neighbours' weight in dark mode.
      final own = s.resolveTextStyle(plain);
      final words = _face == _Face.ink
          ? s.resolveTextStyle(frostedInkWord(t, plain))
          : own;
      Widget word = frostedText(
        context,
        child,
        words,
        maxLines: expand ? null : 1,
        overflow: expand ? TextOverflow.visible : TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        cap: true,
      );
      final plainWords = frostedPlainText(child);
      // A pill that hugs its word keeps the width the word takes at its own
      // weight: the heavier dark-mode cut set wider, and a caption beside the
      // act that fit in light mode wrapped in dark mode.
      if (!expand && words.fontWeight != own.fontWeight && plainWords != null) {
        word = _SetAsWide(text: plainWords, style: own, child: word);
      }
      final row = Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: small
            ? FrostedChromeMetrics.buttonSmallGap
            : FrostedChromeMetrics.buttonGap,
        children: [
          if (icon case final icon?)
            IconTheme.merge(
              data: IconThemeData(
                size:
                    s.iconSize ??
                    (small
                        ? FrostedChromeMetrics.buttonSmallGlyph
                        : FrostedChromeMetrics.buttonGlyph),
                color: ink,
              ),
              child: icon,
            ),
          Flexible(child: word),
        ],
      );
      final padding = s.padding;
      final content = padding == null
          ? _Spill(
              inset: inset,
              round: round,
              height: height,
              // The heavier dark-mode word's reach past the width it is set
              // at, either side: the spill's floor keeps it off the ends.
              overhang:
                  !expand &&
                      words.fontWeight != own.fontWeight &&
                      plainWords != null
                  ? _overhang(context, plainWords, own, words)
                  : 0,
              child: row,
            )
          : Padding(padding: padding, child: row);
      final fill = s.fill;
      // No edge of the look's own on either: a light rim inside the glass
      // vanished on a light sheet and left the face 2 smaller than the ink
      // beside it. The glass reaches the box's edge; its rim lies inside.
      final (edge, edges) = s.edgeOf(null, FrostedStrokes.regular);
      // A lesser act is a capsule of glass; on another glass it is shaded a
      // step. In light mode the light falls on it from above, brighter along
      // its top under its sheen (a flat step of grey read duller than the glass
      // it stands on). No light ring round it: on a white slab it would melt
      // into the slab, and the pill would read a size smaller than the act
      // beside it. In dark mode dark glass over a dark page reads as the page:
      // a light step (the ink's share) parts the capsule from it.
      Widget pane({Widget? child}) => shaded
          ? FrostedGlass(
              material: FrostedMaterial.paint,
              merge: standing,
              radius: radius,
              shape: cut,
              color:
                  fill ??
                  t.colorScheme.textPrimary.withValues(
                    alpha: t.isDark
                        ? FrostedChromeMetrics.glassStepDark
                        : FrostedChromeMetrics.glassStepLight,
                  ),
              gradients: fill == null && !t.isDark
                  ? const [_shadedLight]
                  : const <Gradient>[],
              overlayColor: s.overlay,
              edge: edge,
              edges: edges,
              sheen: t.glass.rim,
              shadows: s.lift(const <BoxShadow>[]),
              child: child,
            )
          : FrostedGlass(
              material: FrostedMaterial.pane,
              merge: standing,
              radius: radius,
              shape: cut,
              color:
                  fill ??
                  (t.isDark
                      ? t.colorScheme.textPrimary.withValues(
                          alpha: FrostedChromeMetrics.glassStepDark,
                        )
                      : null),
              overlayColor: s.overlay,
              edge: edge,
              edges: edges,
              sheen: t.glass.rim,
              shadows: s.lift(const <BoxShadow>[]),
              child: child,
            );
      Widget face = Container(
        constraints: BoxConstraints(
          minHeight: height,
          maxHeight: expand ? double.infinity : height,
        ),
        width: expand ? double.infinity : null,
        child: switch (_face) {
          // Out of use: the glass a glass act out of use shows (its pane
          // dimmed), the word over it at full strength. A pane at full
          // strength was as bright as a glass act in use beside it, and read
          // as one.
          _Face.ink when faint => Stack(
            fit: StackFit.passthrough,
            children: [
              Positioned.fill(
                child: FrostedDim(
                  off: true,
                  child: FrostedGlass(
                    material: FrostedMaterial.pane,
                    merge: standing,
                    radius: radius,
                    shape: cut,
                    color: fill,
                    overlayColor: s.overlay,
                    edge: edge,
                    edges: edges,
                  ),
                ),
              ),
              // The word stands on the pane: the glass's ink where the
              // page's takes the backdrop's (FrostedPageForeground).
              FrostedPageForegroundScope.onFill(context, content),
            ],
          ),
          // Glass stained with the danger hue, its rim of light kept.
          _Face.danger => FrostedGlass(
            material: FrostedMaterial.pane,
            merge: standing,
            radius: radius,
            shape: cut,
            color: fill ?? tint,
            overlayColor: s.overlay,
            edge: edge,
            edges: edges,
            sheen: t.glass.rim,
            shadows: s.lift(const <BoxShadow>[]),
            child: content,
          ),
          _Face.ink => FrostedGlass(
            material: FrostedMaterial.paint,
            merge: standing,
            radius: radius,
            shape: cut,
            color: fill,
            gradients: fill == null
                ? [t.colorScheme.buttonFill]
                : const <Gradient>[],
            overlayColor: s.overlay,
            edge: edge,
            edges: edges,
            sheen: t.colorScheme.buttonSheen,
            // On the page the ink act stands off it on its shadow; on a pane
            // (a card, a dialog, a sheet, a bar) it is tinted into that glass,
            // casting no shadow of its own on a sheet that already floats.
            shadows: s.lift(
              enabled && !seated ? t.shadows.button : const <BoxShadow>[],
            ),
            child: content,
          ),
          _Face.glass => pane(child: content),
          // The quiet act: the glass act's pane forms under a pointer, the
          // keyboard or a press (its frost, tint and rim together,
          // FrostedPresence) and melts as they leave; at rest its word
          // stands on the page alone.
          _Face.quiet => _QuietPane(
            formed:
                enabled &&
                (states.contains(WidgetState.hovered) ||
                    states.contains(WidgetState.focused) ||
                    states.contains(WidgetState.pressed)),
            pane: pane(),
            child: content,
          ),
        },
      );
      face = s.sized(face);
      // In a field it is only as high as the field has room for, also when its
      // style has a larger size.
      final most = FrostedInField.heightOf(context, double.infinity);
      if (most.isFinite) {
        face = ConstrainedBox(
          constraints: BoxConstraints(maxHeight: most),
          child: face,
        );
      }
      // The faint glass is the ink act's own off state, drawn at full
      // strength so its word stays readable.
      face = FrostedDim(off: !enabled && !faint, child: face);
      return face;
    }

    final cut = cutOf(layers);
    final Widget face = FrostedPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      semanticLabel: semanticLabel ?? frostedPlainText(child),
      radius: FrostedStyleLayers.radiusOf(cut, height, height / 2),
      shape: cut,
      builder: (context, states, _) => draw(states),
    );
    // A small or a compact button stands in the whole target round its face
    // (its pressable lays it out there).
    final button = face;
    // From 600 wide a wide button keeps to a control's measure (320): its
    // column's start, the middle of its share in a row of acts, or a
    // footer's end, where a row's acts and the action bar's one act stand.
    // Taking a desktop column's whole width, it read as a banner, not a
    // button.
    if (expand && MediaQuery.sizeOf(context).width >= frostedMeasureFrom) {
      return FrostedOwnSize(
        maxWidth: frostedControlMeasure,
        along: FrostedActRow.of(context) != null
            ? 0
            : FrostedFooterBand.around(context)
            ? 1
            : -1,
        child: button,
      );
    }
    return button;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        EnumProperty<FrostedButtonSize>(
          'size',
          size,
          defaultValue: FrostedButtonSize.regular,
        ),
      )
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      )
      ..add(
        FlagProperty('quiet', value: _face == _Face.quiet, ifTrue: 'quiet'),
      );
  }
}

/// The background of a quiet button, which fades in while it is [formed] and out again. Otherwise nothing is drawn.
class _QuietPane extends StatelessWidget {
  const _QuietPane({
    required this.formed,
    required this.pane,
    required this.child,
  });

  final bool formed;
  final Widget pane;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = FrostedMotion.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: formed ? 1 : 0),
      duration: motion.fast,
      curve: motion.curve,
      child: pane,
      builder: (context, v, pane) => Stack(
        fit: StackFit.passthrough,
        children: [
          if (v > 0)
            Positioned.fill(
              child: FrostedPresence(value: v, child: pane!),
            ),
          child,
        ],
      ),
    );
  }
}

/// Gives a button's icon and label the padding [inset]. With less space the padding becomes smaller, and only then the
/// label. The padding is never so small that the round corners would cut off the text.
class _Spill extends SingleChildRenderObjectWidget {
  const _Spill({
    required this.inset,
    required this.round,
    required this.height,
    required super.child,
    this.overhang = 0,
  });

  final double inset;

  /// How much wider the text is drawn than it is laid out, at each side, when a heavier weight keeps the width of the
  /// lighter one ([_SetAsWide]).
  final double overhang;

  /// The corner radius of the button.
  final double round;

  /// The height of the button.
  final double height;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSpill(inset, round, height, overhang);

  @override
  void updateRenderObject(BuildContext context, _RenderSpill renderObject) =>
      renderObject
        ..inset = inset
        ..round = round
        ..faceHeight = height
        ..overhang = overhang;
}

// The least room a label keeps from its face's edges, as ui_core's
// DesignFaceInsetCheck asks (4).
const double _breath = FrostedSpacing.s4;

// How far [label] set in [heavy] reaches past its width set in [own], either
// side, at the reader's text size.
double _overhang(
  BuildContext context,
  String label,
  TextStyle own,
  TextStyle heavy,
) {
  double width(TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final w = painter.width;
    painter.dispose();
    return w;
  }

  return math.max(0.0, (width(heavy) - width(own)) / 2);
}

class _RenderSpill extends RenderShiftedBox implements RawPaintsNothing {
  _RenderSpill(this._inset, this._round, this._faceHeight, this._overhang)
    : super(null);

  double _overhang;
  set overhang(double value) {
    if (value == _overhang) return;
    _overhang = value;
    markNeedsLayout();
  }

  double _inset;
  set inset(double value) {
    if (value == _inset) return;
    _inset = value;
    markNeedsLayout();
  }

  double _round;
  set round(double value) {
    if (value == _round) return;
    _round = value;
    markNeedsLayout();
  }

  double _faceHeight;
  set faceHeight(double value) {
    if (value == _faceHeight) return;
    _faceHeight = value;
    markNeedsLayout();
  }

  /// The smallest padding at the sides: what the round corners need at the top and the bottom of the text, and at least
  /// 4, with [overhang] added.
  double get _floor => math.max(_curve, _breath) + _overhang;

  double get _curve {
    final c = child;
    if (c == null || !_faceHeight.isFinite) return 0;
    // A corner past half the height draws as half the height.
    final r = math.min(_round, _faceHeight / 2);
    if (r <= 0) return 0;
    final tall = c.getMaxIntrinsicHeight(double.infinity);
    final into = tall / 2 - (_faceHeight / 2 - r);
    if (into <= 0) return 0;
    final d = math.min(into, r);
    return r - math.sqrt(r * r - d * d);
  }

  /// The padding above and below at [width]. When large text wraps, the first and the last line keep clear of the edge
  /// and the corners.
  double _rise(double width) {
    final c = child;
    if (c == null || !_faceHeight.isFinite || !width.isFinite) return 0;
    final inner = math.max(0.0, width - 2 * _side(width));
    final own = c.getMaxIntrinsicHeight(inner);
    // Words that fit the face with a label's breath above and below stand
    // centred in it as they always did; only taller ones (wrapped at large
    // text) are measured on one line. Two lines of 28 in a 62 face at 200%
    // stood 3 from its foot.
    if (own <= _faceHeight - 2 * _breath + 0.5) return 0;
    final line = c.getMaxIntrinsicHeight(double.infinity);
    if (own <= line + 0.5) return 0;
    return math.max(0, (_faceHeight - line) / 2);
  }

  /// The padding at the sides at [width]: [inset] when the content fits, less when it doesn't, and [inset] again when
  /// the label has to be cut off anyway.
  double _side(double width) {
    final c = child;
    final floor = _floor;
    if (c == null || !width.isFinite) return math.max(_inset, floor);
    final own = c.getMaxIntrinsicWidth(double.infinity);
    if (own > width - 2 * floor + 0.5) return math.max(_inset, floor);
    return math.max(((width - own) / 2).clamp(0.0, _inset), floor);
  }

  /// The smallest width with the whole label: its own with the smallest padding.
  @override
  double computeMinIntrinsicWidth(double height) =>
      (child?.getMaxIntrinsicWidth(height) ?? 0) + 2 * _floor;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      (child?.getMaxIntrinsicWidth(height) ?? 0) + 2 * math.max(_inset, _floor);

  @override
  double computeMinIntrinsicHeight(double width) =>
      (child?.getMinIntrinsicHeight(math.max(0, width - 2 * _side(width))) ??
          0) +
      2 * _rise(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      (child?.getMaxIntrinsicHeight(math.max(0, width - 2 * _side(width))) ??
          0) +
      2 * _rise(width);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final side = _side(constraints.maxWidth);
    final rise = _rise(constraints.maxWidth);
    final inner = constraints.deflate(
      EdgeInsets.symmetric(horizontal: side, vertical: rise),
    );
    final own = child?.getDryLayout(inner) ?? Size.zero;
    return constraints.constrain(
      Size(own.width + 2 * side, own.height + 2 * rise),
    );
  }

  @override
  void performLayout() {
    final side = _side(constraints.maxWidth);
    final c = child;
    if (c == null) {
      size = constraints.constrain(Size(2 * side, 0));
      return;
    }
    final rise = _rise(constraints.maxWidth);
    c.layout(
      constraints.deflate(
        EdgeInsets.symmetric(horizontal: side, vertical: rise),
      ),
      parentUsesSize: true,
    );
    size = constraints.constrain(
      Size(c.size.width + 2 * side, c.size.height + 2 * rise),
    );
    (c.parentData! as BoxParentData).offset = Offset(
      (size.width - c.size.width) / 2,
      (size.height - c.size.height) / 2,
    );
  }
}

/// Buttons side by side, all of the same width and height. A button whose label needs more space gets it, and the
/// others share the rest.
///
/// With [columns] one button alone takes only its share of the width. In a footer from 600 wide on, the buttons are at
/// the end. Use [FrostedButton]s without `expand`.
///
/// ```dart
/// FrostedButtonRow(children: [FrostedButton.glass(onPressed: cancel, child: Text('Cancel')), FrostedButton(icon: Icon(FrostedGlyphs.snowflake), onPressed: freeze, child: Text('Freeze'))])
/// ```
///
/// ```dart
/// FrostedButtonRow(columns: 2, children: [FrostedButton.glass(onPressed: report, child: Text('Report a problem'))])
/// ```
class FrostedButtonRow extends StatelessWidget {
  /// A row of [children].
  const FrostedButtonRow({
    required this.children,
    this.columns,
    this.style,
    super.key,
  });

  /// The buttons.
  final List<Widget> children;

  /// Into how many shares the width is divided; null for one for each button.
  final int? columns;

  /// Its style, over [FrostedComponentThemes.buttonGroup], for the surface round it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.buttonGroup],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) =>
      _ButtonRow(columns: columns, children: FrostedActRow.wrap(children));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties.add(IntProperty('columns', columns, defaultValue: null));
  }
}

class _ButtonRow extends MultiChildRenderObjectWidget {
  const _ButtonRow({required super.children, this.columns});

  final int? columns;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderButtonRow(
    Directionality.of(context),
    FrostedBreakpoints.gap(context),
    columns,
    _cap(context),
    FrostedFooterBand.around(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderButtonRow)
      ..direction = Directionality.of(context)
      ..gap = FrostedBreakpoints.gap(context)
      ..columns = columns
      ..cap = _cap(context)
      ..atEnd = FrostedFooterBand.around(context);
  }

  /// The greatest width of a button: 320 in a window from 600 wide on.
  static double _cap(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= frostedMeasureFrom
      ? frostedControlMeasure
      : double.infinity;
}

class _RowData extends ContainerBoxParentData<RenderBox> {}

class _RenderButtonRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _RowData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _RowData>
    implements RawPaintsNothing {
  _RenderButtonRow(
    this._direction,
    this._gap,
    this._columns,
    this._cap,
    this._atEnd,
  );

  /// Whether the buttons are at the end when there is space left, as in a footer.
  bool _atEnd;
  set atEnd(bool value) {
    if (value == _atEnd) return;
    _atEnd = value;
    markNeedsLayout();
  }

  double _cap;
  set cap(double value) {
    if (value == _cap) return;
    _cap = value;
    markNeedsLayout();
  }

  int? _columns;
  set columns(int? value) {
    if (value == _columns) return;
    _columns = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _RowData) child.parentData = _RowData();
  }

  double _gaps(int n) => _gap * math.max(0, n - 1);

  /// The width of each button: equal shares, or the smallest width a button needs when that is more. When even those
  /// don't fit, all become narrower. In a wide window a share is at most [_cap], but where the row would then end a
  /// little short of the edge, the shares grow to fill it.
  List<double> _widths(double given) {
    final kids = getChildrenAsList();
    final shares = math.max(kids.length, _columns ?? 0);
    final width = given <= _cap * 1.25 * shares + _gaps(shares)
        ? given
        : _cap * shares + _gaps(shares);
    if (kids.isEmpty || !width.isFinite) {
      return [for (final c in kids) c.getMaxIntrinsicWidth(double.infinity)];
    }
    final least = [
      for (final c in kids) c.getMinIntrinsicWidth(double.infinity),
    ];
    final n = math.max(kids.length, _columns ?? 0);
    // The buttons' own columns: the empty ones keep their shares.
    final room = math.max(0.0, width - _gaps(n)) * kids.length / n;
    final own = least;
    final total = own.fold(0.0, (a, b) => a + b);
    if (total >= room) {
      return [
        for (final w in own) total == 0 ? room / kids.length : room * w / total,
      ];
    }
    final fixed = List<double?>.filled(kids.length, null);
    var left = room;
    var open = kids.length;
    var changed = true;
    while (changed && open > 0) {
      changed = false;
      final share = left / open;
      for (var i = 0; i < kids.length; i++) {
        if (fixed[i] == null && own[i] > share) {
          fixed[i] = own[i];
          left -= own[i];
          open--;
          changed = true;
        }
      }
    }
    final share = open == 0 ? 0.0 : left / open;
    return [for (final w in fixed) w ?? share];
  }

  double _extent(BoxConstraints c, List<double> widths) => c.hasBoundedWidth
      ? c.maxWidth
      : widths.fold(0.0, (a, b) => a + b) + _gaps(widths.length);

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) {
    var sum = 0.0;
    var n = 0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      sum += c.getMaxIntrinsicWidth(height);
      n++;
    }
    return sum + _gaps(n);
  }

  double _tallest(double width, double Function(RenderBox, double) measure) {
    final widths = _widths(width);
    var h = 0.0;
    var i = 0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      h = math.max(h, measure(c, widths[i++]));
    }
    return h;
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _tallest(width, (c, w) => c.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _tallest(width, (c, w) => c.getMaxIntrinsicHeight(w));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final widths = _widths(constraints.maxWidth);
    final h = _tallest(
      constraints.maxWidth,
      (c, w) => c.getDryLayout(BoxConstraints.tightFor(width: w)).height,
    );
    return constraints.constrain(Size(_extent(constraints, widths), h));
  }

  @override
  void performLayout() {
    final widths = _widths(constraints.maxWidth);
    final extent = _extent(constraints, widths);
    var h = 0.0;
    var i = 0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      c.layout(
        BoxConstraints.tightFor(width: widths[i++]),
        parentUsesSize: true,
      );
      h = math.max(h, c.size.height);
    }
    // The room the acts leave (a capped share, an empty column) goes before
    // them in a footer.
    final used = widths.fold(0.0, (a, b) => a + b) + _gaps(widths.length);
    var x = _atEnd ? math.max(0.0, extent - used) : 0.0;
    i = 0;
    for (var c = firstChild; c != null; c = childAfter(c)) {
      final w = widths[i++];
      (c.parentData! as _RowData).offset = Offset(
        _direction == TextDirection.rtl ? extent - x - w : x,
        (h - c.size.height) / 2,
      );
      x += w + _gap;
    }
    size = constraints.constrain(Size(extent, h));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// A line of text with a link in it: [link] is the part of [text] that can be pressed, with a thin line below it. The
/// link never wraps. A screen reader reads it as a link of its own.
///
/// ```dart
/// FrostedLink('at Blue Fern Café in October, \$6.48 a visit', link: 'Blue Fern Café', onPressed: openCategory)
/// ```
///
/// ```dart
/// FrostedLink('Change these any time in Profile.', link: 'Profile', onPressed: openProfile)
/// ```
class FrostedLink extends StatelessWidget {
  /// A line of [text] with a [link].
  const FrostedLink(
    this.text, {
    required this.link,
    required this.onPressed,
    this.linkKey,
    this.textAlign = TextAlign.start,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The whole text.
  final String text;

  /// The part of [text] that is the link.
  final String link;

  /// Called when the link is pressed; null disables it.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// The key of the link.
  final Key? linkKey;

  /// How the lines are aligned.
  final TextAlign textAlign;

  /// Its style, over [FrostedComponentThemes.link], for the surface round it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.link],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final style = t.textTheme.bodyMedium;
    final at = link.isEmpty ? -1 : text.indexOf(link);
    assert(at >= 0, 'FrostedLink: the link "$link" is not in "$text".');
    if (at < 0) return Text(text, textAlign: textAlign, style: style);
    final end = at + link.length;
    // Set in a sentence (a WidgetSpan of a paragraph), it is a run of its
    // words: the sentence scales it with the reader's text size, and it stands
    // no taller than the line, where a touch target would open a gap.
    final inSentence =
        context.findAncestorRenderObjectOfType<RenderParagraph>() != null;
    final line = Text.rich(
      TextSpan(
        children: [
          if (at > 0) TextSpan(text: text.substring(0, at)),
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            // Its own node: a line merges what a span holds into its words,
            // and the link would take the whole line with it.
            child: Semantics(
              container: true,
              // A link answers a pointer in its words: they take the text
              // colour and the hairline under them darkens, no plate behind.
              child: FrostedOwnPointer(
                child: FrostedPressable(
                  focusNode: focusNode,
                  autofocus: autofocus,
                  key: linkKey,
                  onPressed: onPressed,
                  semanticLabel: link,
                  role: FrostedPressRole.link,
                  padded: !inSentence,
                  // The keyboard's plate round the words takes Frosted's
                  // smallest corner (a square plate read as a selection).
                  radius: t.corner(RawCorner.extraSmall, FrostedCorners.r6),
                  builder: (context, states, _) => FrostedDim(
                    off: onPressed == null,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: frostedPointed(states) ? 1 : 0),
                      duration: FrostedMotion.of(context).fast,
                      curve: FrostedMotion.of(context).curve,
                      builder: (context, lit, _) => CustomPaint(
                        foregroundPainter: _Hairline(
                          t.colorScheme.textPrimary.withValues(
                            alpha: 0.2 + 0.5 * lit,
                          ),
                        ),
                        child: Text(
                          link,
                          maxLines: 1,
                          style: style.c(
                            Color.lerp(
                              t.colorScheme.textSecondary,
                              t.colorScheme.textPrimary,
                              lit,
                            )!,
                          ),
                          // The span scales it with the line's text already.
                          textScaler: TextScaler.noScaling,
                          // The letters' own box, without the line's leading:
                          // the hairline hangs under it.
                          textHeightBehavior: const TextHeightBehavior(
                            applyHeightToFirstAscent: false,
                            applyHeightToLastDescent: false,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (end < text.length) TextSpan(text: text.substring(end)),
        ],
      ),
      textAlign: textAlign,
      style: style,
    );
    return inSentence ? MediaQuery.withNoTextScaling(child: line) : line;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('text', text))
      ..add(StringProperty('link', link))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(DiagnosticsProperty<Key>('linkKey', linkKey, defaultValue: null))
      ..add(
        EnumProperty<TextAlign>(
          'textAlign',
          textAlign,
          defaultValue: TextAlign.start,
        ),
      );
  }
}

/// Draws a line, one pixel high, just below the text.
class _Hairline extends CustomPainter {
  const _Hairline(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    Rect.fromLTWH(0, size.height, size.width, 1),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_Hairline oldDelegate) => oldDelegate.color != color;
}

/// Gives a label in a heavier weight the width that [text] has in [style], so that a button in dark mode is as wide as
/// in light mode.
class _SetAsWide extends SingleChildRenderObjectWidget {
  const _SetAsWide({
    required this.text,
    required this.style,
    required super.child,
  });

  final String text;
  final TextStyle style;

  TextPainter _measure(BuildContext context) {
    var own = DefaultTextStyle.of(context).style.merge(style);
    if (MediaQuery.boldTextOf(context)) {
      own = own.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    return TextPainter(
      text: TextSpan(text: text, style: own),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      maxLines: 1,
    );
  }

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSetAsWide(_measure(context));

  @override
  void updateRenderObject(BuildContext context, _RenderSetAsWide renderObject) {
    renderObject.measure = _measure(context);
  }
}

class _RenderSetAsWide extends RenderShiftedBox
    with RelayoutWhenSystemFontsChangeMixin
    implements RawPaintsNothing {
  _RenderSetAsWide(this._measure) : super(null);

  @override
  void systemFontsDidChange() {
    super.systemFontsDidChange();
    _measure.markNeedsLayout();
  }

  TextPainter _measure;
  set measure(TextPainter value) {
    final old = _measure;
    if (value.text == old.text &&
        value.textDirection == old.textDirection &&
        value.textScaler == old.textScaler &&
        value.locale == old.locale) {
      value.dispose();
      return;
    }
    _measure = value;
    old.dispose();
    markNeedsLayout();
  }

  /// The width of the text in its own weight.
  double get _own => (_measure..layout()).maxIntrinsicWidth;

  @override
  double computeMinIntrinsicWidth(double height) => _own;

  @override
  double computeMaxIntrinsicWidth(double height) => _own;

  BoxConstraints _inner(BoxConstraints constraints, RenderBox child) {
    final width = constraints.constrainWidth(_own);
    // The heavier word's own room: a word cut short at its own weight is
    // cut as short heavier, not sooner.
    final grow = math.max(
      0.0,
      child.getMaxIntrinsicWidth(double.infinity) - _own,
    );
    return BoxConstraints(
      maxWidth: width + grow,
      minHeight: constraints.minHeight,
      maxHeight: constraints.maxHeight,
    );
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final inner = child.getDryLayout(_inner(constraints, child));
    return constraints.constrain(
      Size(constraints.constrainWidth(_own), inner.height),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_inner(constraints, child), parentUsesSize: true);
    size = constraints.constrain(
      Size(constraints.constrainWidth(_own), child.size.height),
    );
    (child.parentData! as BoxParentData).offset = Offset(
      (size.width - child.size.width) / 2,
      (size.height - child.size.height) / 2,
    );
  }

  @override
  void dispose() {
    _measure.dispose();
    super.dispose();
  }
}

/// The height of [child] when it is a text button with a surface of its own;
/// null for any other widget. Not exported.
double? frostedButtonHeight(BuildContext context, Widget? child) {
  if (child is! FrostedButton || child._face == _Face.quiet) return null;
  final t = context.frostedTheme;
  final steps = t.controlHeights.atDensity(t.density);
  return FrostedStyleLayers(
    child.style,
    t.components.button,
    const <WidgetState>{},
    t,
  ).heightOr(
    child.size == FrostedButtonSize.small ? steps.small : steps.medium,
  );
}
