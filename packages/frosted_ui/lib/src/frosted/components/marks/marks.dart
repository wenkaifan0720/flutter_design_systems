import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import '../../glyphs.dart';

import '../../chrome_metrics.dart';
import '../../format.dart';
import '../../parts/cap.dart';
import '../../parts/corner.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/hit_slop.dart';
import '../../parts/ink_on.dart';
import '../../parts/key_focus.dart';
import '../../parts/own_size.dart';
import '../../parts/press_face.dart';
import '../../parts/shared_words.dart';
import '../../parts/styled.dart';
import '../../parts/text_growth.dart';
import '../../theme.dart';
import '../money/money.dart';
import '../../parts/words.dart';

/// The sizes of a mark.
enum FrostedMarkSize {
  /// Small: 32 wide.
  small(
    FrostedChromeMetrics.markSmall,
    FrostedChromeMetrics.markSmallRadius,
    FrostedChromeMetrics.markSmallGlyph,
    FrostedChromeMetrics.markSmallType,
  ),

  /// For a row: 36 wide.
  regular(
    FrostedChromeMetrics.mark,
    FrostedChromeMetrics.markRadius,
    FrostedChromeMetrics.markGlyph,
    FrostedChromeMetrics.markType,
  ),

  /// For the top of a page: 56 wide.
  large(
    FrostedChromeMetrics.markLarge,
    FrostedChromeMetrics.markLargeRadius,
    FrostedChromeMetrics.markLargeGlyph,
    FrostedChromeMetrics.markLargeType,
  );

  const FrostedMarkSize(this.side, this.radius, this.glyph, this.type);

  /// The width.
  final double side;

  /// The corner radius.
  final double radius;

  /// The size of the icon.
  final double glyph;

  /// The size of the letters.
  final double type;
}

/// The square with round corners behind letters or an icon: pale in the hue with a thin border, or grey without a hue.
class _Squircle extends StatelessWidget {
  const _Squircle({
    required this.size,
    required this.hue,
    required this.growth,
    required this.child,
  });

  final FrostedMarkSize size;
  final FrostedHue? hue;

  // The reader's text size's growth ([frostedTextGrowth]): the squircle
  // grows with the words and the glyph it holds.
  final double growth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    return SizedBox.square(
      dimension: size.side * growth,
      child: FrostedGlass(
        material: FrostedMaterial.paint,
        radius: BorderRadius.circular(
          t.corner(RawCorner.small, size.radius) * growth,
        ),
        color: hue?.tintSolid ?? t.glass.tint,
        ring: hue?.edge,
        child: Center(child: child),
      ),
    );
  }
}

/// The first letters of a [name] on a small square in a pale [hue], at the start of a row or a page.
///
/// It grows with the text size. A screen reader reads it only with a [label], which it needs when the name isn't beside
/// it.
///
/// ```dart
/// FrostedMonogram('Blue Fern Café', hue: context.frostedTheme.hues.coral)
/// ```
class FrostedMonogram extends StatelessWidget {
  /// The first letters of [name].
  const FrostedMonogram(
    this.name, {
    this.hue,
    this.size = FrostedMarkSize.regular,
    this.label,
    this.style,
    super.key,
  });

  /// The name.
  final String name;

  /// The colour; null is grey.
  final FrostedHue? hue;

  /// Its size.
  final FrostedMarkSize size;

  /// What a screen reader reads; null for nothing.
  final String? label;

  /// Its style, over [FrostedComponentThemes.mark], for its surface, its size, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.mark],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final hue = _pageHue(context, this.hue);
    final growth = frostedTextGrowth(context);
    final mark = _Squircle(
      size: size,
      hue: hue,
      growth: growth,
      child: frostedCapCentred(
        Text(
          FrostedFormat.initials(
            name,
            locale: Localizations.maybeLocaleOf(context),
          ),
          maxLines: 1,
          // Grown with the squircle, so the letters keep their room in it.
          textScaler: TextScaler.noScaling,
          style: t.textTheme.monogram
              .at(size.type * growth)
              .copyWith(height: 1)
              .c(hue?.foreground ?? t.colorScheme.textTertiary),
        ),
      ),
    );
    // Beside the words that name it (a row's title, a record's heading) the
    // letters would only repeat them: it is decoration unless it is given
    // words of its own.
    if (label == null) return ExcludeSemantics(child: mark);
    return Semantics(
      label: label,
      image: true,
      child: ExcludeSemantics(child: mark),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('name', name))
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue, defaultValue: null))
      ..add(
        EnumProperty<FrostedMarkSize>(
          'size',
          size,
          defaultValue: FrostedMarkSize.regular,
        ),
      )
      ..add(StringProperty('label', label, defaultValue: null));
  }
}

