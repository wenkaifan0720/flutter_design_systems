import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show MaterialLocalizations;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../localizations.dart';
import '../../parts/key_focus.dart';
import '../../parts/well.dart';
import '../../theme.dart';
import '../../styled.dart';

/// The text colour a rating's stars wear: Fluent's `neutral` (the first text colour),
/// `brand`, or `marigold` (a review's gold).
enum Fluent2RatingColor {
  /// Neutral stars.
  neutral,

  /// Stars in the brand colour.
  brand,

  /// Fluent's marigold stars.
  marigold,
}

/// A rating's star size: 12, 16, 20 or 28.
enum Fluent2RatingSize {
  /// The small size.
  small,

  /// The medium size.
  medium,

  /// The large size.
  large,

  /// The extra-large size.
  extraLarge,
}

double _starOf(Fluent2RatingSize size) => switch (size) {
  Fluent2RatingSize.small => 12,
  Fluent2RatingSize.medium => 16,
  Fluent2RatingSize.large => 20,
  Fluent2RatingSize.extraLarge => 28,
};

/// The colours of one rating: the chosen stars', the others' (outline or
/// filled appearance), and the edge a light marigold star wears where its
/// gold reads faintly on the surface.
class _Inks {
  const _Inks(this.selected, this.unselected, this.edge);

  final Color selected;
  final Color unselected;
  final Color? edge;

  static _Inks of(
    Fluent2ThemeData t,
    Fluent2RatingColor color, {
    required bool filled,
    required bool enabled,
  }) {
    final c = t.colors;
    if (!enabled) {
      return _Inks(
        c.neutralForegroundDisabled,
        filled ? fluent2WellDisabled(t) : c.neutralForegroundDisabled,
        null,
      );
    }
    switch (color) {
      case Fluent2RatingColor.neutral:
        // The unfilled stars are the measure's rail, as a progress bar's
        // track (Fluent's neutralBackground6; on a tinted ground its grey
        // laid over the ground, so they show there as on a card).
        return _Inks(
          c.neutralForeground1,
          filled ? fluent2Rail(t) : c.neutralForeground1,
          null,
        );
      case Fluent2RatingColor.brand:
        return _Inks(
          c.brandForeground1,
          // Fluent's brand tint (brandBackground2); on a tinted ground it is
          // the page's own colour, so the unfilled stars stand on the grey
          // rail instead.
          filled
              ? (fluent2OnTintedBackground(t)
                    ? fluent2Rail(t)
                    : c.brandBackground2)
              : c.brandForeground1,
          null,
        );
      case Fluent2RatingColor.marigold:
        final gold = t.sharedColors.paletteMarigoldBorderActive;
        // Light marigold fades into a light page: by day the stars take
        // marigold's deeper ink as an edge; by night none.
        final edge = t.isDark
            ? null
            : t.sharedColors.paletteMarigoldForeground2;
        // Unfilled, Fluent's marigold tint (on a tinted ground the rail).
        final unfilled = fluent2OnTintedBackground(t)
            ? fluent2Rail(t)
            : t.sharedColors.paletteMarigoldBackground2;
        return _Inks(gold, filled ? unfilled : (edge ?? gold), edge);
    }
  }
}

/// One star: the unselected glyph, the selected one over it (its start
/// half only when [fill] is a half), the light-marigold edge over both.
class _Star extends StatelessWidget {
  const _Star({
    required this.size,
    required this.fill,
    required this.inks,
    required this.filled,
  });

  final double size;
  final double fill;
  final _Inks inks;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final edge = inks.edge;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          Icon(
            filled ? Fluent2Icons.starFilled : Fluent2Icons.star,
            size: size,
            color: inks.unselected,
          ),
          if (fill > 0)
            ClipRect(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: fill >= 1 ? 1 : 0.5,
                child: Icon(
                  Fluent2Icons.starFilled,
                  size: size,
                  color: inks.selected,
                ),
              ),
            ),
          if (edge != null && fill > 0)
            Icon(Fluent2Icons.star, size: size, color: edge),
        ],
      ),
    );
  }
}

