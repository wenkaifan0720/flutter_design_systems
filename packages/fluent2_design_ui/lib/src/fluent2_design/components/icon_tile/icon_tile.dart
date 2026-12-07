import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/well.dart';
import '../../theme.dart';
import '../avatar/avatar.dart';
import '../../styled.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';

/// The hue an icon tile or a category wears: the [brand], [neutral], or
/// one of Fluent's thirty named hues (the colourful avatar's), each its
/// `palette<Name>Background2` fill under its `palette<Name>Foreground2`
/// glyph, a pair that reads in light and dark. The brand is
/// `brandBackground2` under `brandForeground2`; neutral Fluent's grey
/// (laid over the background it stands on) under `neutralForeground3`.
enum Fluent2Hue {
  /// The brand colour.
  brand,

  /// The neutral grey.
  neutral,

  /// Fluent's shared `darkRed`.
  darkRed,

  /// Fluent's shared `cranberry`.
  cranberry,

  /// Fluent's shared `red`.
  red,

  /// Fluent's shared `pumpkin`.
  pumpkin,

  /// Fluent's shared `peach`.
  peach,

  /// Fluent's shared `marigold`.
  marigold,

  /// Fluent's shared `gold`.
  gold,

  /// Fluent's shared `brass`.
  brass,

  /// Fluent's shared `brown`.
  brown,

  /// Fluent's shared `forest`.
  forest,

  /// Fluent's shared `seafoam`.
  seafoam,

  /// Fluent's shared `darkGreen`.
  darkGreen,

  /// Fluent's shared `lightTeal`.
  lightTeal,

  /// Fluent's shared `teal`.
  teal,

  /// Fluent's shared `steel`.
  steel,

  /// Fluent's shared `blue`.
  blue,

  /// Fluent's shared `royalBlue`.
  royalBlue,

  /// Fluent's shared `cornflower`.
  cornflower,

  /// Fluent's shared `navy`.
  navy,

  /// Fluent's shared `lavender`.
  lavender,

  /// Fluent's shared `purple`.
  purple,

  /// Fluent's shared `grape`.
  grape,

  /// Fluent's shared `lilac`.
  lilac,

  /// Fluent's shared `pink`.
  pink,

  /// Fluent's shared `magenta`.
  magenta,

  /// Fluent's shared `plum`.
  plum,

  /// Fluent's shared `beige`.
  beige,

  /// Fluent's shared `mink`.
  mink,

  /// Fluent's shared `platinum`.
  platinum,

  /// Fluent's shared `anchor`.
  anchor;

  /// This hue's fill and text colour in [t].
  (Color fill, Color ink) of(Fluent2ThemeData t) {
    final s = t.sharedColors;
    return switch (this) {
      // The brand tint a shade deeper where the page would swallow it.
      brand => (fluent2BrandWell(t), t.colors.brandForeground2),
      // Fluent's grey laid over the ground, so a neutral tile shows on the
      // tinted page as on a card.
      neutral => (fluent2Well(t), t.colors.neutralForeground3),
      darkRed => (s.paletteDarkRedBackground2, s.paletteDarkRedForeground2),
      cranberry => (
        s.paletteCranberryBackground2,
        s.paletteCranberryForeground2,
      ),
      red => (s.paletteRedBackground2, s.paletteRedForeground2),
      pumpkin => (s.palettePumpkinBackground2, s.palettePumpkinForeground2),
      peach => (s.palettePeachBackground2, s.palettePeachForeground2),
      marigold => (s.paletteMarigoldBackground2, s.paletteMarigoldForeground2),
      gold => (s.paletteGoldBackground2, s.paletteGoldForeground2),
      brass => (s.paletteBrassBackground2, s.paletteBrassForeground2),
      brown => (s.paletteBrownBackground2, s.paletteBrownForeground2),
      forest => (s.paletteForestBackground2, s.paletteForestForeground2),
      seafoam => (s.paletteSeafoamBackground2, s.paletteSeafoamForeground2),
      darkGreen => (
        s.paletteDarkGreenBackground2,
        s.paletteDarkGreenForeground2,
      ),
      lightTeal => (
        s.paletteLightTealBackground2,
        s.paletteLightTealForeground2,
      ),
      teal => (s.paletteTealBackground2, s.paletteTealForeground2),
      steel => (s.paletteSteelBackground2, s.paletteSteelForeground2),
      blue => (s.paletteBlueBackground2, s.paletteBlueForeground2),
      royalBlue => (
        s.paletteRoyalBlueBackground2,
        s.paletteRoyalBlueForeground2,
      ),
      cornflower => (
        s.paletteCornflowerBackground2,
        s.paletteCornflowerForeground2,
      ),
      navy => (s.paletteNavyBackground2, s.paletteNavyForeground2),
      lavender => (s.paletteLavenderBackground2, s.paletteLavenderForeground2),
      purple => (s.palettePurpleBackground2, s.palettePurpleForeground2),
      grape => (s.paletteGrapeBackground2, s.paletteGrapeForeground2),
      lilac => (s.paletteLilacBackground2, s.paletteLilacForeground2),
      pink => (s.palettePinkBackground2, s.palettePinkForeground2),
      magenta => (s.paletteMagentaBackground2, s.paletteMagentaForeground2),
      plum => (s.palettePlumBackground2, s.palettePlumForeground2),
      beige => (s.paletteBeigeBackground2, s.paletteBeigeForeground2),
      mink => (s.paletteMinkBackground2, s.paletteMinkForeground2),
      platinum => (s.palettePlatinumBackground2, s.palettePlatinumForeground2),
      anchor => (s.paletteAnchorBackground2, s.paletteAnchorForeground2),
    };
  }
}