/// An icon on a small square in a pale [hue], as for an account or a category. With [quiet] it is grey. A screen reader
/// reads it only with a [label].
///
/// ```dart
/// FrostedIconMark(Icon(FrostedGlyphs.wallet), hue: context.frostedTheme.hues.cyan, label: 'Everyday')
/// ```
class FrostedIconMark extends StatelessWidget {
  /// A mark with an [icon].
  const FrostedIconMark(
    this.icon, {
    this.hue,
    this.size = FrostedMarkSize.regular,
    this.quiet = false,
    this.label,
    this.style,
    super.key,
  });

  /// The icon.
  final Widget icon;

  /// The colour; null is grey.
  final FrostedHue? hue;

  /// Its size.
  final FrostedMarkSize size;

  /// Whether it is grey, without a border.
  final bool quiet;

  /// What a screen reader reads; null for nothing.
  final String? label;

  /// Its style, over [FrostedComponentThemes.mark], for its surface, its size, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.mark],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final tinted = quiet ? null : _pageHue(context, hue);
    final growth = frostedTextGrowth(context);
    final token = _Squircle(
      size: size,
      hue: tinted,
      growth: growth,
      child: IconTheme.merge(
        data: IconThemeData(
          size:
              (quiet ? FrostedChromeMetrics.markSmallGlyph : size.glyph) *
              growth,
          color: tinted?.foreground ?? t.colorScheme.textTertiary,
        ),
        child: icon,
      ),
    );
    if (label == null) return ExcludeSemantics(child: token);
    return Semantics(
      label: label,
      image: true,
      child: ExcludeSemantics(child: token),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue, defaultValue: null))
      ..add(
        EnumProperty<FrostedMarkSize>(
          'size',
          size,
          defaultValue: FrostedMarkSize.regular,
        ),
      )
      ..add(FlagProperty('quiet', value: quiet, ifTrue: 'quiet'))
      ..add(StringProperty('label', label, defaultValue: null));
  }
}

/// A date on a small block, with the month above the day, as for a bill. With [soon] it has the colour of [hue]. A
/// screen reader reads the date.
///
/// ```dart
/// FrostedDateBlock(DateTime(2026, 11, 1))
/// ```
///
/// ```dart
/// FrostedDateBlock(DateTime(2026, 11, 1), soon: true, hue: context.frostedTheme.hues.periwinkle)
/// ```
class FrostedDateBlock extends StatelessWidget {
  /// A block with a [date].
  const FrostedDateBlock(
    this.date, {
    this.soon = false,
    this.hue,
    this.style,
    super.key,
  });

  /// The date.
  final DateTime date;

  /// Whether the date is near, which gives the block its [hue].
  final bool soon;

  /// The colour, used only with [soon].
  final FrostedHue? hue;

