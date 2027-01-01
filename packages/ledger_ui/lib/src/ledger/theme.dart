import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';
import 'package:flutter/widgets.dart';

import 'book_marks.dart';
import 'density.dart';
import 'device.dart';
import 'faces.dart';
import 'fonts.dart';
import 'parts/narrow.dart';
import 'style.dart';

/// The spaces of Ledger's layouts.
abstract final class LedgerSpacing {
  /// 2: between a link and its chevron.
  static const double s2 = 2;

  /// 4: between a small icon and its text.
  static const double s4 = 4;

  /// 6: between a tab's icon and its label.
  static const double s6 = 6;

  /// 8: below a heading.
  static const double s8 = 8;

  /// 10: between a button's icon and its label.
  static const double s10 = 10;

  /// 12: between two buttons.
  static const double s12 = 12;

  /// 14: above and below the text of a row.
  static const double s14 = 14;

  /// 16: the padding of a card.
  static const double s16 = 16;

  /// 20: above the buttons of a sheet.
  static const double s20 = 20;

  /// 24: the margin at the sides of a page on a phone.
  static const double s24 = 24;

  /// 28: between the page header and the first section.
  static const double s28 = 28;

  /// 32: the padding of a dialog.
  static const double s32 = 32;

  /// 36: below the page header on a desktop.
  static const double s36 = 36;

  /// 40: below the last section on a phone.
  static const double s40 = 40;

  /// 48: between two sections on a phone.
  static const double s48 = 48;

  /// 56: between two sections, and at the sides of a page, on a desktop.
  static const double s56 = 56;

  /// 72: below the last section on a desktop.
  static const double s72 = 72;
}

/// The sizes of Ledger's icons.
abstract final class LedgerIconSize {
  /// The chevron of a section's link.
  static const double i14 = 14;

  /// The icon of a small button and of a toast.
  static const double i15 = 15;

  /// The check mark in a menu.
  static const double i16 = 16;

  /// The icon of a button and of a destination in the sidebar.
  static const double i18 = 18;

  /// An icon beside body text.
  static const double i20 = 20;

  /// The icon of a tab.
  static const double i22 = 22;
}

/// The animations of a theme: [fast], [base] and [slow].
///
/// [LedgerMotion.of] gives none when the device asks for less motion.
///
/// ```dart
/// LedgerThemeData.light().copyWith(motion: LedgerMotion.off)
/// ```
@immutable
class LedgerMotion with Diagnosticable {
  /// Ledger's animations, where no others are given.
  const LedgerMotion({
    this.fast = const RawMotion.timed(
      duration: Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
    ),
    this.base = const RawMotion.timed(
      duration: Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
    ),
    this.slow = const RawMotion.timed(
      duration: Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    ),
  });

  /// Ledger's own animations.
  static const LedgerMotion standard = LedgerMotion();

  /// No animations.
  static const LedgerMotion off = LedgerMotion(
    fast: RawMotion.none,
    base: RawMotion.none,
    slow: RawMotion.none,
  );

  /// A press, a check mark or the focus of a field.
  final RawMotion fast;

  /// A section that opens, a row, or a sheet that closes.
  final RawMotion base;

  /// A sheet that opens, a counter, or a change of theme.
  final RawMotion slow;

  /// The time of [fast].
  Duration get fastDuration => RawMotion.durationOf(fast);

  /// The time of [base].
  Duration get baseDuration => RawMotion.durationOf(base);

  /// The time of [slow].
  Duration get slowDuration => RawMotion.durationOf(slow);

  /// The curve of [fast].
  Curve get fastCurve => RawMotion.curveOf(fast);

  /// The curve of [base].
  Curve get baseCurve => RawMotion.curveOf(base);

  /// The curve of [slow].
  Curve get slowCurve => RawMotion.curveOf(slow);

  /// The animations at [context]: the theme's, or [off] when [isReduced].
  static LedgerMotion of(BuildContext context) => isReduced(context)
      ? off
      : (LedgerTheme.maybeOf(context)?.motion ?? standard);

  /// Whether animations are off at [context]: by the device's setting, or by a
  /// [RawMotionScope].
  ///
  /// Read it in `build`, not in `didChangeDependencies`: iOS doesn't call that
  /// for this setting.
  static bool isReduced(BuildContext context) =>
      rawReduceMotionOf(context) ||
      RawMotionScope.of(context) == RawMotionMode.off;

  /// A copy with the given animations replaced.
  LedgerMotion copyWith({RawMotion? fast, RawMotion? base, RawMotion? slow}) =>
      LedgerMotion(
        fast: fast ?? this.fast,
        base: base ?? this.base,
        slow: slow ?? this.slow,
      );

  /// Between [a] and [b] at [t].
  static LedgerMotion lerp(LedgerMotion a, LedgerMotion b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    RawMotion l(RawMotion x, RawMotion y) =>
        RawMotion.lerp(x, y, t) ?? (t < .5 ? x : y);
    return LedgerMotion(
      fast: l(a.fast, b.fast),
      base: l(a.base, b.base),
      slow: l(a.slow, b.slow),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LedgerMotion &&
          other.fast == fast &&
          other.base == base &&
          other.slow == slow;

  @override
  int get hashCode => Object.hash(fast, base, slow);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawMotion>('fast', fast))
      ..add(DiagnosticsProperty<RawMotion>('base', base))
      ..add(DiagnosticsProperty<RawMotion>('slow', slow));
  }
}

/// The padding of a page.
abstract final class LedgerInsets {
  /// A page with a tab bar, on a phone.
  static const EdgeInsets screen = EdgeInsets.fromLTRB(
    LedgerSpacing.s24,
    0,
    LedgerSpacing.s24,
    LedgerSpacing.s40,
  );

  /// A page without a tab bar, on a phone.
  static const EdgeInsets screenPushed = EdgeInsets.fromLTRB(
    LedgerSpacing.s24,
    0,
    LedgerSpacing.s24,
    LedgerSpacing.s48,
  );

  /// A page on a desktop.
  static const EdgeInsets screenWide = EdgeInsets.fromLTRB(
    LedgerSpacing.s56,
    LedgerSpacing.s40,
    LedgerSpacing.s56,
    LedgerSpacing.s72,
  );
}

/// The widths at which Ledger's layout changes, and the greatest widths of its
/// content.
abstract final class LedgerLayout {
  /// The width from which the desktop layout is used: a sidebar in place of the
  /// tab bar, and dialogs in place of bottom sheets.
  static const double wide = 1024;

  /// The thickness of a thin line.
  static const double hairline = 1;

  /// The width from which a button or a stepper no longer fills the page.
  static const double measuredFrom = 600;

  /// The greatest width of a button or a stepper from [measuredFrom].
  ///
  /// The fields of a form follow [formMeasure].
  static const double fieldMeasure = 320;

  /// The greatest width of a form.
  static const double formMeasure = 640;

  /// [form], at most [formMeasure] wide.
  static Widget formColumn(Widget form) => Align(
    alignment: AlignmentDirectional.topStart,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: formMeasure),
      child: form,
    ),
  );

  /// The greatest width of a bottom sheet.
  static const double sheetMeasure = 640;

  /// [field], at most [fieldMeasure] wide from [measuredFrom].
  static Widget measured(BuildContext context, Widget field) =>
      MediaQuery.widthOf(context) < measuredFrom
      ? field
      : Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: fieldMeasure),
            child: field,
          ),
        );

  /// Whether a button is as wide as its content here: from [measuredFrom], and
  /// not in a sheet, a dialog or a [LedgerNarrowScope].
  static bool keepsMeasure(BuildContext context) =>
      MediaQuery.widthOf(context) >= measuredFrom &&
      !LedgerNarrowScope.isIn(context) &&
      !LedgerCardActsScope.isIn(context);

  /// [control], at most [most] wide where [keepsMeasure] is true.
  static Widget atMeasure(
    BuildContext context,
    Widget control, {
    double most = fieldMeasure,
  }) => keepsMeasure(context)
      ? Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: most),
            child: control,
          ),
        )
      : control;

  /// Whether the desktop layout is used at [context].
  static bool isWide(BuildContext context) =>
      MediaQuery.widthOf(context) >= wide && !LedgerNarrowScope.isIn(context);

  /// The margin at the sides of a page.
  static double gutter(BuildContext context) =>
      isWide(context) ? LedgerSpacing.s56 : LedgerSpacing.s24;
}

/// What an amount means, which sets its colour.
///
/// The colours are in the theme: [LedgerThemeData.moneyIn],
/// [LedgerThemeData.over] and [LedgerThemeData.move]. Keep [moneyIn] the accent
/// colour and [over] red, or an amount is misread.
enum LedgerTone {
  /// Any other amount, in the colour of the text.
  plain,

  /// Money received, in green.
  moneyIn,

  /// Over a limit, in red. For nothing else.
  over,

  /// Money moved between one's own accounts, in grey.
  move,
}

/// The theme of a Ledger app: its colours, text styles, shadows, shapes and
/// component styles.
@immutable
final class LedgerThemeData with Diagnosticable {
  /// A theme with every colour and text style given.
  ///
  /// [LedgerThemeData.light], [LedgerThemeData.dark] and [LedgerThemeData.from]
  /// are shorter.
  LedgerThemeData({
    required this.id,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceInverse,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textInverse,
    required this.accent,
    required this.onAccent,
    required this.accentSubtle,
    required this.success,
    required this.onSuccess,
    required this.successSubtle,
    required this.warning,
    required this.warningSubtle,
    required this.danger,
    required this.onDanger,
    required this.dangerSubtle,
    required this.overlay,
    required this.accentText,
    required this.hairline,
    required this.textFaint,
    required this.headRule,
    required this.accentRule,
    required this.moneyIn,
    required this.moneyInCents,
    required this.over,
    required this.overCents,
    required this.move,
    required this.moveCents,
    required this.pace,
    required this.seal,
    required this.sealOver,
    required this.sealColor,
    required this.hatchColor,
    required this.hatchGreen,
    required this.hatchPale,
    required this.topBarFill,
    required this.tabBarFill,
    required this.sideBarFill,
    required this.selectedFill,
    required this.selectedRing,
    required this.discRing,
    required this.dotRing,
    required this.avatar,
    required this.onAvatar,
    required this.toast,
    required this.onToast,
    required this.onToastAction,
    required this.toastRing,
    required this.menuSelected,
    required this.paperShadow,
    required this.sheetShadow,
    required this.dialogShadow,
    required this.menuShadow,
    required this.toastShadow,
    required this.primaryShadow,
    required this.discShadow,
    required this.figure,
    required this.figureMedium,
    required this.figureSmall,
    required this.title,
    required this.barTitle,
    required this.sheetTitle,
    required this.wordmark,
    required this.body,
    required this.rowTitle,
    required this.bodySmall,
    required this.label,
    required this.meta,
    required this.amount,
    required this.tab,
    required this.button,
    required this.buttonSmall,
    required this.navLink,
    required this.link,
    required this.pill,
    required this.tag,
    required this.toastText,
    required this.toastAction,
    required this.monogram,
    required this.initials,
    required this.footnote,
    required this.search,
    RawShapeScheme? shapeScheme,
    this._density = LedgerDensity.standard,
    this.device,
    this.components = const LedgerComponentThemes(),
    this.typeface = LedgerTypeface.standard,
    this.glyphs = RawGlyphs.empty,
    this.motion = LedgerMotion.standard,
    this.marks = LedgerMarks.bankBook,
    this.extensions = RawThemeExtensions.empty,
  }) : shapeScheme = shapeScheme ?? defaultShapeScheme;

