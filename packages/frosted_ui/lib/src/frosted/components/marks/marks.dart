import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import '../../glyphs.dart';

import '../../chrome_metrics.dart';
import '../../format.dart';
import '../../parts/cap.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/hit_slop.dart';
import '../../parts/key_focus.dart';
import '../../parts/own_size.dart';
import '../../parts/press_face.dart';
import '../../parts/shared_words.dart';
import '../../parts/styled.dart';
import '../../parts/text_growth.dart';
import '../../theme.dart';
import '../money/money.dart';
import '../../parts/words.dart';

/// How large a mark stands: a row's (36), a ticket's or a browse card's
/// (32), a record's (56).
enum FrostedMarkSize {
  /// 32 across, corners 10, its glyph 16 and its letters 12.
  small(
    FrostedChromeMetrics.markSmall,
    FrostedChromeMetrics.markSmallRadius,
    FrostedChromeMetrics.markSmallGlyph,
    FrostedChromeMetrics.markSmallType,
  ),

  /// 36 across, corners 11, its glyph 18 and its letters 13.
  regular(
    FrostedChromeMetrics.mark,
    FrostedChromeMetrics.markRadius,
    FrostedChromeMetrics.markGlyph,
    FrostedChromeMetrics.markType,
  ),

  /// 56 across, corners 17, its glyph 24 and its letters 20.
  large(
    FrostedChromeMetrics.markLarge,
    FrostedChromeMetrics.markLargeRadius,
    FrostedChromeMetrics.markLargeGlyph,
    FrostedChromeMetrics.markLargeType,
  );

  const FrostedMarkSize(this.side, this.radius, this.glyph, this.type);

  /// How wide the mark is.
  final double side;

  /// Its corner.
  final double radius;

  /// Its glyph's size.
  final double glyph;

  /// Its letters' size.
  final double type;
}

/// The tinted squircle a monogram or a token sits on: the hue's small
/// solid with its hairline inside the edge, or the tint with no edge when
/// there is no hue.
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

/// A name's initials on a tinted square, to lead a row or a record (as
/// Material's `CircleAvatar` with letters).
///
/// The first letters of [name] stand on the [hue]'s tint in its text colour, or on
/// plain glass in the quiet text colour when [hue] is null. It is 36 across in a row
/// ([FrostedMarkSize.regular]), 32 small and 56 large, and grows with the
/// reader's text size. Beside the text that name it (a row's title) it is
/// decoration, which a screen reader passes by; give it a [label] when it
/// stands alone.
///
/// ```dart
/// FrostedMonogram('Blue Fern Café', hue: context.frostedTheme.hues.coral)
/// ```
class FrostedMonogram extends StatelessWidget {
  /// Creates a [FrostedMonogram].
  const FrostedMonogram(
    this.name, {
    this.hue,
    this.size = FrostedMarkSize.regular,
    this.label,
    this.style,
    super.key,
  });

  /// Whose monogram it is: the merchant's or the payer's name.
  final String name;

  /// The hue it is set in; null is the quiet mark on the tint.
  final FrostedHue? hue;

  /// How large it stands.
  final FrostedMarkSize size;

  /// What a screen reader says; null leaves it out as decoration.
  final String? label;

  /// This part's style, over the theme's `components.mark`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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

/// A glyph on a tinted squircle (icon-tile): an account's, a goal's or a
/// category's mark in its [hue] (the glass of its small solid, its hairline,
/// the Lucide glyph in its text colour), 36 in a row, 32 on a browse card, 56 on a
/// record. [quiet] is the plain token: the tint, the tertiary text colour, no hairline,
/// its glyph 16. Read aloud as [label]; without one it is decoration beside the
/// words that name it.
///
/// ```dart
/// FrostedIconMark(Icon(FrostedGlyphs.wallet), hue: context.frostedTheme.hues.cyan, label: 'Everyday')
/// ```
class FrostedIconMark extends StatelessWidget {
  /// Creates a [FrostedIconMark].
  const FrostedIconMark(
    this.icon, {
    this.hue,
    this.size = FrostedMarkSize.regular,
    this.quiet = false,
    this.label,
    this.style,
    super.key,
  });

  /// The glyph, from the Lucide set.
  final Widget icon;