/// A glyph on a square of one of Fluent's named hues, the icon tile set
/// at the start of a list row or a card to say what
/// kind of thing it is (a folder, a meeting, a plan): [icon] in the
/// [hue]'s text colour on its fill, [size] across (24 to 48; 40 by default) with
/// the square avatar's corners and the glyph a step smaller (16 at 24 and
/// 28, 20 at 32 and 36, 24 at 40 and 44, 28 at 48). Derived: Fluent has no
/// icon tile; it is the square avatar with a glyph. Read as an image named
/// [semanticLabel]; with no label it is silent, its row saying what it is.
///
/// ```dart
/// Fluent2IconTile(Fluent2Icon(Fluent2Icons.folder), hue: Fluent2Hue.cornflower, semanticLabel: 'Folder')
/// ```
class Fluent2IconTile extends StatelessWidget {
  /// A tile showing [icon] on [hue]'s tint.
  const Fluent2IconTile(
    this.icon, {
    this.hue = Fluent2Hue.brand,
    this.size = 40,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The glyph on the tile.
  final Widget icon;

  /// The tile's colour.
  final Fluent2Hue hue;

  /// Its side, 24 to 48.
  final double size;

  /// What a screen reader hears; null is silent.
  final String? semanticLabel;

  /// The glyph at a tile's [size].
  static double glyphOf(double size) => size >= 48
      ? 28
      : size >= 40
      ? 24
      : size >= 32
      ? 20
      : 16;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.iconTile]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.iconTile],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final (fill, ink) = hue.of(t);
    final tile = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(
          Fluent2Avatar.squareRadius(size, context.fluent2Theme),
        ),
      ),
      child: fluent2IconSlot(icon, size: glyphOf(size), color: ink),
    );
    final name = semanticLabel;
    if (name == null) return ExcludeSemantics(child: tile);
    return Semantics(
      label: name,
      image: true,
      excludeSemantics: true,
      child: tile,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('icon', icon))
      ..add(
        EnumProperty<Fluent2Hue>('hue', hue, defaultValue: Fluent2Hue.brand),
      )
      ..add(DoubleProperty('size', size, defaultValue: 40))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A day set as a block, the date an agenda's rows and event cards lead
/// with: the short weekday over the day's number in title3 over the short
/// month, in caption1, on Fluent's grey with 4 corners; [emphasis]
/// (today, the day picked) wears the brand's tint (`brandBackground2`
/// under `brandForeground2`). [compact] drops the weekday. Derived:
/// composed from Fluent's type ramp and tints. Its names, figures and the
/// whole date it is read as are the app's (ui_core's localizations, as
/// Material's date header reads MaterialLocalizations): "Mo 3 Nov", read
/// "Monday, 3 November 2026", in English; Arabic names and digits in Arabic.
///
/// ```dart
/// Fluent2DateBlock(date: DateTime(2026, 11, 3), emphasis: true)
/// ```
class Fluent2DateBlock extends StatelessWidget {
  /// A block showing [date]'s month and day.
  const Fluent2DateBlock({
    required this.date,
    this.emphasis = false,
    this.compact = false,
    this.style,
    super.key,
  });

  /// The date shown.
  final DateTime date;

  /// Wear the brand's tint.
  final bool emphasis;

  /// Leave the weekday out.
  final bool compact;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.calendar]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.calendar],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final fill = emphasis ? fluent2BrandWell(t) : fluent2Well(t);
    final ink = emphasis ? t.colors.brandForeground2 : t.textSecondary;
    final figure = emphasis ? t.colors.brandForeground2 : t.textPrimary;
    // The reader's names and digits: Arabic ones in Arabic.
    final names = RawWidgetsLocalizations.of(context);
    return Semantics(
      label: names.formatFullDate(date),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: 48),
        padding: EdgeInsets.symmetric(
          horizontal: t.spacing.s,
          vertical: t.spacing.xs,
        ),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(t.radiusMedium),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!compact)
              Text(
                names.formatShortWeekday(date.weekday),
                maxLines: 1,
                style: t.caption1.c(ink),
              ),
            Text(
              names.formatDecimal(date.day),
              maxLines: 1,
              style: t.title3.figuresIn(t).c(figure),
            ),
            Text(
              names.formatShortMonth(date),
              maxLines: 1,
              style: t.caption1.c(ink),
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
      ..add(DiagnosticsProperty<DateTime>('date', date))
      ..add(FlagProperty('emphasis', value: emphasis, ifTrue: 'emphasis'))
      ..add(FlagProperty('compact', value: compact, ifTrue: 'compact'));
  }
}