  /// The name of its palette: `quire` for Ledger's own, `custom` for one from
  /// [LedgerThemeData.from].
  final String id;

  /// Whether it is a light or a dark theme.
  final Brightness brightness;

  // ---- the shared roles ---------------------------------------------------

  /// The background of a page.
  final Color background;

  /// The background of a card, a sheet, a menu and a field.
  final Color surface;

  /// The background of the sidebar and of a pill.
  final Color surfaceAlt;

  /// The background of a [LedgerButton.ink]: dark in a light theme, light in a
  /// dark one.
  final Color surfaceInverse;

  /// The border of a field and of a small icon button.
  final Color border;

  /// A border that must be seen well, as of a button, a checkbox or a radio
  /// button.
  final Color borderStrong;

  /// Most text.
  final Color textPrimary;

  /// Less important text.
  final Color textSecondary;

  /// The least important text, such as a date below a name.
  final Color textTertiary;

  /// Text on [surfaceInverse].
  final Color textInverse;

  /// The main colour: the main button and what is selected.
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;

  /// A light shade of [accent], for a background.
  final Color accentSubtle;

  /// Something that went well, and money received.
  final Color success;

  /// Text on [success], for your own. No component uses it.
  final Color onSuccess;

  /// A light shade of [success], for a background.
  final Color successSubtle;

  /// Something to look at. It is grey in Ledger's own themes, not yellow.
  final Color warning;

  /// A background for [warning], for your own. No component uses it.
  final Color warningSubtle;

  /// An error, or an amount over its limit.
  final Color danger;

  /// Text on [danger].
  final Color onDanger;

  /// A light shade of [danger], for a background.
  final Color dangerSubtle;

  /// What darkens the page behind a sheet or a dialog.
  final Color overlay;

  /// Text in the [accent] colour, such as a link.
  final Color accentText;

  // ---- Ledger's own roles --------------------------------------------------

  /// The line between two rows.
  final Color hairline;

  /// The dots between a name and its value, and quiet chevrons. Too faint for
  /// text.
  final Color textFaint;

  /// The dark line above a section's heading and above a total.
  final Color headRule;

  /// A light green line, as in the margin of a page.
  final Color accentRule;

  /// An amount received ([LedgerTone.moneyIn]). Keep it the same colour as
  /// [accent].
  final Color moneyIn;

  /// The cents of an amount received.
  final Color moneyInCents;

  /// An amount over its limit ([LedgerTone.over]).
  final Color over;

  /// The cents of an amount over its limit.
  final Color overCents;

  /// An amount moved between one's own accounts ([LedgerTone.move]).
  final Color move;

  /// The cents of an amount moved between one's own accounts.
  final Color moveCents;

  /// The line on a chart that shows an even spending.
  final Color pace;

  /// A [LedgerSeal] that says something is in order.
  final Color seal;

  /// A [LedgerSeal] that says a limit is passed.
  final Color sealOver;

  /// A [LedgerSeal] that says nothing special, as on an empty page.
  final Color sealColor;

  /// The dark pattern of a chart.
  final Color hatchColor;

  /// A green pattern for a chart. No component uses it.
  @Deprecated(
    'No chart uses it. This has no effect. '
    'This was deprecated in ledger_ui 5.10.0 and goes in 6.0.',
  )
  final Color hatchGreen;

  /// The light pattern of a chart.
  final Color hatchPale;

  /// The background of the app bar on a phone.
  final Color topBarFill;

  /// The background of the tab bar.
  final Color tabBarFill;

  /// The background of the sidebar.
  final Color sideBarFill;

  /// The background of the selected destination in the sidebar.
  final Color selectedFill;

  /// The border of the selected destination in the sidebar.
  final Color selectedRing;

  /// The border of the round button in the tab bar.
  final Color discRing;

  /// The border of the dot on an icon button.
  final Color dotRing;

  /// The background of an avatar.
  final Color avatar;

  /// The initials on an avatar.
  final Color onAvatar;

  /// The background of a toast.
  final Color toast;

  /// The text of a toast.
  final Color onToast;

  /// The button of a toast.
  final Color onToastAction;

  /// The circle around a toast's icon.
  final Color toastRing;

  /// The background of the selected row of a menu.
  final Color menuSelected;

  /// The shadow of a card.
  final List<BoxShadow> paperShadow;

  /// The shadow of a bottom sheet.
  final List<BoxShadow> sheetShadow;

  /// The shadow of a dialog.
  final List<BoxShadow> dialogShadow;

  /// The shadow of a menu.
  final List<BoxShadow> menuShadow;

  /// The shadow of a toast.
  final List<BoxShadow> toastShadow;

  /// The shadow of a [LedgerButton.filled]; none in Ledger's own themes.
  final List<BoxShadow> primaryShadow;

  /// The shadow of the round button in the tab bar; none in Ledger's own
  /// themes.
  final List<BoxShadow> discShadow;

  // ---- type ---------------------------------------------------------------

  /// The main amount of a page.
  final TextStyle figure;

  /// The amount of a section.
  final TextStyle figureMedium;

  /// A small amount, as in a row of facts.
  final TextStyle figureSmall;

  /// The title of a page.
  final TextStyle title;

  /// The same as [title].
  TextStyle get h1 => title;

  /// The title in the app bar of a phone.
  final TextStyle barTitle;

  /// The title of a sheet.
  final TextStyle sheetTitle;

  /// The app's name beside its logo.
  final TextStyle wordmark;

  /// Text to read.
  final TextStyle body;

  /// The title of a row.
  final TextStyle rowTitle;

  /// The second line of a row, and small text.
  final TextStyle bodySmall;

  /// The heading of a section. Write it in capitals: the style doesn't change
  /// the text.
  final TextStyle label;

  /// A date or a note in the fixed-width font. Write it in capitals: the style
  /// doesn't change the text.
  final TextStyle meta;

  /// An amount in a row.
  final TextStyle amount;

  /// The label of a tab.
  final TextStyle tab;

  /// The label of a button.
  final TextStyle button;

  /// The label of a small button.
  final TextStyle buttonSmall;

  /// The label of a destination in the sidebar.
  final TextStyle navLink;

  /// The link at the end of a section's heading. Write it in capitals: the
  /// style doesn't change the text.
  final TextStyle link;

  /// The text of a pill.
  final TextStyle pill;

  /// The text of a tag. Write it in capitals: the style doesn't change the
  /// text.
  final TextStyle tag;

  /// The text of a toast.
  final TextStyle toastText;

  /// The button of a toast.
  final TextStyle toastAction;

  /// The letters of a [LedgerMonogram].
  final TextStyle monogram;

  /// The initials on an avatar.
  final TextStyle initials;

  /// The mark of a footnote.
  final TextStyle footnote;

  /// The text of a search field.
  final TextStyle search;

  // ---- shape --------------------------------------------------------------

  /// The corners of the components.
  ///
  /// `small` is for a tooltip and a popover, `medium` for a card, a menu and a
  /// toast, `large` for a sheet and a dialog, `extraSmall` for the ends of a
  /// chart's bars. No component uses `extraLarge`. A button, a chip and a field
  /// are `full`: `fullMaxRadius` makes them less round.
  ///
  /// ```dart
  /// LedgerThemeData.light(shapeScheme: LedgerThemeData.defaultShapeScheme.copyWith(corners: LedgerThemeData.defaultShapeScheme.corners.copyWith(medium: 10)))
  /// ```
  final RawShapeScheme shapeScheme;