String _figure(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

/// Fluent 2's Rating: a row of [max] stars (28 by default, Fluent's
/// extra-large; 12, 16 and 20 too) to give a score: the chosen stars
/// filled in the [color]'s text colour, the rest outlined in it; with
/// [allowHalf] a star's start half chooses the half step. The pointer
/// previews the score it passes over, a press or a drag across the row
/// sets it (a step played at each star); arrows step it (mirrored right to
/// left), End fills it, Home or 0 clears it, a digit sets that many. Null
/// [onChanged] draws it disabled. Read as a slider named [semanticLabel] saying
/// "3 of 5". It is ui_core's `RawRating` drawn in Fluent's stars.
///
/// ```dart
/// Fluent2Rating(semanticLabel: 'Rate this meeting', value: score, onChanged: (v) => setState(() => score = v))
/// ```
class Fluent2Rating extends StatelessWidget {
  /// A rating the user sets, [value] of [max] stars.
  const Fluent2Rating({
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
    this.max = 5,
    this.allowHalf = false,
    this.color = Fluent2RatingColor.neutral,
    this.size = Fluent2RatingSize.extraLarge,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(max > 0, 'a rating out of at least one star'),
       assert(value >= 0 && value <= max, 'a rating between none and max');

  /// The score, 0 (none chosen) to [max].
  final double value;

  /// Called with the rating the user picks; null puts it out of use.
  final ValueChanged<double>? onChanged;

  /// What a screen reader calls the rating.
  final String semanticLabel;

  /// How many stars it has.
  final int max;

  /// Whether half stars can be picked.
  final bool allowHalf;

  /// Fluent's `color`: the stars' colour.
  final Fluent2RatingColor color;

  /// Fluent's `size`: how large it is drawn.
  final Fluent2RatingSize size;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.rating]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.rating],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final change = onChanged;
    final inks = _Inks.of(t, color, filled: false, enabled: change != null);
    final star = _starOf(size);
    final say = Fluent2Localizations.of(context);
    // The focus the stars report, for the ring round the row.
    var focused = false;
    final rating = RawRating(
      value: value,
      onChanged: change == null
          ? null
          : (v) {
              if (v != value) change(v);
            },
      itemCount: max,
      allowHalf: allowHalf,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      semanticFormatterCallback: (v) => say.ratingValue(_figure(v), max),
      itemBuilder: (context, item) {
        focused = item.states.contains(WidgetState.focused);
        return _Star(size: star, fill: item.fill, inks: inks, filled: false);
      },
      layoutBuilder: (context, stars) => Fluent2KeyRing(
        focused: focused,
        radius: t.radiusMedium,
        child: SizedBox(
          width: star * max,
          height: star,
          child: Row(children: stars),
        ),
      ),
    );
    // Its own width even where the row is tight, so a press past the last
    // star chooses nothing; on the start keyline by its drawn face, the
    // target growing toward the end.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: RawTapTargetPadding(
        minSize: Fluent2Layout.minTapTargetOf(context),
        alignment: AlignmentDirectional.centerStart,
        child: rating,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double>?>.has('onChanged', onChanged),
      )
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(IntProperty('max', max, defaultValue: 5))
      ..add(FlagProperty('allowHalf', value: allowHalf, ifTrue: 'allowHalf'))
      ..add(
        EnumProperty<Fluent2RatingColor>(
          'color',
          color,
          defaultValue: Fluent2RatingColor.neutral,
        ),
      )
      ..add(
        EnumProperty<Fluent2RatingSize>(
          'size',
          size,
          defaultValue: Fluent2RatingSize.extraLarge,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// Fluent 2's RatingDisplay: a score shown, not given: [max] stars (16
/// by default) with the score's filled in the [color]'s text colour over the
/// others filled in Fluent's grey (on a tinted background laid over it, so
/// they show there as on a card), rounded to the half; then the
/// [value] in caption1 strong and the [count] after a middle dot ("4.5
/// · 1,160"), body1 at large and body2 at extra-large. [compact] draws
/// one filled star and the text. Read as one image: "Rated 4.5 out of
/// 5, 1,160 ratings".
///
/// ```dart
/// Fluent2RatingDisplay(value: 4.5, count: 1160, color: Fluent2RatingColor.marigold)
/// ```
class Fluent2RatingDisplay extends StatelessWidget {
  /// A read-only rating: [value] of [max] stars.
  const Fluent2RatingDisplay({
    required this.value,
    this.count,
    this.max = 5,
    this.color = Fluent2RatingColor.neutral,
    this.size = Fluent2RatingSize.medium,
    this.compact = false,
    this.showValue = true,
    this.style,
    super.key,
  }) : assert(max > 0, 'a rating out of at least one star'),
       assert(value >= 0 && value <= max, 'a rating between none and max'),
       assert(
         count == null || count >= 0,
         'a count of ratings is never negative',
       );

  /// The rating shown.
  final double value;

  /// How many scores the [value] is made of.
  final int? count;

  /// How many stars it has.
  final int max;

  /// Fluent's `color`: the stars' colour.
  final Fluent2RatingColor color;

  /// Fluent's `size`: how large it is drawn.
  final Fluent2RatingSize size;

  /// One star and the text, for a row with no space.
  final bool compact;

  /// Whether the score's figure follows the stars.
  final bool showValue;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.rating]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.rating],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final c = t.colors;
    final inks = _Inks.of(t, color, filled: true, enabled: true);
    final star = _starOf(size);
    final shown = (value * 2).round() / 2;
    final (TextStyle type, double gap) = switch (size) {
      Fluent2RatingSize.small ||
      Fluent2RatingSize.medium => (t.caption1, t.spacing.xs),
      Fluent2RatingSize.large => (t.body1, t.spacing.sNudge),
      Fluent2RatingSize.extraLarge => (t.body2, t.spacing.s),
    };
    final n = count;
    final counted = n == null
        ? null
        : MaterialLocalizations.of(context).formatDecimal(n);
    final words = <String>[if (showValue || compact) _figure(value), ?counted];
    final say = Fluent2Localizations.of(context);
    return Semantics(
      container: true,
      image: true,
      label: [
        say.ratedOutOf(_figure(value), max),
        if (n != null) say.ratingsCount(n, counted!),
      ].join(', '),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (compact)
              _Star(size: star, fill: 1, inks: inks, filled: true)
            else
              for (var i = 0; i < max; i++)
                _Star(
                  size: star,
                  fill: (shown - i).clamp(0.0, 1.0),
                  inks: inks,
                  filled: true,
                ),
            if (words.isNotEmpty)
              Flexible(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(start: gap),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        if (showValue || compact)
                          TextSpan(text: _figure(value), style: type.strong),
                        if (counted != null)
                          TextSpan(
                            text: (showValue || compact)
                                ? ' · $counted'
                                : counted,
                          ),
                      ],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.c(c.neutralForeground1),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('count', count, defaultValue: null))
      ..add(IntProperty('max', max, defaultValue: 5))
      ..add(
        EnumProperty<Fluent2RatingColor>(
          'color',
          color,
          defaultValue: Fluent2RatingColor.neutral,
        ),
      )
      ..add(
        EnumProperty<Fluent2RatingSize>(
          'size',
          size,
          defaultValue: Fluent2RatingSize.medium,
        ),
      )
      ..add(FlagProperty('compact', value: compact, ifTrue: 'compact'))
      ..add(
        FlagProperty(
          'showValue',
          value: showValue,
          ifFalse: 'showValue: false',
        ),
      );
  }
}