  /// Its style, over [FrostedComponentThemes.mark], for its surface, its size, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.mark],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final lit = soon ? _pageHue(context, hue) : null;
    final growth = frostedTextGrowth(context);
    final month = t.textTheme.labelMedium;
    final day = t.textTheme.titleLarge.medium;
    return Semantics(
      label: FrostedSharedLocalizations.of(context).shortDate(date),
      image: true,
      child: ExcludeSemantics(
        child: SizedBox.fromSize(
          size: FrostedChromeMetrics.dateBlock * growth,
          child: FrostedGlass(
            material: FrostedMaterial.paint,
            radius: BorderRadius.circular(
              t.corner(RawCorner.small, FrostedChromeMetrics.dateBlockRadius) *
                  growth,
            ),
            color: lit?.tintSolid ?? t.glass.tint,
            ring: lit?.edge,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: FrostedChromeMetrics.dateGap * growth,
              children: [
                // `.date b`: 500 12/1 in the text face, the tertiary ink
                // (the hue's ink at 0.75 when soon).
                Text(
                  FrostedSharedLocalizations.of(context).shortMonth(date),
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: month
                      .at(month.fontSize! * growth)
                      .copyWith(height: 1)
                      .c(
                        lit == null
                            ? t.colorScheme.textTertiary
                            : lit.foreground.withValues(alpha: 0.75),
                      ),
                ),
                // `.date span`: 500 16/1 in the display face, -.01em.
                Text(
                  RawWidgetsLocalizations.of(context).formatDecimal(date.day),
                  maxLines: 1,
                  textScaler: TextScaler.noScaling,
                  style: day
                      .at(day.fontSize! * growth)
                      .copyWith(height: 1)
                      .tracked(-0.01)
                      .c(lit?.foreground ?? t.colorScheme.textPrimary),
                ),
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
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<DateTime>('date', date))
      ..add(FlagProperty('soon', value: soon, ifTrue: 'soon'))
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue, defaultValue: null));
  }
}

/// The surfaces of a [FrostedTag].
enum FrostedTagVariant {
  /// A pale colour: grey, or that of the tone.
  wash,

  /// Glass, for a bank card.
  glass,
}

/// A small label for a status, with perhaps an [icon], in the colour of its [tone]. It can have a number before the
/// label ([lead]) or after it ([figure]). It can't be pressed.
///
/// ```dart
/// FrostedTag(Text('On track'), icon: Icon(FrostedGlyphs.check), tone: FrostedTone.success)
/// ```
///
/// ```dart
/// FrostedTag(Text('·'), lead: '\$1,259.82', figure: '0.53%', icon: Icon(FrostedGlyphs.arrowUpRight), tone: FrostedTone.success)
/// ```
///
/// ```dart
/// FrostedTag(Text('Credit'), variant: FrostedTagVariant.glass)
/// ```
class FrostedTag extends StatelessWidget {
  /// A tag with a [label].
  const FrostedTag(
    this.label, {
    this.icon,
    this.tone = FrostedTone.quiet,
    this.variant = FrostedTagVariant.wash,
    this.figure,
    this.lead,
    this.style,
    super.key,
  });

  /// The label.
  final Widget label;

  /// The icon before the label; null for none.
  final Widget? icon;

  /// What it means, which gives the colour.
  final FrostedTone tone;

  /// Its surface.
  final FrostedTagVariant variant;

  /// The number after the label.
  final String? figure;

  /// The number before the label.
  final String? lead;