  /// Ledger's own corners: 3, 6, 6, 6 and 12, with round buttons.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 3,
      small: 6,
      medium: 6,
      large: 6,
      extraLarge: 12,
    ),
  );

  /// The ranges in which corners still look like paper. Nothing outside them is
  /// changed.
  static const RawShapeRanges shapeRanges = RawShapeRanges(
    extraSmall: RawBand(2, 5),
    small: RawBand(2, 10),
    medium: RawBand(2, 12),
    large: RawBand(4, 16),
    extraLarge: RawBand(8, 16),
  );

  // ---- density ------------------------------------------------------------

  /// How high buttons, fields and rows are.
  ///
  /// The constructor takes the standard height; [LedgerThemeData.light],
  /// [LedgerThemeData.dark] and [LedgerThemeData.from] take the platform's.
  LedgerDensity get density =>
      _density ?? device?.density ?? LedgerDensity.adaptivePlatformDensity;
  final LedgerDensity? _density;

  /// The device that the components are made for: [LedgerDevice.desktop] or
  /// [LedgerDevice.mobile]. When null, it is the one that the app runs on.
  final LedgerDevice? device;

  // ---- component themes ---------------------------------------------------

  /// The style of each component in the app. A component's own `style` is over
  /// it.
  final LedgerComponentThemes components;

  /// The fonts. In `copyWith` it changes the font of every text style and keeps
  /// its size.
  ///
  /// ```dart
  /// LedgerThemeData.light().copyWith(typeface: const LedgerTypeface(sans: RawTypeface(family: 'Manrope', capHeight: .72)))
  /// ```
  final LedgerTypeface typeface;

  /// Icons of your own, in place of Ledger's, by what they mean.
  ///
  /// ```dart
  /// LedgerThemeData.light().copyWith(glyphs: const RawGlyphs.icons({RawGlyph.close: IconData(0xe16a, fontFamily: 'MaterialIcons')}))
  /// ```
  final RawGlyphs glyphs;

  /// The animations.
  final LedgerMotion motion;

  /// What makes the app look like a bank book, such as the dots between a name
  /// and its value.
  ///
  /// ```dart
  /// LedgerThemeData.light().copyWith(marks: const LedgerMarks(leader: LedgerLeader.dashes))
  /// ```
  final LedgerMarks marks;

  /// Values of your own in the theme, read with [extension].
  final RawThemeExtensions extensions;

  /// The value of type [T] among [extensions]; null if there is none.
  T? extension<T>() => extensions.get<T>();

  /// The font of most text.
  static const String fontFamily = 'InterTight';

  /// The font of titles and large amounts.
  static const String serifFontFamily = 'InstrumentSerif';

  /// The font of amounts in rows, dates and notes.
  static const String monoFontFamily = 'PlexMono';

  /// Ledger's own palette, for a palette picker.
  ///
  /// ```dart
  /// LedgerPaletteSwatch(LedgerThemeData.defaultPalette)
  /// ```
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'quire',
    label: 'Quire',
    swatches: [Color(0xFF1E5A44), Color(0xFFF2EDE3)],
    darkSwatches: [Color(0xFF6FAA8C), Color(0xFF1A1815)],
  );

  /// A theme from a palette: its first colour is the accent colour, its second
  /// one the background.
  ///
  /// [defaultPalette] gives Ledger's own theme.
  ///
  /// ```dart
  /// LedgerThemeData.fromPalette(
  ///   const RawNamedPalette(
  ///     id: 'harbour',
  ///     label: 'Harbour',
  ///     swatches: [Color(0xFF1F4E86), Color(0xFFECE2C8)],
  ///     darkSwatches: [Color(0xFF6891CE), Color(0xFF0F1E33)],
  ///   ),
  ///   Brightness.light,
  /// )
  /// ```
  factory LedgerThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness,
  ) {
    if (palette == defaultPalette) {
      return brightness == Brightness.dark
          ? LedgerThemeData.dark()
          : LedgerThemeData.light();
    }
    final day = palette.swatches, night = palette.darkSwatches;
    final quire = _ledgerLight;
    return LedgerThemeData.from(
      paper: day.length > 1 ? day[1] : quire.background,
      text: quire.textPrimary,
      accent: day.first,
      brightness: brightness,
      darkAccent: night.isEmpty ? null : night.first,
      darkPaper: night.length > 1 ? night[1] : null,
    );
  }

  static final LedgerThemeData _ledgerLight = _quire(Brightness.light);
  static final LedgerThemeData _ledgerDark = _quire(Brightness.dark);

  // GENERATED-BEGIN from the fields above.

  /// A copy with the given values replaced.
  LedgerThemeData copyWith({
    String? id,
    Brightness? brightness,
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? surfaceInverse,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? textInverse,
    Color? accent,
    Color? onAccent,
    Color? accentSubtle,
    Color? success,
    Color? onSuccess,
    Color? successSubtle,
    Color? warning,
    Color? warningSubtle,
    Color? danger,
    Color? onDanger,
    Color? dangerSubtle,
    Color? overlay,
    Color? accentText,
    Color? hairline,
    Color? textFaint,
    Color? headRule,
    Color? accentRule,
    Color? moneyIn,
    Color? moneyInCents,
    Color? over,
    Color? overCents,
    Color? move,
    Color? moveCents,
    Color? pace,
    Color? seal,
    Color? sealOver,
    Color? sealColor,
    Color? hatchColor,
    @Deprecated(
      'No chart uses it. This has no effect. '
      'This was deprecated in ledger_ui 5.10.0 and goes in 6.0.',
    )
    Color? hatchGreen,
    Color? hatchPale,
    Color? topBarFill,
    Color? tabBarFill,
    Color? sideBarFill,
    Color? selectedFill,
    Color? selectedRing,
    Color? discRing,
    Color? dotRing,
    Color? avatar,
    Color? onAvatar,
    Color? toast,
    Color? onToast,
    Color? onToastAction,
    Color? toastRing,
    Color? menuSelected,
    List<BoxShadow>? paperShadow,
    List<BoxShadow>? sheetShadow,
    List<BoxShadow>? dialogShadow,
    List<BoxShadow>? menuShadow,
    List<BoxShadow>? toastShadow,
    List<BoxShadow>? primaryShadow,
    List<BoxShadow>? discShadow,
    TextStyle? figure,
    TextStyle? figureMedium,
    TextStyle? figureSmall,
    TextStyle? title,
    TextStyle? barTitle,
    TextStyle? sheetTitle,
    TextStyle? wordmark,
    TextStyle? body,
    TextStyle? rowTitle,
    TextStyle? bodySmall,
    TextStyle? label,
    TextStyle? meta,
    TextStyle? amount,
    TextStyle? tab,
    TextStyle? button,
    TextStyle? buttonSmall,
    TextStyle? navLink,
    TextStyle? link,
    TextStyle? pill,
    TextStyle? tag,
    TextStyle? toastText,
    TextStyle? toastAction,
    TextStyle? monogram,
    TextStyle? initials,
    TextStyle? footnote,
    TextStyle? search,
    RawShapeScheme? shapeScheme,
    LedgerDensity? density,
    LedgerDevice? device,
    LedgerComponentThemes? components,
    LedgerTypeface? typeface,
    RawGlyphs? glyphs,
    LedgerMotion? motion,
    LedgerMarks? marks,
    RawThemeExtensions? extensions,
  }) {
    // New faces set every style the caller doesn't give again in them.
    final faces = typeface != null && typeface != this.typeface
        ? typeface
        : null;
    TextStyle s(TextStyle? given, TextStyle own, _Slot slot) =>
        given ?? (faces == null ? own : _retyped(own, slot.face, faces));
    return LedgerThemeData(
      id: id ?? this.id,
      brightness: brightness ?? this.brightness,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      surfaceInverse: surfaceInverse ?? this.surfaceInverse,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      textInverse: textInverse ?? this.textInverse,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentSubtle: accentSubtle ?? this.accentSubtle,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successSubtle: successSubtle ?? this.successSubtle,
      warning: warning ?? this.warning,
      warningSubtle: warningSubtle ?? this.warningSubtle,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      dangerSubtle: dangerSubtle ?? this.dangerSubtle,
      overlay: overlay ?? this.overlay,
      accentText: accentText ?? this.accentText,
      hairline: hairline ?? this.hairline,
      textFaint: textFaint ?? this.textFaint,
      headRule: headRule ?? this.headRule,
      accentRule: accentRule ?? this.accentRule,
      moneyIn: moneyIn ?? this.moneyIn,
      moneyInCents: moneyInCents ?? this.moneyInCents,
      over: over ?? this.over,
      overCents: overCents ?? this.overCents,
      move: move ?? this.move,
      moveCents: moveCents ?? this.moveCents,
      pace: pace ?? this.pace,
      seal: seal ?? this.seal,
      sealOver: sealOver ?? this.sealOver,
      sealColor: sealColor ?? this.sealColor,
      hatchColor: hatchColor ?? this.hatchColor,
      hatchGreen: hatchGreen ?? this.hatchGreen,
      hatchPale: hatchPale ?? this.hatchPale,
      topBarFill: topBarFill ?? this.topBarFill,
      tabBarFill: tabBarFill ?? this.tabBarFill,
      sideBarFill: sideBarFill ?? this.sideBarFill,
      selectedFill: selectedFill ?? this.selectedFill,
      selectedRing: selectedRing ?? this.selectedRing,
      discRing: discRing ?? this.discRing,
      dotRing: dotRing ?? this.dotRing,
      avatar: avatar ?? this.avatar,
      onAvatar: onAvatar ?? this.onAvatar,
      toast: toast ?? this.toast,
      onToast: onToast ?? this.onToast,
      onToastAction: onToastAction ?? this.onToastAction,
      toastRing: toastRing ?? this.toastRing,
      menuSelected: menuSelected ?? this.menuSelected,
      paperShadow: paperShadow ?? this.paperShadow,
      sheetShadow: sheetShadow ?? this.sheetShadow,
      dialogShadow: dialogShadow ?? this.dialogShadow,
      menuShadow: menuShadow ?? this.menuShadow,
      toastShadow: toastShadow ?? this.toastShadow,
      primaryShadow: primaryShadow ?? this.primaryShadow,
      discShadow: discShadow ?? this.discShadow,
      figure: s(figure, this.figure, _scale.figure),
      figureMedium: s(figureMedium, this.figureMedium, _scale.figureMedium),
      figureSmall: s(figureSmall, this.figureSmall, _scale.figureSmall),
      title: s(title, this.title, _scale.title),
      barTitle: s(barTitle, this.barTitle, _scale.barTitle),
      sheetTitle: s(sheetTitle, this.sheetTitle, _scale.sheetTitle),
      wordmark: s(wordmark, this.wordmark, _scale.wordmark),
      body: s(body, this.body, _scale.body),
      rowTitle: s(rowTitle, this.rowTitle, _scale.rowTitle),
      bodySmall: s(bodySmall, this.bodySmall, _scale.bodySmall),
      label: s(label, this.label, _scale.label),
      meta: s(meta, this.meta, _scale.meta),
      amount: s(amount, this.amount, _scale.amount),
      tab: s(tab, this.tab, _scale.tab),
      button: s(button, this.button, _scale.button),
      buttonSmall: s(buttonSmall, this.buttonSmall, _scale.buttonSmall),
      navLink: s(navLink, this.navLink, _scale.navLink),
      link: s(link, this.link, _scale.link),
      pill: s(pill, this.pill, _scale.pill),
      tag: s(tag, this.tag, _scale.tag),
      toastText: s(toastText, this.toastText, _scale.toastText),
      toastAction: s(toastAction, this.toastAction, _scale.toastAction),
      monogram: s(monogram, this.monogram, _scale.monogram),
      initials: s(initials, this.initials, _scale.initials),
      footnote: s(footnote, this.footnote, _scale.footnote),
      search: s(search, this.search, _scale.search),
      shapeScheme: shapeScheme ?? this.shapeScheme,
      density: density ?? _density,
      device: device ?? this.device,
      components: components ?? this.components,
      typeface: typeface ?? this.typeface,
      glyphs: glyphs ?? this.glyphs,
      motion: motion ?? this.motion,
      marks: marks ?? this.marks,
      extensions: extensions ?? this.extensions,
    );
  }

  /// Between [a] and [b] at [t]; [id] and [brightness] change halfway.
  static LedgerThemeData lerp(LedgerThemeData a, LedgerThemeData b, double t) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return LedgerThemeData(
      id: t < 0.5 ? a.id : b.id,
      brightness: t < 0.5 ? a.brightness : b.brightness,
      background: Color.lerp(a.background, b.background, t)!,
      surface: Color.lerp(a.surface, b.surface, t)!,
      surfaceAlt: Color.lerp(a.surfaceAlt, b.surfaceAlt, t)!,
      surfaceInverse: Color.lerp(a.surfaceInverse, b.surfaceInverse, t)!,
      border: Color.lerp(a.border, b.border, t)!,
      borderStrong: Color.lerp(a.borderStrong, b.borderStrong, t)!,
      textPrimary: Color.lerp(a.textPrimary, b.textPrimary, t)!,
      textSecondary: Color.lerp(a.textSecondary, b.textSecondary, t)!,
      textTertiary: Color.lerp(a.textTertiary, b.textTertiary, t)!,
      textInverse: Color.lerp(a.textInverse, b.textInverse, t)!,
      accent: Color.lerp(a.accent, b.accent, t)!,
      onAccent: Color.lerp(a.onAccent, b.onAccent, t)!,
      accentSubtle: Color.lerp(a.accentSubtle, b.accentSubtle, t)!,
      success: Color.lerp(a.success, b.success, t)!,
      onSuccess: Color.lerp(a.onSuccess, b.onSuccess, t)!,
      successSubtle: Color.lerp(a.successSubtle, b.successSubtle, t)!,
      warning: Color.lerp(a.warning, b.warning, t)!,
      warningSubtle: Color.lerp(a.warningSubtle, b.warningSubtle, t)!,
      danger: Color.lerp(a.danger, b.danger, t)!,
      onDanger: Color.lerp(a.onDanger, b.onDanger, t)!,
      dangerSubtle: Color.lerp(a.dangerSubtle, b.dangerSubtle, t)!,
      overlay: Color.lerp(a.overlay, b.overlay, t)!,
      accentText: Color.lerp(a.accentText, b.accentText, t)!,
      hairline: Color.lerp(a.hairline, b.hairline, t)!,
      textFaint: Color.lerp(a.textFaint, b.textFaint, t)!,
      headRule: Color.lerp(a.headRule, b.headRule, t)!,
      accentRule: Color.lerp(a.accentRule, b.accentRule, t)!,
      moneyIn: Color.lerp(a.moneyIn, b.moneyIn, t)!,
      moneyInCents: Color.lerp(a.moneyInCents, b.moneyInCents, t)!,
      over: Color.lerp(a.over, b.over, t)!,
      overCents: Color.lerp(a.overCents, b.overCents, t)!,
      move: Color.lerp(a.move, b.move, t)!,
      moveCents: Color.lerp(a.moveCents, b.moveCents, t)!,
      pace: Color.lerp(a.pace, b.pace, t)!,
      seal: Color.lerp(a.seal, b.seal, t)!,
      sealOver: Color.lerp(a.sealOver, b.sealOver, t)!,
      sealColor: Color.lerp(a.sealColor, b.sealColor, t)!,
      hatchColor: Color.lerp(a.hatchColor, b.hatchColor, t)!,
      hatchGreen: Color.lerp(a.hatchGreen, b.hatchGreen, t)!,
      hatchPale: Color.lerp(a.hatchPale, b.hatchPale, t)!,
      topBarFill: Color.lerp(a.topBarFill, b.topBarFill, t)!,
      tabBarFill: Color.lerp(a.tabBarFill, b.tabBarFill, t)!,
      sideBarFill: Color.lerp(a.sideBarFill, b.sideBarFill, t)!,
      selectedFill: Color.lerp(a.selectedFill, b.selectedFill, t)!,
      selectedRing: Color.lerp(a.selectedRing, b.selectedRing, t)!,
      discRing: Color.lerp(a.discRing, b.discRing, t)!,
      dotRing: Color.lerp(a.dotRing, b.dotRing, t)!,
      avatar: Color.lerp(a.avatar, b.avatar, t)!,
      onAvatar: Color.lerp(a.onAvatar, b.onAvatar, t)!,
      toast: Color.lerp(a.toast, b.toast, t)!,
      onToast: Color.lerp(a.onToast, b.onToast, t)!,
      onToastAction: Color.lerp(a.onToastAction, b.onToastAction, t)!,
      toastRing: Color.lerp(a.toastRing, b.toastRing, t)!,
      menuSelected: Color.lerp(a.menuSelected, b.menuSelected, t)!,
      paperShadow: BoxShadow.lerpList(a.paperShadow, b.paperShadow, t)!,
      sheetShadow: BoxShadow.lerpList(a.sheetShadow, b.sheetShadow, t)!,
      dialogShadow: BoxShadow.lerpList(a.dialogShadow, b.dialogShadow, t)!,
      menuShadow: BoxShadow.lerpList(a.menuShadow, b.menuShadow, t)!,
      toastShadow: BoxShadow.lerpList(a.toastShadow, b.toastShadow, t)!,
      primaryShadow: BoxShadow.lerpList(a.primaryShadow, b.primaryShadow, t)!,
      discShadow: BoxShadow.lerpList(a.discShadow, b.discShadow, t)!,
      figure: TextStyle.lerp(a.figure, b.figure, t)!,
      figureMedium: TextStyle.lerp(a.figureMedium, b.figureMedium, t)!,
      figureSmall: TextStyle.lerp(a.figureSmall, b.figureSmall, t)!,
      title: TextStyle.lerp(a.title, b.title, t)!,
      barTitle: TextStyle.lerp(a.barTitle, b.barTitle, t)!,
      sheetTitle: TextStyle.lerp(a.sheetTitle, b.sheetTitle, t)!,
      wordmark: TextStyle.lerp(a.wordmark, b.wordmark, t)!,
      body: TextStyle.lerp(a.body, b.body, t)!,
      rowTitle: TextStyle.lerp(a.rowTitle, b.rowTitle, t)!,
      bodySmall: TextStyle.lerp(a.bodySmall, b.bodySmall, t)!,
      label: TextStyle.lerp(a.label, b.label, t)!,
      meta: TextStyle.lerp(a.meta, b.meta, t)!,
      amount: TextStyle.lerp(a.amount, b.amount, t)!,
      tab: TextStyle.lerp(a.tab, b.tab, t)!,
      button: TextStyle.lerp(a.button, b.button, t)!,
      buttonSmall: TextStyle.lerp(a.buttonSmall, b.buttonSmall, t)!,
      navLink: TextStyle.lerp(a.navLink, b.navLink, t)!,
      link: TextStyle.lerp(a.link, b.link, t)!,
      pill: TextStyle.lerp(a.pill, b.pill, t)!,
      tag: TextStyle.lerp(a.tag, b.tag, t)!,
      toastText: TextStyle.lerp(a.toastText, b.toastText, t)!,
      toastAction: TextStyle.lerp(a.toastAction, b.toastAction, t)!,
      monogram: TextStyle.lerp(a.monogram, b.monogram, t)!,
      initials: TextStyle.lerp(a.initials, b.initials, t)!,
      footnote: TextStyle.lerp(a.footnote, b.footnote, t)!,
      search: TextStyle.lerp(a.search, b.search, t)!,
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      density: t < 0.5 ? a._density : b._density,
      device: t < 0.5 ? a.device : b.device,
      components: LedgerComponentThemes.lerp(a.components, b.components, t),
      typeface: LedgerTypeface.lerp(a.typeface, b.typeface, t),
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      motion: LedgerMotion.lerp(a.motion, b.motion, t),
      marks: LedgerMarks.lerp(a.marks, b.marks, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LedgerThemeData &&
          other.id == id &&
          other.brightness == brightness &&
          other.background == background &&
          other.surface == surface &&
          other.surfaceAlt == surfaceAlt &&
          other.surfaceInverse == surfaceInverse &&
          other.border == border &&
          other.borderStrong == borderStrong &&
          other.textPrimary == textPrimary &&
          other.textSecondary == textSecondary &&
          other.textTertiary == textTertiary &&
          other.textInverse == textInverse &&
          other.accent == accent &&
          other.onAccent == onAccent &&
          other.accentSubtle == accentSubtle &&
          other.success == success &&
          other.onSuccess == onSuccess &&
          other.successSubtle == successSubtle &&
          other.warning == warning &&
          other.warningSubtle == warningSubtle &&
          other.danger == danger &&
          other.onDanger == onDanger &&
          other.dangerSubtle == dangerSubtle &&
          other.overlay == overlay &&
          other.accentText == accentText &&
          other.hairline == hairline &&
          other.textFaint == textFaint &&
          other.headRule == headRule &&
          other.accentRule == accentRule &&
          other.moneyIn == moneyIn &&
          other.moneyInCents == moneyInCents &&
          other.over == over &&
          other.overCents == overCents &&
          other.move == move &&
          other.moveCents == moveCents &&
          other.pace == pace &&
          other.seal == seal &&
          other.sealOver == sealOver &&
          other.sealColor == sealColor &&
          other.hatchColor == hatchColor &&
          other.hatchGreen == hatchGreen &&
          other.hatchPale == hatchPale &&
          other.topBarFill == topBarFill &&
          other.tabBarFill == tabBarFill &&
          other.sideBarFill == sideBarFill &&
          other.selectedFill == selectedFill &&
          other.selectedRing == selectedRing &&
          other.discRing == discRing &&
          other.dotRing == dotRing &&
          other.avatar == avatar &&
          other.onAvatar == onAvatar &&
          other.toast == toast &&
          other.onToast == onToast &&
          other.onToastAction == onToastAction &&
          other.toastRing == toastRing &&
          other.menuSelected == menuSelected &&
          listEquals(other.paperShadow, paperShadow) &&
          listEquals(other.sheetShadow, sheetShadow) &&
          listEquals(other.dialogShadow, dialogShadow) &&
          listEquals(other.menuShadow, menuShadow) &&
          listEquals(other.toastShadow, toastShadow) &&
          listEquals(other.primaryShadow, primaryShadow) &&
          listEquals(other.discShadow, discShadow) &&
          other.figure == figure &&
          other.figureMedium == figureMedium &&
          other.figureSmall == figureSmall &&
          other.title == title &&
          other.barTitle == barTitle &&
          other.sheetTitle == sheetTitle &&
          other.wordmark == wordmark &&
          other.body == body &&
          other.rowTitle == rowTitle &&
          other.bodySmall == bodySmall &&
          other.label == label &&
          other.meta == meta &&
          other.amount == amount &&
          other.tab == tab &&
          other.button == button &&
          other.buttonSmall == buttonSmall &&
          other.navLink == navLink &&
          other.link == link &&
          other.pill == pill &&
          other.tag == tag &&
          other.toastText == toastText &&
          other.toastAction == toastAction &&
          other.monogram == monogram &&
          other.initials == initials &&
          other.footnote == footnote &&
          other.search == search &&
          other.shapeScheme == shapeScheme &&
          other._density == _density &&
          other.device == device &&
          other.components == components &&
          other.typeface == typeface &&
          other.glyphs == glyphs &&
          other.motion == motion &&
          other.marks == marks &&
          other.extensions == extensions;

  @override
  int get hashCode => Object.hashAll([
    id,
    brightness,
    background,
    surface,
    surfaceAlt,
    surfaceInverse,
    border,
    borderStrong,
    textPrimary,
    textSecondary,
    textTertiary,
    textInverse,
    accent,
    onAccent,
    accentSubtle,
    success,
    onSuccess,
    successSubtle,
    warning,
    warningSubtle,
    danger,
    onDanger,
    dangerSubtle,
    overlay,
    accentText,
    hairline,
    textFaint,
    headRule,
    accentRule,
    moneyIn,
    moneyInCents,
    over,
    overCents,
    move,
    moveCents,
    pace,
    seal,
    sealOver,
    sealColor,
    hatchColor,
    hatchGreen,
    hatchPale,
    topBarFill,
    tabBarFill,
    sideBarFill,
    selectedFill,
    selectedRing,
    discRing,
    dotRing,
    avatar,
    onAvatar,
    toast,
    onToast,
    onToastAction,
    toastRing,
    menuSelected,
    Object.hashAll(paperShadow),
    Object.hashAll(sheetShadow),
    Object.hashAll(dialogShadow),
    Object.hashAll(menuShadow),
    Object.hashAll(toastShadow),
    Object.hashAll(primaryShadow),
    Object.hashAll(discShadow),
    figure,
    figureMedium,
    figureSmall,
    title,
    barTitle,
    sheetTitle,
    wordmark,
    body,
    rowTitle,
    bodySmall,
    label,
    meta,
    amount,
    tab,
    button,
    buttonSmall,
    navLink,
    link,
    pill,
    tag,
    toastText,
    toastAction,
    monogram,
    initials,
    footnote,
    search,
    shapeScheme,
    _density,
    device,
    components,
    typeface,
    glyphs,
    motion,
    marks,
    extensions,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('id', id))
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('background', background))
      ..add(ColorProperty('surface', surface))
      ..add(ColorProperty('surfaceAlt', surfaceAlt))
      ..add(ColorProperty('surfaceInverse', surfaceInverse))
      ..add(ColorProperty('border', border))
      ..add(ColorProperty('borderStrong', borderStrong))
      ..add(ColorProperty('textPrimary', textPrimary))
      ..add(ColorProperty('textSecondary', textSecondary))
      ..add(ColorProperty('textTertiary', textTertiary))
      ..add(ColorProperty('textInverse', textInverse))
      ..add(ColorProperty('accent', accent))
      ..add(ColorProperty('onAccent', onAccent))
      ..add(ColorProperty('accentSubtle', accentSubtle))
      ..add(ColorProperty('success', success))
      ..add(ColorProperty('onSuccess', onSuccess))
      ..add(ColorProperty('successSubtle', successSubtle))
      ..add(ColorProperty('warning', warning))
      ..add(ColorProperty('warningSubtle', warningSubtle))
      ..add(ColorProperty('danger', danger))
      ..add(ColorProperty('onDanger', onDanger))
      ..add(ColorProperty('dangerSubtle', dangerSubtle))
      ..add(ColorProperty('overlay', overlay))
      ..add(ColorProperty('accentText', accentText))
      ..add(ColorProperty('hairline', hairline))
      ..add(ColorProperty('textFaint', textFaint))
      ..add(ColorProperty('headRule', headRule))
      ..add(ColorProperty('accentRule', accentRule))
      ..add(ColorProperty('moneyIn', moneyIn))
      ..add(ColorProperty('moneyInCents', moneyInCents))
      ..add(ColorProperty('over', over))
      ..add(ColorProperty('overCents', overCents))
      ..add(ColorProperty('move', move))
      ..add(ColorProperty('moveCents', moveCents))
      ..add(ColorProperty('pace', pace))
      ..add(ColorProperty('seal', seal))
      ..add(ColorProperty('sealOver', sealOver))
      ..add(ColorProperty('sealColor', sealColor))
      ..add(ColorProperty('hatchColor', hatchColor))
      ..add(ColorProperty('hatchGreen', hatchGreen))
      ..add(ColorProperty('hatchPale', hatchPale))
      ..add(ColorProperty('topBarFill', topBarFill))
      ..add(ColorProperty('tabBarFill', tabBarFill))
      ..add(ColorProperty('sideBarFill', sideBarFill))
      ..add(ColorProperty('selectedFill', selectedFill))
      ..add(ColorProperty('selectedRing', selectedRing))
      ..add(ColorProperty('discRing', discRing))
      ..add(ColorProperty('dotRing', dotRing))
      ..add(ColorProperty('avatar', avatar))
      ..add(ColorProperty('onAvatar', onAvatar))
      ..add(ColorProperty('toast', toast))
      ..add(ColorProperty('onToast', onToast))
      ..add(ColorProperty('onToastAction', onToastAction))
      ..add(ColorProperty('toastRing', toastRing))
      ..add(ColorProperty('menuSelected', menuSelected))
      ..add(IterableProperty<BoxShadow>('paperShadow', paperShadow))
      ..add(IterableProperty<BoxShadow>('sheetShadow', sheetShadow))
      ..add(IterableProperty<BoxShadow>('dialogShadow', dialogShadow))
      ..add(IterableProperty<BoxShadow>('menuShadow', menuShadow))
      ..add(IterableProperty<BoxShadow>('toastShadow', toastShadow))
      ..add(IterableProperty<BoxShadow>('primaryShadow', primaryShadow))
      ..add(IterableProperty<BoxShadow>('discShadow', discShadow))
      ..add(DiagnosticsProperty<TextStyle>('figure', figure))
      ..add(DiagnosticsProperty<TextStyle>('figureMedium', figureMedium))
      ..add(DiagnosticsProperty<TextStyle>('figureSmall', figureSmall))
      ..add(DiagnosticsProperty<TextStyle>('title', title))
      ..add(DiagnosticsProperty<TextStyle>('barTitle', barTitle))
      ..add(DiagnosticsProperty<TextStyle>('sheetTitle', sheetTitle))
      ..add(DiagnosticsProperty<TextStyle>('wordmark', wordmark))
      ..add(DiagnosticsProperty<TextStyle>('body', body))
      ..add(DiagnosticsProperty<TextStyle>('rowTitle', rowTitle))
      ..add(DiagnosticsProperty<TextStyle>('bodySmall', bodySmall))
      ..add(DiagnosticsProperty<TextStyle>('label', label))
      ..add(DiagnosticsProperty<TextStyle>('meta', meta))
      ..add(DiagnosticsProperty<TextStyle>('amount', amount))
      ..add(DiagnosticsProperty<TextStyle>('tab', tab))
      ..add(DiagnosticsProperty<TextStyle>('button', button))
      ..add(DiagnosticsProperty<TextStyle>('buttonSmall', buttonSmall))
      ..add(DiagnosticsProperty<TextStyle>('navLink', navLink))
      ..add(DiagnosticsProperty<TextStyle>('link', link))
      ..add(DiagnosticsProperty<TextStyle>('pill', pill))
      ..add(DiagnosticsProperty<TextStyle>('tag', tag))
      ..add(DiagnosticsProperty<TextStyle>('toastText', toastText))
      ..add(DiagnosticsProperty<TextStyle>('toastAction', toastAction))
      ..add(DiagnosticsProperty<TextStyle>('monogram', monogram))
      ..add(DiagnosticsProperty<TextStyle>('initials', initials))
      ..add(DiagnosticsProperty<TextStyle>('footnote', footnote))
      ..add(DiagnosticsProperty<TextStyle>('search', search))
      ..add(DiagnosticsProperty<RawShapeScheme>('shapeScheme', shapeScheme))
      ..add(DiagnosticsProperty<LedgerDensity>('density', density))
      ..add(EnumProperty<LedgerDevice>('device', device, defaultValue: null))
      ..add(
        DiagnosticsProperty<LedgerComponentThemes>('components', components),
      )
      ..add(DiagnosticsProperty<LedgerTypeface>('typeface', typeface))
      ..add(DiagnosticsProperty<RawGlyphs>('glyphs', glyphs))
      ..add(DiagnosticsProperty<LedgerMotion>('motion', motion))
      ..add(DiagnosticsProperty<LedgerMarks>('marks', marks))
      ..add(DiagnosticsProperty<RawThemeExtensions>('extensions', extensions));
  }

  // GENERATED-END

  /// Whether it is a dark theme.
  bool get isDark => brightness == Brightness.dark;

  /// How a [LedgerSeal] is blended with what is below it.
  BlendMode get pressBlend => isDark ? BlendMode.screen : BlendMode.multiply;

  /// The colours of an amount in [tone] and of its cents.
  ({Color ink, Color cents}) inks(LedgerTone tone) => switch (tone) {
    LedgerTone.plain => (ink: textPrimary, cents: textTertiary),
    LedgerTone.moneyIn => (ink: moneyIn, cents: moneyInCents),
    LedgerTone.over => (ink: over, cents: overCents),
    LedgerTone.move => (ink: move, cents: moveCents),
  };

  /// The size, line height, weight and letter spacing of each text style.
  static const _scale = (
    figure: _Slot(_Face.serif, 88, 88 * .84, 400, -.012),
    figureMedium: _Slot(_Face.serif, 44, 44 * .84, 400, -.012),
    figureSmall: _Slot(_Face.serif, 28, 30, 400, -.012),
    title: _Slot(_Face.serif, 30, 33, 400, -.005),
    barTitle: _Slot(_Face.serif, 24, 24, 400, -.005),
    sheetTitle: _Slot(_Face.serif, 28, 30, 400, -.005),
    wordmark: _Slot(_Face.serif, 28, 28, 400, -.01),
    body: _Slot(_Face.sans, 15, 15 * 1.45, 400, 0),
    rowTitle: _Slot(_Face.sans, 15, 20, 500, 0),
    bodySmall: _Slot(_Face.sans, 13, 18, 400, 0),
    label: _Slot(_Face.sans, 11, 16, 600, .14),
    meta: _Slot(_Face.mono, 11, 16, 400, .04),
    amount: _Slot(_Face.mono, 14, 20, 500, -.02),
    tab: _Slot(_Face.sans, 11, 12, 500, 0),
    button: _Slot(_Face.sans, 15, 15, 600, 0),
    buttonSmall: _Slot(_Face.sans, 13, 13, 500, 0),
    navLink: _Slot(_Face.sans, 14.5, 14.5, 500, 0),
    link: _Slot(_Face.mono, 11, 16, 500, .04),
    pill: _Slot(_Face.mono, 12, 12, 500, -.01),
    tag: _Slot(_Face.mono, 11, 12, 500, .06),
    toastText: _Slot(_Face.sans, 15, 20, 500, 0),
    toastAction: _Slot(_Face.sans, 15, 36, 600, 0),
    monogram: _Slot(_Face.italic, 16, 16, 400, .03),
    initials: _Slot(_Face.italic, 15, 15, 400, .04),
    footnote: _Slot(_Face.mono, 11, 12, 500, 0),
    search: _Slot(_Face.sans, 15, 15, 400, 0),
  );

  /// [slot] as a text style in [color], with the fonts of [faces].
  static TextStyle _type(
    _Slot slot,
    Color color, [
    LedgerTypeface faces = LedgerTypeface.standard,
  ]) {
    final size = slot.size;
    final set = _faceOf(slot.face, faces);
    return TextStyle(
      fontFamily: set.fontFamily,
      fontFamilyFallback: rawWithKeySigns(set.fontFamilyFallback),
      fontStyle: slot.face == _Face.italic ? FontStyle.italic : null,
      fontSize: size,
      fontWeight: FontWeight(slot.weight),
      height: slot.line / slot.size,
      letterSpacing: slot.trackingEm * size,
      leadingDistribution: TextLeadingDistribution.even,
      color: color,
    );
  }

  // The family and fallbacks a [slot] face is set in from [faces], Ledger's
  // own or an app's RawTypeface: a style of those two alone. Read them, not the
  // style: their names are as Flutter registers them, and a style that took its
  // `package:` would keep it under another (TextStyle.merge) and put it before
  // an app's own family.
  static TextStyle _faceOf(_Face slot, LedgerTypeface faces) {
    final (given, own) = switch (slot) {
      _Face.sans => (faces.sans, LedgerTypeface.interTight),
      _Face.serif ||
      _Face.italic => (faces.serif, LedgerTypeface.instrumentSerif),
      _Face.mono => (faces.mono, LedgerTypeface.plexMono),
    };
    if (given == own) {
      return TextStyle(
        fontFamily: own.family,
        package: ledgerFontPackage,
        // Instrument Serif has no ±, arrows, fractions, ≈ ≤ ≥ or ₹ ₩ ₽: Inter
        // Tight, which has them all, sets them in a figure or a title, not
        // whatever face the platform falls back to (none at all under a
        // test).
        fontFamilyFallback: slot == _Face.serif || slot == _Face.italic
            ? const [fontFamily]
            : null,
      );
    }
    return TextStyle(
      fontFamily: given.family,
      package: given.package,
      fontFamilyFallback: given.fallback.isEmpty ? null : given.fallback,
    );
  }

  // [style] set again in [faces]' face for its [slot]: its size, weight,
  // tracking and colour kept. A face with no family is the platform's.
  static TextStyle _retyped(TextStyle style, _Face slot, LedgerTypeface faces) {
    final set = _faceOf(slot, faces);
    // A new style, not copyWith: copyWith keeps the old face's package.
    return TextStyle(
      inherit: style.inherit,
      color: style.color,
      backgroundColor: style.backgroundColor,
      fontSize: style.fontSize,
      fontWeight: style.fontWeight,
      fontStyle: style.fontStyle,
      letterSpacing: style.letterSpacing,
      wordSpacing: style.wordSpacing,
      textBaseline: style.textBaseline,
      height: style.height,
      leadingDistribution: style.leadingDistribution,
      locale: style.locale,
      foreground: style.foreground,
      background: style.background,
      shadows: style.shadows,
      fontFeatures: style.fontFeatures,
      fontVariations: style.fontVariations,
      decoration: style.decoration,
      decorationColor: style.decorationColor,
      decorationStyle: style.decorationStyle,
      decorationThickness: style.decorationThickness,
      debugLabel: style.debugLabel,
      fontFamily: set.fontFamily,
      fontFamilyFallback: rawWithKeySigns(set.fontFamilyFallback),
      overflow: style.overflow,
    );
  }

  /// Ledger's light theme.
  ///
  /// [density] null takes the platform's.
  ///
  /// ```dart
  /// LedgerTheme(data: LedgerThemeData.light(), child: page)
  /// ```
  factory LedgerThemeData.light({
    LedgerDensity? density,
    LedgerDevice? device,
    RawShapeScheme? shapeScheme,
  }) => _withDensity(_ledgerLight, density, device)._shaped(shapeScheme);

  /// Ledger's dark theme.
  ///
  /// [density] null takes the platform's.
  factory LedgerThemeData.dark({
    LedgerDensity? density,
    LedgerDevice? device,
    RawShapeScheme? shapeScheme,
  }) => _withDensity(_ledgerDark, density, device)._shaped(shapeScheme);

  // This theme with an app's [scheme], when it gives one.
  LedgerThemeData _shaped(RawShapeScheme? scheme) =>
      scheme == null ? this : copyWith(shapeScheme: scheme);

  /// A theme in your own colours: [paper] is the background, [text] the text
  /// and the lines, [accent] the main button and money received, [over] an
  /// amount over its limit.
  ///
  /// [brightness] null takes that of [paper]. For the other one, the colours
  /// are made from these; [darkPaper], [darkText] and [darkAccent] replace
  /// those of the dark theme. A colour that can't be read as text is changed to
  /// the nearest shade that can, but never [paper] and [text].
  ///
  /// ```dart
  /// LedgerThemeData.from(
  ///   paper: const Color(0xFFF4F1EA),
  ///   text: const Color(0xFF1B2433),
  ///   accent: const Color(0xFF2B4C9B),
  ///   brightness: Brightness.dark,
  /// )
  /// ```
  factory LedgerThemeData.from({
    required Color paper,
    required Color text,
    required Color accent,
    Color? over,
    Brightness? brightness,
    Color? darkPaper,
    Color? darkText,
    Color? darkAccent,
    LedgerDensity? density,
    LedgerDevice? device,
    RawShapeScheme? shapeScheme,
    LedgerTypeface? typeface,
    LedgerMarks? marks,
  }) =>
      _fromColors(
        'custom',
        paper: paper,
        ink: text,
        accent: accent,
        over: over,
        brightness: brightness,
        nightPaper: darkPaper,
        nightInk: darkText,
        nightAccent: darkAccent,
        faces: typeface ?? LedgerTypeface.standard,
      ).copyWith(
        density: density,
        device: device,
        shapeScheme: shapeScheme,
        marks: marks,
      );

  /// The theme of [LedgerThemeData.from], with the name [id].
  static LedgerThemeData _fromColors(
    String id, {
    required Color paper,
    required Color ink,
    required Color accent,
    Color? over,
    Brightness? brightness,
    Color? nightPaper,
    Color? nightInk,
    Color? nightAccent,
    LedgerTypeface faces = LedgerTypeface.standard,
  }) {
    final night = paper.computeLuminance() < ink.computeLuminance();
    final b = brightness ?? (night ? Brightness.dark : Brightness.light);
    final dark = b == Brightness.dark;
    if (dark && !night) {
      // A light book in dark mode: the dark tones of the same paper.
      final tones = RawNeutralTones.of(paper);
      paper = nightPaper ?? tones.tone(_nightPaperTone);
      ink = nightInk ?? tones.tone(_nightInkTone);
      accent = nightAccent ?? accent;
    } else if (!dark && night) {
      // A dark book in light mode.
      paper = RawNeutralTones.of(paper).tone(_dayPaperTone);
      ink = RawNeutralTones.of(ink).tone(_dayInkTone);
    }
    final base = dark ? _nightInks : _dayInks;
    // The raised paper: in light mode half way to white, as the quire's
    // paper-hi stands off its paper; in dark mode a step toward the ink.
    final hi = dark
        ? Color.lerp(paper, ink, .06)!
        : Color.lerp(paper, const Color(0xFFFFFFFF), .5)!;
    final lo = Color.lerp(paper, dark ? const Color(0xFF000000) : ink, .05)!;
    final grounds = [paper, hi, lo];
    Color words(Color c) => RawPalette.readableTone(c, on: grounds, ratio: 4.5);
    // The paper or the ink, whichever reads better on [fill].
    Color on(Color fill) =>
        RawPalette.contrastRatio(paper, fill) >=
            RawPalette.contrastRatio(ink, fill)
        ? hi
        : ink;
    final red = words(over ?? base.red);
    final green = words(accent);
    final inks = (
      paper: paper,
      paperHi: hi,
      paperLo: lo,
      ink: ink,
      // The second ink a quarter of the way to the paper, the third half
      // way, as Ledger's stand: the second stays the darker in light mode.
      ink2: words(Color.lerp(ink, paper, .25)!),
      ink3: words(Color.lerp(ink, paper, .5)!),
      ink4: Color.lerp(ink, paper, .62)!,
      rule: ink.withValues(alpha: base.rule.a),
      rule2: ink.withValues(alpha: base.rule2.a),
      green: green,
      greenWash: Color.lerp(paper, accent, .16)!,
      greenRule: accent.withValues(alpha: base.greenRule.a),
      red: red,
      redWash: Color.lerp(paper, red, .16)!,
      onGreen: on(green),
      onRed: on(red),
      scrim: base.scrim,
      toastFill: dark ? Color.lerp(paper, ink, .1)! : ink,
      toastInk: dark ? ink : hi,
      toastAction: dark
          ? RawPalette.readableTone(
              green,
              on: [Color.lerp(paper, ink, .1)!],
              ratio: 4.5,
            )
          : RawPalette.readableTone(
              Color.lerp(accent, hi, .7)!,
              on: [ink],
              ratio: 4.5,
            ),
      toastRing: dark
          ? ink.withValues(alpha: base.toastRing.a)
          : hi.withValues(alpha: base.toastRing.a),
    );
    return _build(id, b, inks, faces: faces);
  }

  // The tones a book turned to its other side takes, as Ledger's light
  // and dark mode papers and inks stand (CIE L*, 0 black to 100 white).
  static const double _nightPaperTone = 9;
  static const double _nightInkTone = 92;
  static const double _dayPaperTone = 94;
  static const double _dayInkTone = 9;

  static LedgerThemeData _withDensity(
    LedgerThemeData t,
    LedgerDensity? density,
    LedgerDevice? device,
  ) => density == null && device == null
      ? t
      : t.copyWith(density: density, device: device);

  /// The colours of the light theme.
  static final _Inks _dayInks = (
    paper: _Source.paper,
    paperHi: _Source.paperHi,
    paperLo: _Source.paperLo,
    ink: _Source.ink,
    ink2: _Source.ink2,
    ink3: _Source.ink3,
    ink4: _Source.ink4,
    rule: _Source.rule,
    rule2: _Source.rule2,
    green: _Source.green,
    greenWash: _Source.greenWash,
    greenRule: _Source.greenRule,
    red: _Source.red,
    redWash: _Source.redWash,
    onGreen: _Source.paperHi,
    onRed: _Source.paperHi,
    scrim: _Source.scrim,
    toastFill: _Source.ink,
    toastInk: _Source.paperHi,
    toastAction: _Source.toastAction,
    toastRing: _Source.toastRing,
  );

  /// The colours of the dark theme.
  static final _Inks _nightInks = (
    paper: _Night.paper,
    paperHi: _Night.paperHi,
    paperLo: _Night.paperLo,
    ink: _Night.ink,
    ink2: _Night.ink2,
    ink3: _Night.ink3,
    ink4: _Night.ink4,
    rule: _Night.rule,
    rule2: _Night.rule2,
    green: _Night.green,
    greenWash: _Night.greenWash,
    greenRule: _Night.greenRule,
    red: _Night.red,
    redWash: _Night.redWash,
    onGreen: _Night.onSeal,
    onRed: _Night.onSeal,
    scrim: _Night.scrim,
    // The toast: in dark mode a raised slip of the paper, so the page's one
    // bright face stays the act.
    toastFill: _Night.slip,
    toastInk: _Night.ink,
    toastAction: _Night.green,
    toastRing: _Night.slipRing,
  );

  static LedgerThemeData _quire(Brightness brightness) => _build(
    'quire',
    brightness,
    brightness == Brightness.dark ? _nightInks : _dayInks,
  );

  /// A theme from one set of colours.
  static LedgerThemeData _build(
    String id,
    Brightness brightness,
    _Inks i, {
    LedgerTypeface faces = LedgerTypeface.standard,
  }) {
    final dark = brightness == Brightness.dark;
    const black = Color(0xFF000000);
    final background = i.paper;
    final surface = i.paperHi;
    final surfaceAlt = i.paperLo;
    final ink = i.ink;
    final ink2 = i.ink2;
    final ink3 = i.ink3;
    final ink4 = i.ink4;
    final rule = i.rule;
    final rule2 = i.rule2;
    final green = i.green;
    final greenWords = green;
    final red = i.red;
    final onGreen = i.onGreen;
    final greenWash = i.greenWash;
    final redWash = i.redWash;
    final inverse = i.ink;
    final onInverse = dark ? i.paper : i.paperHi;
    final toastFill = i.toastFill;
    final toastInk = i.toastInk;
    final toastActionInk = i.toastAction;
    // Shadows keep their geometry; on the dark paper they fall in black,
    // twice as deep.
    Color shade(Color c) =>
        dark ? black.withValues(alpha: (c.a * 2).clamp(0, 1).toDouble()) : c;
    List<BoxShadow> shadows(List<BoxShadow> layers) => [
      for (final s in layers)
        BoxShadow(
          color: shade(s.color),
          offset: s.offset,
          blurRadius: s.blurRadius,
          spreadRadius: s.spreadRadius,
        ),
    ];
    final paperShadow = _ownDepth(shadows(_Source.paperShadow));
    // The vermilion as words: the nearest tone of it that reads 4.5:1 on
    // every paper it is written on, its wash too (the raw --red is 4.2:1 on
    // the light paper). Its fills, rings and seals keep the raw one.
    final overWords = RawPalette.readableTone(
      red,
      on: [background, surface, surfaceAlt, redWash],
      ratio: 4.5,
    );
    return LedgerThemeData(
      // That of the platform, or of the device.
      density: null,
      id: id,
      brightness: brightness,
      background: background,
      surface: surface,
      surfaceAlt: surfaceAlt,
      surfaceInverse: inverse,
      border: rule,
      borderStrong: ink,
      textPrimary: ink,
      textSecondary: ink2,
      textTertiary: ink3,
      textInverse: onInverse,
      accent: green,
      onAccent: onGreen,
      accentSubtle: greenWash,
      success: greenWords,
      onSuccess: onGreen,
      successSubtle: greenWash,
      warning: ink2,
      warningSubtle: surfaceAlt,
      danger: red,
      onDanger: i.onRed,
      dangerSubtle: redWash,
      overlay: i.scrim,
      accentText: greenWords,
      hairline: rule2,
      textFaint: ink4,
      headRule: ink,
      accentRule: i.greenRule,
      moneyIn: greenWords,
      moneyInCents: greenWords.withValues(alpha: _Source.centsVeil),
      over: overWords,
      overCents: overWords.withValues(alpha: _Source.centsVeil),
      move: ink3,
      moveCents: ink4,
      pace: green,
      seal: green,
      sealOver: red,
      sealColor: ink2,
      hatchColor: ink.withValues(alpha: _Source.hatchStrong),
      hatchGreen: green.withValues(alpha: _Source.hatchStrong),
      hatchPale: ink.withValues(alpha: _Source.hatchPale),
      topBarFill: background.withValues(alpha: _Source.topBarFill.a),
      tabBarFill: surface.withValues(alpha: _Source.tabBarFill.a),
      sideBarFill: surfaceAlt,
      selectedFill: surface,
      selectedRing: rule2,
      discRing: surface,
      dotRing: background,
      avatar: ink,
      onAvatar: background,
      toast: toastFill,
      onToast: toastInk,
      onToastAction: toastActionInk,
      toastRing: i.toastRing,
      menuSelected: background,
      paperShadow: paperShadow,
      sheetShadow: _ownDepth(shadows(_Source.sheetShadow), over: true),
      dialogShadow: _ownDepth(shadows(_Source.dialogShadow), over: true),
      menuShadow: _ownDepth(shadows(_Source.menuShadow), over: true),
      toastShadow: _ownDepth(shadows(_Source.toastShadow), over: true),
      primaryShadow: const [],
      discShadow: const [],
      figure: _type(_scale.figure, ink, faces),
      figureMedium: _type(_scale.figureMedium, ink, faces),
      figureSmall: _type(_scale.figureSmall, ink, faces),
      title: _type(_scale.title, ink, faces),
      barTitle: _type(_scale.barTitle, ink, faces),
      sheetTitle: _type(_scale.sheetTitle, ink, faces),
      wordmark: _type(_scale.wordmark, ink, faces),
      body: _type(_scale.body, ink, faces),
      rowTitle: _type(_scale.rowTitle, ink, faces),
      bodySmall: _type(_scale.bodySmall, ink3, faces),
      label: _type(_scale.label, ink, faces),
      meta: _type(_scale.meta, ink3, faces),
      amount: _type(_scale.amount, ink, faces),
      tab: _type(_scale.tab, ink3, faces),
      button: _type(_scale.button, ink, faces),
      buttonSmall: _type(_scale.buttonSmall, ink, faces),
      navLink: _type(_scale.navLink, ink2, faces),
      link: _type(_scale.link, greenWords, faces),
      pill: _type(_scale.pill, ink2, faces),
      tag: _type(_scale.tag, ink2, faces),
      toastText: _type(_scale.toastText, toastInk, faces),
      toastAction: _type(_scale.toastAction, toastActionInk, faces),
      monogram: _type(_scale.monogram, ink, faces),
      initials: _type(_scale.initials, background, faces),
      footnote: _type(_scale.footnote, greenWords, faces),
      search: _type(_scale.search, ink3, faces),
      typeface: faces,
    );
  }
}