  /// The hue it is set in; null is the mark on the tint.
  final FrostedHue? hue;

  /// How large it stands.
  final FrostedMarkSize size;

  /// The plain token: the tint, the tertiary text colour, no hairline.
  final bool quiet;

  /// What a screen reader says; null leaves it out as decoration.
  final String? label;

  /// This part's style, over the theme's `components.mark`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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

/// A date as a block (date-block): the month over the day on a 40 by 44 round
/// of the tint, as a bill's row leads. [soon] with its [hue] is a bill due
/// within days: the hue's small solid, its hairline, its text colour for both lines
/// (the month at 0.75). Read aloud as the date.
///
/// ```dart
/// FrostedDateBlock(DateTime(2026, 11, 1))
/// ```
///
/// ```dart
/// FrostedDateBlock(DateTime(2026, 11, 1), soon: true, hue: context.frostedTheme.hues.periwinkle)
/// ```
class FrostedDateBlock extends StatelessWidget {
  /// Creates a [FrostedDateBlock].
  const FrostedDateBlock(
    this.date, {
    this.soon = false,
    this.hue,
    this.style,
    super.key,
  });

  /// The day it shows.
  final DateTime date;

  /// Whether the date is close: the block takes its hue.
  final bool soon;

  /// The hue of what is due; read only when [soon].
  final FrostedHue? hue;

  /// This part's style, over the theme's `components.mark`: its own surface's
  /// fill, edge or side, outline, shadows, depth and space
  /// ([FrostedStyled.isSurface]), its size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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

/// What a [FrostedTag] stands on.
enum FrostedTagVariant {
  /// The tint (or its tone's tint) on the page.
  wash,

  /// The card's pill: glass with a light ring inside its hairline
  /// (the theme's sheens: white glass on the day's pearl, a dark glass on
  /// the night's smoked one).
  glass,
}

/// A small statement (tag): a 24 pill of words in the text surface, 10 in,
/// with an optional glyph before them; the tint in the secondary text colour by
/// default, or its [tone]'s tint and text colour (money in's green, over budget's
/// red, the warning's amber, a frozen card's cold). [figure] sets figures
/// after the text at 14 in the display style ("13 results"), [lead]
/// figures before them ("+$73.42 interest in October", or with [figure]
/// round a dot: "$1,259.82 · 0.53%"), 4 apart.
/// It states; it does not act. Read aloud as its text.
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
  /// Creates a [FrostedTag].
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

  /// The tag's words.
  final Widget label;

  /// A glyph before the text; null for none.
  final Widget? icon;

  /// Its tone (info, success, warning, danger).
  final FrostedTone tone;

  /// Its surface.
  final FrostedTagVariant variant;

  /// Figures after the text, in the display style at 14.
  final String? figure;

  /// Figures before the text, in the display style at 14.
  final String? lead;

  /// This part's style, over the theme's `components.tag`: its own surface's fill,
  /// edge or side, outline, shadows, depth and space ([FrostedStyled.isSurface]), its
  /// size, and its text and glyphs.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and
  /// `shadows`.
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
          radius: BorderRadius.circular(height / 2),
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

/// A swatch of a hue: an 8 round of its two stops at 135 degrees, before a
/// legend's name; [part] is the quiet share of a split: the hue's small solid
/// in its hairline. Decoration.
///
/// ```dart
/// FrostedSwatch(context.frostedTheme.hues.orchid)
/// ```
class FrostedSwatch extends StatelessWidget {
  /// Creates a [FrostedSwatch].
  const FrostedSwatch(
    this.hue, {
    this.size = FrostedChromeMetrics.swatch,
    this.part = false,
    this.style,
    super.key,
  });

  /// The swatch's hue.
  final FrostedHue hue;

  /// How wide it is.
  final double size;

  /// The quiet share: the small solid in its hairline instead of the stops.
  final bool part;