  /// Its style, over [FrostedComponentThemes.tag], for its surface, its size, its text and its icons.
  ///
  /// Also uses `overlayColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled.surface(
    layers: [style, FrostedTheme.of(context).components.tag],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = FrostedTheme.pageOf(context);
    final glass = variant == FrostedTagVariant.glass;
    final ink = glass ? t.pearl.textSecondary : t.toneTextColor(tone);
    // The pill, its words, its figures and its glyph grow together with the
    // reader's text size, so a tag stands as large as the row's words.
    final growth = frostedTextGrowth(context);
    final base = t.textTheme.labelSmall;
    final words = base.at(base.fontSize! * growth).copyWith(height: 1).c(ink);
    final height = FrostedChromeMetrics.chipHeight * growth;
    return Semantics(
      label: [?lead, ?frostedPlainText(label), ?figure].join(' '),
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        child: FrostedGlass(
          material: FrostedMaterial.paint,
          radius: BorderRadius.circular(t.roundEnd(height / 2)),
          color: glass ? t.sheens.pillFill : t.toneTint(tone),
          ring: glass ? t.sheens.pillRing : null,
          shadows: glass
              ? [BoxShadow(color: t.sheens.pillEdge, spreadRadius: 1)]
              : const <BoxShadow>[],
          padding: EdgeInsets.symmetric(
            horizontal: FrostedChromeMetrics.chipInset * growth,
          ),
          // Sized above by the growth, so the words and the figures scale
          // once, together (a "13" scaled on its own stood out of its pill).
          child: MediaQuery.withNoTextScaling(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: FrostedChromeMetrics.chipGap * growth,
              children: [
                if (icon case final icon?)
                  IconTheme.merge(
                    data: IconThemeData(
                      size: FrostedChromeMetrics.chipGlyph * growth,
                      color: ink,
                    ),
                    child: icon,
                  ),
                if (lead != null)
                  // The figures lead the words, a size up.
                  FrostedNumberText(lead!, style: words.at(14 * growth)),
                // Held to a narrower slot (a row's end), the words give way.
                Flexible(
                  child: frostedText(
                    context,
                    label,
                    words,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                  ),
                ),
                if (figure != null)
                  // The figures a size up, in the display face.
                  FrostedNumberText(figure!, style: words.at(14 * growth)),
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
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(
        EnumProperty<FrostedTone>(
          'tone',
          tone,
          defaultValue: FrostedTone.quiet,
        ),
      )
      ..add(
        EnumProperty<FrostedTagVariant>(
          'variant',
          variant,
          defaultValue: FrostedTagVariant.wash,
        ),
      )
      ..add(StringProperty('figure', figure, defaultValue: null))
      ..add(StringProperty('lead', lead, defaultValue: null));
  }
}

/// A small round swatch of a [hue], as in a legend. With [part] it is pale. A screen reader doesn't read it.
///
/// ```dart
/// FrostedSwatch(context.frostedTheme.hues.orchid)
/// ```
class FrostedSwatch extends StatelessWidget {
  /// A swatch of a [hue].
  const FrostedSwatch(
    this.hue, {
    this.size = FrostedChromeMetrics.swatch,
    this.part = false,
    this.style,
    super.key,
  });

  /// The colour.
  final FrostedHue hue;

  /// Its width.
  final double size;

  /// Whether it is pale, with a thin border.
  final bool part;

  /// Its style, over [FrostedComponentThemes.mark], for the surface round it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.mark],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: part ? null : hue.dot,
          color: part ? hue.tintSolid : null,
          border: part ? Border.all(color: hue.edge) : null,
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<FrostedHue>('hue', hue))
      ..add(
        DoubleProperty('size', size, defaultValue: FrostedChromeMetrics.swatch),
      )
      ..add(FlagProperty('part', value: part, ifTrue: 'part'));
  }
}

/// A round checkbox. With null as [value] it has a dash, for partly checked.
///
/// A press, Enter or Space changes it; with null as [onChanged] it is disabled. With [error] its mark is red. A screen
/// reader reads [semanticLabel].
///
/// ```dart
/// FrostedCheckbox(value: kept, semanticLabel: 'Walk 5,000 steps', onChanged: (v) => setState(() => kept = v!))
/// ```
class FrostedCheckbox extends StatelessWidget {
  /// A checkbox with a [value].
  const FrostedCheckbox({
    required this.value,
    required this.semanticLabel,
    this.onChanged,
    this.error = false,
    this.tristate = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : assert(tristate || value != null, 'Only a tristate check is mixed.');

  /// Whether it is checked; null for partly, as for a checkbox that selects several others.
  final bool? value;

  /// Called with the next value; null disables it. After partly checked comes checked, and with [tristate] the order is
  /// false, true, null.
  final ValueChanged<bool?>? onChanged;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// Its name for a screen reader.
  final String semanticLabel;

  /// Whether it has an error, which makes the mark red and is read by a screen reader.
  final bool error;

  /// Whether a press also goes to partly checked.
  final bool tristate;

  /// Its style, over [FrostedComponentThemes.checkbox], also in the state `selected`.
  ///
  /// `foregroundColor` and `iconSize` are those of the check mark, `fixedSize` is the size of the box, and `textStyle`
  /// that of the "!" of an error. The tap target stays at least 40.
  ///
  /// ```dart
  /// FrostedCheckbox(
  ///   value: kept,
  ///   semanticLabel: 'Walk 5,000 steps',
  ///   onChanged: keep,
  ///   style: const FrostedStyle(
  ///     shape: WidgetStatePropertyAll(
  ///       RoundedRectangleBorder(
  ///         borderRadius: BorderRadius.all(Radius.circular(6)),
  ///       ),
  ///     ),
  ///   ),
  /// )
  /// ```
  ///
  /// Doesn't use `iconColor` and `padding`.
  final FrostedStyle? style;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => tristate ? false : true,
  };

  /// The colour over the glass: a little when it is checked, more while an empty one is pressed.
  static Color? _frost(
    FrostedThemeData t, {
    required bool on,
    required bool down,
  }) => switch ((on, down)) {
    (false, true) => t.colorScheme.borderStrong,
    (true, false) => t.glass.tint,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final live = onChanged != null;
    void flip() => onChanged?.call(_next);
    final motion = FrostedMotion.of(context);
    final duration = motion.fast;
    final on = value ?? true;
    // Its own error, or that of a field round it.
    final wrong = error || RawInputDecorator.isErrorOf(context);
    final s = FrostedStyleLayers(style, t.components.checkbox, {
      if (on) WidgetState.selected,
      if (wrong) WidgetState.error,
      if (!live) WidgetState.disabled,
    }, t);
    final cut = s.cut(FrostedCorners.full);
    final fill = s.fill;
    final side = s.side;
    const look = Size.square(FrostedChromeMetrics.check);
    final bead = s.sizeConstraints?.constrain(look) ?? look;
    final extent = bead.shortestSide;
    final round = FrostedStyleLayers.radiusOf(cut, extent, extent / 2);
    // The opening is a small bead of glass in a field's language: a well a
    // step deeper than the glass it stands on, shaded along its top inside
    // edge, its rim the lit hairline in light mode and the dark glass's rim in
    // dark mode, never a dark line; wrong or not, the rim stays neutral.
    // Checked, the bead takes a little more frost and the check is printed
    // in the words' ink; a wrong one prints its mark in the over ink, an
    // empty one a "!". The keyboard's focus lights the bead's rim, and in
    // light mode it rises (FrostedGlass, under the check's FrostedCleared).
    final mark = s.foreground ?? (wrong ? t.colorScheme.over : null);
    // In light mode a checked one holds its value in ink: an ink disc (the main
    // act's fill, without its lift) with the tick in the act's light word,
    // easing in over the glass. A wrong one keeps its glass and its over
    // ink; in dark mode the glass reads as it is; an app's fill is its own,
    // its tick in the words' ink where that reads on it.
    final inked = on && !t.isDark && fill == null && !wrong;
    final tick =
        mark ??
        (inked
            ? t.colorScheme.onButton
            : fill == null
            ? null
            : frostedCheckOn(t, fill));
    // Under a finger an empty check takes the strong hairline's ink, and a
    // checked one loses its frost: the press shows on both.
    // Under the keyboard the ink disc grows a little lighter, as the main
    // button does: the light round the check (`lit`) reaches it too.
    Widget disc(bool down, double lit) => SizedBox.fromSize(
      size: bead,
      child: FrostedGlass(
        material: fill == null
            ? frostedOpeningMaterial(t, FrostedMaterial.well, enabled: live)
            : FrostedMaterial.paint,
        radius: BorderRadius.circular(round),
        shape: cut,
        color: fill ?? (on ? null : frostedOpening(t, enabled: live)),
        overlayColor: _frost(t, on: on, down: down),
        edge: side?.color,
        edges: side == null
            ? const EdgeInsets.all(FrostedChromeMetrics.outline)
            : EdgeInsets.all(side.width),
        ring: side != null ? null : s.edge ?? frostedLitEdge(t, t.controlEdge),
        shadows: s.lift(const <BoxShadow>[]),
        child: Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            // The ink is the bead's own outline, over its rim. Only an app's
            // side takes room inside the glass: the ink reaches out over it.
            if (fill == null && !t.isDark)
              Positioned.fill(
                left: -(side?.width ?? 0),
                top: -(side?.width ?? 0),
                right: -(side?.width ?? 0),
                bottom: -(side?.width ?? 0),
                child: FrostedFade(
                  opacity: inked ? 1 : 0,
                  child: FrostedClearing(
                    level: 0,
                    lit: lit,
                    child: FrostedGlass(
                      material: FrostedMaterial.paint,
                      radius: BorderRadius.circular(round),
                      shape: cut,
                      gradients: [t.colorScheme.buttonFill],
                      sheen: t.colorScheme.buttonSheen,
                    ),
                  ),
                ),
              ),
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedScale(
                    scale: on ? 1 : 0,
                    duration: duration,
                    curve: motion.curve,
                    child: FrostedGlyph(
                      value == null ? RawGlyph.indeterminate : RawGlyph.check,
                      size:
                          s.iconSize ??
                          FrostedChromeMetrics.checkGlyph *
                              extent /
                              FrostedChromeMetrics.check,
                      color: tick ?? t.colorScheme.textPrimary,
                    ),
                  ),
                  if (wrong && !on)
                    Text(
                      '!',
                      textScaler: TextScaler.noScaling,
                      style: t.textTheme.labelLarge.semibold
                          .c(mark ?? t.colorScheme.over)
                          .merge(s.textStyle),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    // The disc stands in the target, laid out round it (as Material pads a
    // checkbox): the node, the press and the pointer span the target; the
    // focus ring hugs the disc. A mark that takes no press stands in the
    // same target, so turning it off moves nothing round it.
    return FrostedOwnSize(
      // Its own node, wherever it stands: a check in a labelled region (a
      // table's select-all) never lends that region its check and its tap.
      child: FrostedFocusHeard(
        builder: (context, focused) => Semantics(
          focused: live ? focused : null,

          container: true,
          // For VoiceOver on a Mac Flutter has no mixed box: it is in the name.
          label:
              value == null &&
                  !kIsWeb &&
                  defaultTargetPlatform == TargetPlatform.macOS
              ? [
                  semanticLabel,
                  RawWidgetsLocalizations.of(context).mixedLabel,
                ].join('\n')
              : semanticLabel,
          checked: value ?? false,
          mixed: value == null,
          enabled: live,
          focusable: live,
          onTap: live ? flip : null,
          validationResult: wrong
              ? SemanticsValidationResult.invalid
              : SemanticsValidationResult.none,
          excludeSemantics: true,
          child: GestureDetector(
            // The node above takes the tap for assistive tech.
            excludeFromSemantics: true,
            onTap: live ? flip : null,
            child: FrostedPressArea(
              enabled: live,
              child: MouseRegion(
                cursor: live ? SystemMouseCursors.click : MouseCursor.defer,
                child: FrostedHitSlop(
                  // A bare one starts on its column's keyline.
                  alignment: AlignmentDirectional.centerStart,

                  // The bead is read by its box: in light mode its lit top lip is
                  // near the page's light, so its drawn top is not its edge.
                  child: FrostedKeyFocus(
                    focusNode: focusNode,
                    autofocus: autofocus,
                    enabled: live,
                    radius: round,
                    keys: {
                      if (live) ...{
                        LogicalKeyboardKey.enter: flip,
                        LogicalKeyboardKey.space: flip,
                      },
                    },
                    child: FrostedPressedSurface(
                      child: Builder(
                        builder: (context) => FrostedDim(
                          off: !live,
                          child: disc(
                            FrostedPressArea.isDown(context),
                            FrostedClearing.litOf(context),
                          ),
                        ),
                      ),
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

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value))
      ..add(ObjectFlagProperty<ValueChanged<bool?>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(FlagProperty('error', value: error, ifTrue: 'error'))
      ..add(FlagProperty('tristate', value: tristate, ifTrue: 'tristate'))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

/// The [hue] of your app for something directly on the page, in the version that can be read on the backdrop
/// ([FrostedPageForeground]).
FrostedHue? _pageHue(BuildContext context, FrostedHue? hue) =>
    hue == null ? null : FrostedPageForegroundScope.hueOf(context, hue);