enum _Face { sans, serif, italic, mono }

/// The colours that a theme is made from.
typedef _Inks = ({
  Color paper,
  Color paperHi,
  Color paperLo,
  Color ink,
  Color ink2,
  Color ink3,
  Color ink4,
  Color rule,
  Color rule2,
  Color green,
  Color greenWash,
  Color greenRule,
  Color red,
  Color redWash,
  Color onGreen,
  Color onRed,
  Color scrim,
  Color toastFill,
  Color toastInk,
  Color toastAction,
  Color toastRing,
});

/// The size, line height, weight and letter spacing of a text style.
final class _Slot {
  const _Slot(this.face, this.size, this.line, this.weight, this.trackingEm);

  final _Face face;
  final double size;
  final double line;
  final int weight;
  final double trackingEm;
}

class _LedgerScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _LedgerScope({
    required this.data,
    required this.dark,
    required super.child,
  });

  final LedgerThemeData data;
  final LedgerThemeData? dark;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      _LedgerScope(data: data, dark: dark, child: child);

  @override
  bool updateShouldNotify(_LedgerScope oldWidget) =>
      data != oldWidget.data || dark != oldWidget.dark;
}

/// Gives a [LedgerThemeData] to everything below it. A [LedgerHost] has one
/// already.
///
/// It also sets the colour of the caret and of selected text, the scroll bars
/// and the default text style. A second one further down changes the theme
/// there.
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => LedgerTheme(
///     data: MediaQuery.platformBrightnessOf(context) == Brightness.dark
///         ? LedgerThemeData.dark()
///         : LedgerThemeData.light(),
///     child: child!,
///   ),
///   home: const AccountsPage(),
/// )
/// ```
class LedgerTheme extends StatelessWidget {
  /// Gives [data] to [child].
  const LedgerTheme({
    super.key,
    required this.data,
    required this.child,
    this.darkData,
  });

  /// The theme.
  final LedgerThemeData data;

  /// The theme for what is over a photo; null takes [data].
  final LedgerThemeData? darkData;

  /// What has the theme.
  final Widget child;

  /// The theme at [context]; without a [LedgerTheme], Ledger's own in the
  /// brightness of the device.
  static LedgerThemeData of(BuildContext context) =>
      maybeOf(context) ??
      switch (MediaQuery.maybePlatformBrightnessOf(context)) {
        Brightness.dark => _darkDefault,
        _ => _lightDefault,
      };

  static final LedgerThemeData _lightDefault = LedgerThemeData.light();
  static final LedgerThemeData _darkDefault = LedgerThemeData.dark();

  /// The theme at [context]; null without a [LedgerTheme].
  static LedgerThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_LedgerScope>()?.data;

  /// The theme for what is over a photo at [context].
  static LedgerThemeData darkOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_LedgerScope>();
    if (scope == null) return of(context);
    return scope.dark ?? scope.data;
  }

  @override
  Widget build(BuildContext context) {
    Widget under = child;
    // ui_core's tap floors (40 by 40 for a finger), unless the app declares
    // its own above.
    // What is made for a finger is as large to press with a mouse.
    final targets = RawTapTargets.maybeOf(context);
    final tall = data.device == LedgerDevice.mobile;
    if (targets == null || tall) {
      final own = targets ?? RawTapTargets.fallback;
      under = RawTapTargetScope(
        targets: tall ? own.copyWith(pointer: own.touch) : own,
        child: under,
      );
    }
    // Ledger's own bar on a desktop, the margin rule, for every scroll view
    // under it: never Material's, never Flutter's grey default.
    under = ScrollConfiguration(
      behavior: LedgerScrollBehavior(data.textFaint),
      child: under,
    );
    return _LedgerScope(
      data: data,
      dark: darkData,
      child: IconTheme.merge(
        data: IconThemeData(color: data.textPrimary, size: 20),
        // Ledger's own text default: it replaces WidgetsApp's error style
        // for any text outside a part that sets its own. A field's caret is
        // the ink, its selection a wash of the accent.
        child: DefaultSelectionStyle(
          cursorColor: data.textPrimary,
          selectionColor: data.accent.withValues(alpha: 0.24),
          child: DefaultTextStyle(style: data.body, child: under),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<LedgerThemeData>('data', data))
      ..add(
        DiagnosticsProperty<LedgerThemeData>(
          'darkData',
          darkData,
          defaultValue: null,
        ),
      );
  }
}

/// The scroll bars and the overscroll effect of a Ledger app: a thin bar on a
/// desktop, stretching on Android.
///
/// [LedgerTheme] has it already.
///
/// ```dart
/// ScrollConfiguration(behavior: LedgerScrollBehavior(context.ledgerTheme.textFaint), child: page)
/// ```
class LedgerScrollBehavior extends ScrollBehavior {
  /// A bar in the colour [thumb].
  const LedgerScrollBehavior(this.thumb, {this.platform});

  /// The colour of the bar.
  final Color thumb;

  /// The platform it follows; null takes the one at the scroll view.
  final TargetPlatform? platform;

  @override
  TargetPlatform getPlatform(BuildContext context) =>
      platform ?? RawPlatformScope.of(context);

  /// How thick the bar is.
  static const double thickness = 3;

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => RawScrollbar(
      controller: details.controller,
      thumbColor: thumb,
      thickness: thickness,
      radius: const Radius.circular(thickness / 2),
      child: child,
    ),
    _ => child,
  };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.android => StretchingOverscrollIndicator(
      axisDirection: details.direction,
      clipBehavior: details.decorationClipBehavior ?? Clip.hardEdge,
      child: child,
    ),
    _ => child,
  };

  @override
  bool shouldNotify(LedgerScrollBehavior oldDelegate) =>
      oldDelegate.thumb != thumb || oldDelegate.platform != platform;
}