  /// This part's style, over the theme's `components.mark`: a plate
  /// round the part, its text and glyphs ([FrostedStyled]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`.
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

/// A completion check: a 24 round opening in the glass, ringed by the
/// theme's control edge, with a tick printed in the text colour once it
/// is done (a dash when [value] is null, the mixed state of a check over
/// several) and a little more frost in the opening. With [onChanged] a
/// press, Enter or Space flips it; without, it is a mark that only reports.
/// [semanticLabel] is what a screen reader calls it; [error] prints the mark in the
/// over text colour (a "!" in an empty check) and says so, the ring kept neutral.
///
/// ```dart
/// FrostedCheckbox(value: kept, semanticLabel: 'Walk 5,000 steps', onChanged: (v) => setState(() => kept = v!))
/// ```
class FrostedCheckbox extends StatelessWidget {
  /// Creates a [FrostedCheckbox].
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

  /// Whether the thing is done; null is the mixed state, for a check that
  /// stands over several.
  final bool? value;

  /// What a press does with the new state; null disables the check (drawn
  /// off and announced disabled), as Flutter's `Checkbox`.
  /// It reports true from the mixed state, and with [tristate] it goes
  /// round false, true, null.
  final ValueChanged<bool?>? onChanged;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// What the thing is, for a screen reader.
  final String semanticLabel;

  /// Whether what it stands for is wrong as it is (a term not agreed to):
  /// its mark is printed in the over text colour, and a screen reader hears it.
  final bool error;

  /// Whether a press may leave it mixed, as `Checkbox(tristate:)` does.
  final bool tristate;

  /// This check's own style, over `FrostedThemeData.components.checkbox`:
  /// its fill (in place of the ink act; selected while done), the tick's
  /// colour and size (foreground, icon size), the ring's colour or whole
  /// side at rest, its shape, each per state, the bead's size (fixedSize,
  /// else the look's 24 square within minimumSize and maximumSize; the tick
  /// grows with it) and the "!" of a wrong empty one (textStyle). Its tap
  /// target stays at least 40 square however small the bead. `padding`
  /// doesn't apply: the bead holds only its mark, centred.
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
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`,
  /// `iconSize`, `depth` and `shadows`.
  final FrostedStyle? style;

  bool? get _next => switch (value) {
    false => true,
    true => tristate ? null : false,
    null => tristate ? false : true,
  };

  /// The opening's frost: a little more when checked, none under a finger
  /// on a checked one, the strong hairline's text colour under a finger on an empty
  /// one.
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
    // edge, its rim the lit hairline by day and the night glass's rim by
    // night, never a dark line; wrong or not, the rim stays neutral.
    // Checked, the bead takes a little more frost and the check is printed
    // in the words' ink; a wrong one prints its mark in the over ink, an
    // empty one a "!". The keyboard's focus lights the bead's rim, and by
    // day it rises (FrostedGlass, under the check's FrostedCleared).
    final mark = s.foreground ?? (wrong ? t.colorScheme.over : null);
    // By day a checked one holds its value in ink: an ink disc (the main
    // act's fill, without its lift) with the tick in the act's light word,
    // easing in over the glass. A wrong one keeps its glass and its over
    // ink; by night the glass reads as it is; an app's fill is its own.
    final inked = on && !t.isDark && fill == null && !wrong;
    final tick = mark ?? (inked ? t.colorScheme.onButton : null);
    // Under a finger an empty check takes the strong hairline's ink, and a
    // checked one loses its frost: the press shows on both.
    Widget disc(bool down) => SizedBox.fromSize(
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
            // The ink reaches the bead's edge, under its lit rim.
            if (fill == null && !t.isDark)
              Positioned.fill(
                left: -FrostedChromeMetrics.outline,
                top: -FrostedChromeMetrics.outline,
                right: -FrostedChromeMetrics.outline,
                bottom: -FrostedChromeMetrics.outline,
                child: FrostedFade(
                  opacity: inked ? 1 : 0,
                  child: FrostedGlass(
                    material: FrostedMaterial.paint,
                    radius: BorderRadius.circular(round),
                    shape: cut,
                    gradients: [t.colorScheme.buttonFill],
                    sheen: t.colorScheme.buttonSheen,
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
          label: semanticLabel,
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

                  // The bead is read by its box: by day its lit top lip is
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
                          child: disc(FrostedPressArea.isDown(context)),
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

/// [hue] (an app's) as a mark straight on the page wears it: the page's
/// appearance's over a backdrop that takes another text colour (FrostedPageForeground).
FrostedHue? _pageHue(BuildContext context, FrostedHue? hue) =>
    hue == null ? null : FrostedPageForegroundScope.hueOf(context, hue);