/// A [LedgerTheme] that changes to a new [data] with an animation.
///
/// ```dart
/// AnimatedLedgerTheme(
///   data: dark ? LedgerThemeData.dark() : LedgerThemeData.light(),
///   child: page,
/// )
/// ```
class AnimatedLedgerTheme extends ImplicitlyAnimatedWidget {
  /// A theme for [child] that moves to [data] when it changes.
  const AnimatedLedgerTheme({
    super.key,
    required this.data,
    required this.child,
    this.darkData,
    super.curve,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// The theme.
  final LedgerThemeData data;

  /// As [LedgerTheme.darkData]; it changes without an animation.
  final LedgerThemeData? darkData;

  /// What has the theme.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedLedgerTheme> createState() =>
      _AnimatedLedgerThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<LedgerThemeData>('data', data));
  }
}

class _AnimatedLedgerThemeState
    extends AnimatedWidgetBaseState<AnimatedLedgerTheme> {
  LedgerThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (value) => LedgerThemeDataTween(begin: value as LedgerThemeData),
    ) as LedgerThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) => LedgerTheme(
    data: _data!.evaluate(animation),
    darkData: widget.darkData,
    child: widget.child,
  );
}

/// A tween between two themes.
class LedgerThemeDataTween extends Tween<LedgerThemeData> {
  /// From [begin] to [end].
  LedgerThemeDataTween({super.begin, super.end});

  @override
  LedgerThemeData lerp(double t) => LedgerThemeData.lerp(begin!, end!, t);
}

/// Reads the theme from a context.
extension LedgerThemeContext on BuildContext {
  /// The theme here, such as `context.ledgerTheme.accent`.
  LedgerThemeData get ledgerTheme => LedgerTheme.of(this);
}

/// Small changes to a text style.
extension LedgerTextStyle on TextStyle {
  /// In [color]: `t.body.colored(t.textSecondary)`.
  TextStyle colored(Color color) => copyWith(color: color);

  /// In medium weight, 500.
  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);

  /// In semibold, 600.
  TextStyle get semibold => copyWith(fontWeight: FontWeight.w600);

  /// In italics.
  TextStyle get italic => copyWith(fontStyle: FontStyle.italic);

  /// With lines [px] high: `t.bodySmall.line(20)`.
  TextStyle line(double px) => copyWith(height: px / fontSize!);

  /// [px] large, with its letter spacing in proportion: `t.figure.sized(152)`.
  TextStyle sized(double px) => copyWith(
    fontSize: px,
    letterSpacing: (letterSpacing ?? 0) / fontSize! * px,
  );

  /// With a letter spacing of [em] of its size: `t.meta.tracked(0.08)`.
  TextStyle tracked(double em) => copyWith(letterSpacing: em * fontSize!);
}

/// The colours and shadows of the light theme.
abstract final class _Source {
  static const Color paper = Color(0xFFF2EDE3);
  static const Color paperHi = Color(0xFFF9F6F0);
  static const Color paperLo = Color(0xFFEAE4D8);
  static const Color ink = Color(0xFF141A1F);
  static const Color ink2 = Color(0xFF4A5055);
  static const Color ink3 = Color(0xFF686B6D);
  static const Color ink4 = Color(0xFFA9A69F);

  /// The lines.
  static const Color rule = Color.fromRGBO(20, 26, 31, .14);
  static const Color rule2 = Color.fromRGBO(20, 26, 31, .08);
  static const Color green = Color(0xFF1E5A44);
  static const Color greenWash = Color(0xFFDEE7DD);

  /// The green line.
  static const Color greenRule = Color.fromRGBO(30, 90, 68, .35);
  static const Color red = Color(0xFFC9402A);
  static const Color redWash = Color(0xFFF6DFD6);

  /// The opacity of an amount's cents.
  static const double centsVeil = .72;

  /// The opacity of a chart's patterns.
  static const double hatchStrong = .85;
  static const double hatchPale = .35;

  /// The app bar and the tab bar; both hide what scrolls below them.
  static const Color topBarFill = Color.fromRGBO(242, 237, 227, 1);
  static const Color tabBarFill = Color.fromRGBO(249, 246, 240, 1);

  /// What darkens the page behind a sheet.
  static const Color scrim = Color.fromRGBO(20, 26, 31, .44);

  /// The button of a toast, and the circle around its icon.
  static const Color toastAction = Color(0xFFBFD8C9);
  static const Color toastRing = Color.fromRGBO(249, 246, 240, .4);

  /// The shadow of a card.
  static final List<BoxShadow> paperShadow = [
    _css(0, 0, 1, const Color.fromRGBO(20, 26, 31, .07)),
    _css(1, 1, 0, const Color.fromRGBO(20, 26, 31, .04)),
    _css(18, 36, -18, const Color.fromRGBO(20, 26, 31, .22)),
  ];

  /// The shadow of a bottom sheet.
  static final List<BoxShadow> sheetShadow = [
    _css(-1, 0, 0, const Color.fromRGBO(20, 26, 31, .08)),
    _css(-24, 48, -24, const Color.fromRGBO(20, 26, 31, .4)),
  ];

  /// The shadow of a dialog.
  static final List<BoxShadow> dialogShadow = [
    _css(0, 0, 1, const Color.fromRGBO(20, 26, 31, .08)),
    _css(40, 80, -24, const Color.fromRGBO(20, 26, 31, .5)),
  ];

  /// The shadow of a menu.
  static final List<BoxShadow> menuShadow = [
    _css(0, 0, 1, const Color.fromRGBO(20, 26, 31, .1)),
    _css(2, 4, 0, const Color.fromRGBO(20, 26, 31, .06)),
    _css(24, 48, -16, const Color.fromRGBO(20, 26, 31, .36)),
  ];

  /// The shadow of a toast.
  static final List<BoxShadow> toastShadow = [
    _css(18, 36, -14, const Color.fromRGBO(20, 26, 31, .55)),
  ];

  /// A shadow written as in CSS; its blur is converted to Flutter's.
  static BoxShadow _css(double y, double blur, double spread, Color color) =>
      BoxShadow(
        offset: Offset(0, y),
        blurRadius: blur <= 0 ? 0 : (blur / 2 - 0.5) / 0.57735,
        spreadRadius: spread,
        color: color,
      );
}

/// The colours of the dark theme.
abstract final class _Night {
  static const Color paper = Color(0xFF1A1815);
  static const Color paperHi = Color(0xFF22201C);
  static const Color paperLo = Color(0xFF13120F);
  static const Color ink = Color(0xFFEEE8DC);
  static const Color ink2 = Color(0xFFB7B0A3);
  static const Color ink3 = Color(0xFF9A9386);
  static const Color ink4 = Color(0xFF5F5A51);

  /// The lines.
  static const Color rule = Color.fromRGBO(238, 232, 220, .14);
  static const Color rule2 = Color.fromRGBO(238, 232, 220, .08);
  static const Color green = Color(0xFF6FAA8C);
  static const Color greenWash = Color(0xFF282F28);

  /// The green line.
  static const Color greenRule = Color.fromRGBO(111, 170, 140, .35);
  static const Color red = Color(0xFFE57F68);
  static const Color redWash = Color(0xFF3A2822);

  /// Text on the green and on the red.
  static const Color onSeal = Color(0xFF13120F);
  static const Color scrim = Color.fromRGBO(0, 0, 0, .56);

  /// The background of a toast and its border.
  static const Color slip = Color(0xFF2E2B26);
  static const Color slipRing = Color.fromRGBO(238, 232, 220, .16);
}

// Ledger's own depths, as it has always drawn them: a shadow on the page casts
// no further than a memo slip's drop (an offset of 18, a blur of 30.32, a
// spread of 1, at 22%), one over the page no further than a dialog's fall (40,
// 68.42, 1, at 55%), three layers at most. Ledger's own shadows (light, dark,
// from and fromPalette, whose dark mode doubles a shade's strength) are derived
// within them; a theme given its own shadows draws them as given.
List<BoxShadow> _ownDepth(List<BoxShadow> shadows, {bool over = false}) {
  final (reach, blur, alpha) = over ? (40.0, 68.42, .55) : (18.0, 30.32, .22);
  return [
    for (final s in shadows.take(3))
      BoxShadow(
        color: s.color.a > alpha ? s.color.withValues(alpha: alpha) : s.color,
        offset: Offset(
          clampDouble(s.offset.dx, -reach, reach),
          clampDouble(s.offset.dy, -reach, reach),
        ),
        blurRadius: clampDouble(s.blurRadius, 0, blur),
        spreadRadius: s.spreadRadius > 1 ? 1 : s.spreadRadius,
        blurStyle: s.blurStyle,
      ),
  ];
}
