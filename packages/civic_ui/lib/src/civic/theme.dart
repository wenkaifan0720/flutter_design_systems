/// Civic's theme: its colours, its two type ramps, its spacing, motion and
/// minimum tap targets, and the widget that puts them in scope.
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'dart:ui' show lerpDouble;

import 'fonts.dart';
import 'knobs.dart';
import 'parts/paint.dart' show CivicMetrics;

export 'knobs.dart' hide civicSpringOf;
import 'parts/platform_words.dart';

/// How a part of Civic looks: Civic's name for ui_core's [RawStyle], slots
/// that each resolve for the part's states, as Material's `ButtonStyle`
/// does (`shape` wins over `borderRadius`, which wins over `corners`). A part reads its `style:` first, then its component
/// theme on [CivicThemeData], then Civic's own default.
///
/// ```dart
/// CivicButton(
///   style: CivicStyle(
///     padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)),
///   ),
///   onPressed: () {},
///   child: const Text('Continue'),
/// )
/// ```
typedef CivicStyle = RawStyle;

/// What a status, a tag or a notice says about its subject: Civic's tones.
enum CivicTone {
  /// Nothing to report: not started, closed, a draft.
  neutral,

  /// Something is happening: in progress, received, under review.
  info,

  /// Done and well: completed, approved, paid.
  success,

  /// Look at this: action needed, due soon, expiring.
  warning,

  /// Something went wrong: rejected, overdue, failed.
  error,
}

/// Civic's spacing steps, on its 4 pt grid ([RawSpacingScope] declares
/// it): tight inside a group, loose between groups.
abstract final class CivicSpacing {
  /// 2 pt: a hairline's clearance inside a part: a count clear of its
  /// disc, a scroll thumb clear of its track, the seam between two joined
  /// surfaces.
  static const double s2 = 2;

  /// 4 pt: between a label's two lines of words, inside a tag.
  static const double s4 = 4;

  /// 8 pt: a label to its hint, a hint to its field.
  static const double s8 = 8;

  /// 12 pt: between the rows of a list of choices.
  static const double s12 = 12;

  /// 16 pt: inside a band; between paragraphs.
  static const double s16 = 16;

  /// 20 pt: the phone's page margin.
  static const double s20 = 20;

  /// 24 pt: between the fields of a form.
  static const double s24 = 24;

  /// 32 pt: before an action; the tablet's page margin.
  static const double s32 = 32;

  /// 40 pt: the desktop's page margin.
  static const double s40 = 40;

  /// 48 pt: between the sections of a page.
  static const double s48 = 48;

  /// 64 pt: before the end of a page.
  static const double s64 = 64;
}

/// Civic's page geometry: its window sizes, page margins and reading width.
abstract final class CivicLayout {
  /// Below this width a page is a phone's: one column, the navigation bar.
  static const double medium = 600;

  /// From this width a page is a desktop's: the side navigation and an aside.
  static const double expanded = 1024;

  /// Whether a window [width] wide shows a service as an app: narrower than
  /// [expanded] (a phone, a tablet held upright). An app's pages carry their
  /// way back and their place in their own top bar, the places along the
  /// bottom, their lists as rows on cards, and the page's action kept in
  /// reach at its foot. From [expanded] a service is its site: the
  /// masthead, the side navigation and the centred frame.
  static bool isApp(double width) => width < expanded;

  /// The longest measure of words and fields: about 70 characters of body
  /// text, the column a question, a form or an answers summary stands in.
  static const double readingWidth = 640;

  /// The widest a page's content grows, centred in a wider window.
  static const double maxContentWidth = 1200;

  /// The width of the side navigation from [medium] up.
  static const double sideNavigationWidth = 240;

  /// How far the side navigation's places stand from its start; a top bar
  /// over it starts its text there too.
  static const double sideNavigationInset = CivicSpacing.s20;

  /// The frame a page with no side navigation stands in, centred in a
  /// wider window: its top bar's words and its column start where it
  /// starts, as a public service's pages do.
  static const double pageWidth = 960;

  /// The most a page's heading grows with the reader's text size: half as
  /// large again, so its longest word still fits a phone's column (a
  /// heading already sets two and more times the body's size).
  static const double headingScaleMost = 1.5;

  /// The inset from a window [width] wide's start (and end) to the centred
  /// [pageWidth] frame, never less than the page's margin.
  static double frameInset(double width) {
    final margin = marginFor(width);
    final centred = (width - pageWidth) / 2;
    return centred > margin ? centred : margin;
  }

  /// Where a [CivicScaffold]'s side navigation stands from a window [width]
  /// wide's start: its places start where the centred frame starts, under
  /// the top bar's words, as a page with no side navigation starts its
  /// column; so the bar's words stand still from page to page.
  static double navigationOffset(double width) =>
      frameInset(width) - sideNavigationInset;

  /// The page margin for a window [width] wide: 20, 32 from [medium], 40
  /// from [expanded].
  static double marginFor(double width) => width >= expanded
      ? CivicSpacing.s40
      : width >= medium
      ? CivicSpacing.s32
      : CivicSpacing.s20;
}

/// Civic's type: the steps every part and page takes its text from.
///
/// Civic has two ramps, as public-service pages set type: a phone's
/// ([CivicThemeData.compactText]) and the wider window's
/// ([CivicThemeData.text]); [CivicTheme.textOf] picks by the window's width.
@immutable
final class CivicTextTheme with Diagnosticable {
  /// A ramp from its steps.
  const CivicTextTheme({
    required this.headingXL,
    required this.headingL,
    required this.headingM,
    required this.headingS,
    required this.body,
    required this.bodySmall,
    required this.label,
    required this.caption,
    required this.button,
    required this.code,
    this.capHeight = atkinsonCapHeight,
  });

  /// Civic's ramp in [color] with [secondary] for the quiet steps; [wide] for
  /// windows from [CivicLayout.medium] up.
  ///
  /// [typeface] sets the typeface and its cap height: [atkinson], Atkinson
  /// Hyperlegible Next, by default. Any surface that tells its letters apart
  /// keeps the look (a hyperlegible-class typeface, or one for a script Atkinson
  /// lacks); give its `capHeight` (or read it with `RawTypeface.fromAsset`)
  /// so words sit in the middle of a box. Codes keep Atkinson Hyperlegible
  /// Mono.
  ///
  /// Every step falls back on the typeface's own fallbacks, Civic's Noto Sans
  /// Arabic, then the families in [fontFamilyFallback] (a surface the app loads
  /// for a script the others lack, as Material's
  /// `ThemeData.fontFamilyFallback`).
  factory CivicTextTheme.standard({
    Color? color,
    @Deprecated('Use color. This was deprecated in civic_ui 4.1.0.') Color? ink,
    required Color secondary,
    bool wide = false,
    RawTypeface typeface = atkinson,
    List<String> fontFamilyFallback = const [],
  }) {
    assert(
      color != null || ink != null,
      'CivicTextTheme.standard needs color.',
    );
    color ??= ink!;
    // Each face by the name Flutter registers it by (a package's own under
    // its prefix), so the app's fallback families keep their own names.
    final family = typeface.fontFamily;
    final capHeight = typeface.capHeight ?? atkinsonCapHeight;
    final fallback = [
      ...typeface.fallback,
      civicFontFamily('NotoSansArabic'),
      ...fontFamilyFallback,
    ];
    TextStyle face(double size, double height, FontWeight weight, Color c) =>
        TextStyle(
          inherit: false,
          fontFamily: family,
          fontFamilyFallback: fallback,
          fontSize: size,
          height: height,
          fontWeight: weight,
          color: c,
          leadingDistribution: TextLeadingDistribution.even,
          textBaseline: TextBaseline.alphabetic,
          decoration: TextDecoration.none,
        );
    const bold = FontWeight.w700;
    const regular = FontWeight.w400;
    return CivicTextTheme(
      headingXL: face(wide ? 44 : 32, wide ? 1.12 : 1.16, bold, color),
      headingL: face(wide ? 34 : 27, 1.18, bold, color),
      headingM: face(wide ? 24 : 21, 1.25, bold, color),
      headingS: face(wide ? 19 : 18, 1.32, bold, color),
      body: face(wide ? 19 : 18, 1.45, regular, color),
      bodySmall: face(16, 1.4, regular, secondary),
      label: face(wide ? 19 : 18, 1.32, bold, color),
      caption: face(wide ? 19 : 17, 1.3, regular, secondary),
      button: face(wide ? 19 : 18, 1.2, bold, color),
      capHeight: capHeight,
      code: TextStyle(
        inherit: false,
        fontFamily: civicFontFamily('AtkinsonMono'),
        fontFamilyFallback: fontFamilyFallback.isEmpty
            ? null
            : fontFamilyFallback,
        fontSize: wide ? 22 : 20,
        height: 1.3,
        fontWeight: bold,
        color: color,
        letterSpacing: 1,
        leadingDistribution: TextLeadingDistribution.even,
        textBaseline: TextBaseline.alphabetic,
        decoration: TextDecoration.none,
      ),
    );
  }

  /// A page's question or its one title.
  final TextStyle headingXL;

  /// A page's title where it is not the question; a confirmation's title.
  final TextStyle headingL;

  /// A section of a page.
  final TextStyle headingM;

  /// A group inside a section; a row's title.
  final TextStyle headingS;

  /// What people read.
  final TextStyle body;

  /// What supports it: a row's second line, small print.
  final TextStyle bodySmall;

  /// Bold words that name what follows: a key in an answers summary, an
  /// error message, the answer chosen in an open list. A field's own label
  /// is in [body]'s weight, so the question over it reads first.
  final TextStyle label;

  /// A hint, a step count over a heading.
  final TextStyle caption;

  /// A button's words.
  final TextStyle button;

  /// A reference number or a code: every character told apart.
  final TextStyle code;

  /// The surface's capitals as a share of its size, which centres words in a
  /// box (`RawCapCenter`).
  final double capHeight;

  /// Atkinson Hyperlegible Next's [capHeight].
  static const double atkinsonCapHeight = 0.668;

  /// Atkinson Hyperlegible Next, Civic's surface, with its cap height: the
  /// default of [CivicTextTheme.standard] and [CivicThemeData.typeface].
  static const RawTypeface atkinson = RawTypeface(
    family: 'AtkinsonNext',
    package: civicFontPackage,
    capHeight: atkinsonCapHeight,
  );

  /// Fraunces, a serif Civic bundles for headings an app may choose
  /// ([CivicTextTheme.withHeadings]), at weights 600 and 700, with its cap height.
  static const RawTypeface fraunces = RawTypeface(
    family: 'Fraunces',
    package: civicFontPackage,
    capHeight: 0.7,
  );

  /// This ramp with the given steps changed.
  CivicTextTheme copyWith({
    TextStyle? headingXL,
    TextStyle? headingL,
    TextStyle? headingM,
    TextStyle? headingS,
    TextStyle? body,
    TextStyle? bodySmall,
    TextStyle? label,
    TextStyle? caption,
    TextStyle? button,
    TextStyle? code,
    double? capHeight,
  }) => CivicTextTheme(
    headingXL: headingXL ?? this.headingXL,
    headingL: headingL ?? this.headingL,
    headingM: headingM ?? this.headingM,
    headingS: headingS ?? this.headingS,
    body: body ?? this.body,
    bodySmall: bodySmall ?? this.bodySmall,
    label: label ?? this.label,
    caption: caption ?? this.caption,
    button: button ?? this.button,
    code: code ?? this.code,
    capHeight: capHeight ?? this.capHeight,
  );

  /// This ramp with every step's size times [fontSizeFactor] and, when
  /// given, its letters spaced [letterSpacing] apart: a bigger or a smaller
  /// type scale, as Material's `TextTheme.apply`.
  ///
  /// ```dart
  /// final big = CivicTextTheme.standard(color: text, secondary: grey).apply(fontSizeFactor: 1.2);
  /// ```
  CivicTextTheme apply({double fontSizeFactor = 1, double? letterSpacing}) {
    TextStyle s(TextStyle x) => x.copyWith(
      fontSize: (x.fontSize ?? 18) * fontSizeFactor,
      letterSpacing: letterSpacing,
    );
    return CivicTextTheme(
      headingXL: s(headingXL),
      headingL: s(headingL),
      headingM: s(headingM),
      headingS: s(headingS),
      body: s(body),
      bodySmall: s(bodySmall),
      label: s(label),
      caption: s(caption),
      button: s(button),
      code: s(code),
      capHeight: capHeight,
    );
  }

  /// This ramp with its four headings set in [typeface] at [weight], their
  /// letters [letterSpacing] apart and their lines [height] high (each as
  /// it was when not given); the text under them stay as they are.
  ///
  /// ```dart
  /// final serif = text.withHeadings(CivicTextTheme.fraunces, weight: FontWeight.w600);
  /// ```
  CivicTextTheme withHeadings(
    RawTypeface typeface, {
    FontWeight? weight,
    double? letterSpacing,
    double? height,
  }) {
    TextStyle s(TextStyle x) => x.copyWith(
      fontFamily: typeface.fontFamily,
      fontFamilyFallback: [...typeface.fallback, ...?x.fontFamilyFallback],
      fontWeight: weight,
      letterSpacing: letterSpacing,
      height: height,
    );
    return copyWith(
      headingXL: s(headingXL),
      headingL: s(headingL),
      headingM: s(headingM),
      headingS: s(headingS),
    );
  }

  /// Between [a] and [b], step by step.
  static CivicTextTheme lerp(CivicTextTheme a, CivicTextTheme b, double t) {
    if (identical(a, b)) return a;
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return CivicTextTheme(
      headingXL: s(a.headingXL, b.headingXL),
      headingL: s(a.headingL, b.headingL),
      headingM: s(a.headingM, b.headingM),
      headingS: s(a.headingS, b.headingS),
      body: s(a.body, b.body),
      bodySmall: s(a.bodySmall, b.bodySmall),
      label: s(a.label, b.label),
      caption: s(a.caption, b.caption),
      button: s(a.button, b.button),
      code: s(a.code, b.code),
      capHeight: a.capHeight + (b.capHeight - a.capHeight) * t,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CivicTextTheme &&
      other.headingXL == headingXL &&
      other.headingL == headingL &&
      other.headingM == headingM &&
      other.headingS == headingS &&
      other.body == body &&
      other.bodySmall == bodySmall &&
      other.label == label &&
      other.caption == caption &&
      other.button == button &&
      other.code == code &&
      other.capHeight == capHeight;

  @override
  int get hashCode => Object.hash(
    headingXL,
    headingL,
    headingM,
    headingS,
    body,
    bodySmall,
    label,
    caption,
    button,
    code,
    capHeight,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    for (final (name, style) in [
      ('headingXL', headingXL),
      ('headingL', headingL),
      ('headingM', headingM),
      ('headingS', headingS),
      ('body', body),
      ('bodySmall', bodySmall),
      ('label', label),
      ('caption', caption),
      ('button', button),
      ('code', code),
    ]) {
      properties.add(DiagnosticsProperty<TextStyle>(name, style));
    }
    properties.add(DoubleProperty('capHeight', capHeight));
  }
}

/// Civic's design tokens, as Flutter's `ThemeData`: immutable, with
/// [copyWith], [lerp] and value equality, and presets as named factories.
///
/// ```dart
/// final theme = CivicThemeData.light();
/// final mine = CivicThemeData.from(
///   brightness: Brightness.light,
///   action: const Color(0xFF00594C),
/// );
/// ```
@immutable
final class CivicThemeData with Diagnosticable {
  /// A theme from every token. Most apps take [CivicThemeData.light],
  /// [CivicThemeData.dark] or [CivicThemeData.from].
  CivicThemeData({
    required this.brightness,
    Color? scaffoldBackground,
    @Deprecated(
      'Use scaffoldBackground. This was deprecated in civic_ui 4.1.0.',
    )
    Color? ground,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.action,
    required this.onAction,
    required this.actionEdge,
    required this.secondaryFill,
    required this.onSecondary,
    required this.secondaryEdge,
    Color? floatingEdge,
    Color? destructiveEdge,
    Color? onDestructiveFill,
    Color? destructiveFill,
    Color? buttonEdge,
    Color? onButtonFill,
    Color? buttonFill,
    required this.danger,
    required this.onDanger,
    required this.dangerEdge,
    required this.success,
    required this.onSuccess,
    required this.border,
    required this.rule,
    required this.focus,
    required this.onFocus,
    required this.disabledFill,
    required this.tones,
    required this.text,
    required this.compactText,
    this.tapTargets = RawTapTargets.fallback,
    this.edge = const CivicEdge(),
    this.underline = const CivicUnderline(),
    this.fieldSide,
    this.noticeRule = 4,
    double? controlHeight,
    this.density = RawDensity.standard,
    this.tabForm = CivicTabForm.underlined,
    this.tagForm = CivicTagForm.tinted,
    this.measure = CivicLayout.readingWidth,
    this.spacing = RawSpacing.fallback,
    this.motion = CivicMotion.standard,
    this.glyphs = CivicGlyphs.roles,
    this.extensions = RawThemeExtensions.empty,
    this.typeface = CivicTextTheme.atkinson,
    RawShapeScheme? shapeScheme,
    this.primaryButtonStyle,
    this.secondaryButtonStyle,
    this.startButtonStyle,
    this.destructiveButtonStyle,
    this.iconButtonStyle,
    this.linkStyle,
    this.textFieldStyle,
    this.searchButtonStyle,
    this.selectStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.tabStyle,
    this.navigationStyle,
    this.topBarStyle,
    this.paginationStyle,
    this.listRowStyle,
    this.tagStyle,
    this.detailsStyle,
    this.tableStyle,
    this.summaryListStyle,
    this.timelineStyle,
    this.insetStyle,
    this.panelStyle,
    this.bannerStyle,
    this.errorSummaryStyle,
    this.dialogStyle,
    this.toastStyle,
    this.toggleStyle,
    this.chipStyle,
    this.sliderStyle,
    this.ratingStyle,
    this.calendarStyle,
    this.wheelPickerStyle,
    this.colorPickerStyle,
    this.kbdStyle,
    this.menuStyle,
    this.popoverStyle,
    this.tooltipStyle,
    this.sheetStyle,
    this.commandPaletteStyle,
    this.cardStyle,
    this.accordionStyle,
    this.stepIndicatorStyle,
    this.pageDotsStyle,
    this.carouselStyle,
    this.scrollAreaStyle,
    this.splitViewStyle,
    this.reorderableListStyle,
    this.swipeActionsStyle,
    this.treeStyle,
    this.avatarStyle,
    this.badgeStyle,
    this.imageStyle,
    this.keyFigureStyle,
    this.spinnerStyle,
    this.progressBarStyle,
    this.skeletonStyle,
    this.meterStyle,
    this.chartStyle,
    this.pieChartStyle,
    this.pullToRefreshStyle,
    this.actionBarStyle,
    this.sectionHeaderStyle,
    this.pageHeadingStyle,
    this.amountStyle,
    this.emptyStateStyle,
    this.listGroupStyle,
    this.breadcrumbsStyle,
    this.backLinkStyle,
    this.fileUploadStyle,
    this.fieldsetStyle,
    this.dividerStyle,
  }) : assert(
         (scaffoldBackground ?? ground) != null,
         'CivicThemeData needs scaffoldBackground.',
       ),
       scaffoldBackground =
           scaffoldBackground ?? ground ?? const Color(0x00000000),
       shapeScheme = shapeScheme ?? defaultShapeScheme,
       buttonFill = buttonFill ?? action,
       onButtonFill = onButtonFill ?? onAction,
       buttonEdge = buttonEdge ?? actionEdge,
       destructiveFill = destructiveFill ?? danger,
       onDestructiveFill = onDestructiveFill ?? onDanger,
       destructiveEdge = destructiveEdge ?? dangerEdge,
       floatingEdge = floatingEdge ?? rule,
       _ownControlHeight = controlHeight;

  /// Civic in light mode: white cards on a cool blue-grey background, text colour words, one
  /// blue for action. An app's own action colour is [CivicThemeData.from]'s
  /// or [CivicThemeData.fromPalette]'s.
  factory CivicThemeData.light() =>
      CivicThemeData.from(brightness: Brightness.light);

  /// Civic in dark mode, designed: slate cards on a deeper background, light words,
  /// a light-blue action for links and marks; a solid button takes the
  /// action's hue deep enough to carry white words.
  factory CivicThemeData.dark() =>
      CivicThemeData.from(brightness: Brightness.dark);

  /// Civic in [palette] by [brightness]: [defaultPalette] is Civic's blue.
  /// An app's own palette names, for that brightness
  /// ([RawNamedPalette.swatchesFor]), its action colour, then as many as it
  /// gives of the background pages stand on, the page (cards, fields and lists)
  /// and the text, each drawn as given. Civic's errors, successes and focus
  /// plate stay its own.
  ///
  /// ```dart
  /// const harbour = RawNamedPalette(
  ///   id: 'harbour',
  ///   label: 'Harbour',
  ///   swatches: [Color(0xFF00596B)],
  ///   darkSwatches: [Color(0xFF66C8DA)],
  /// );
  /// final day = CivicThemeData.fromPalette(harbour, Brightness.light);
  /// ```
  factory CivicThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness,
  ) {
    if (palette == defaultPalette) {
      return CivicThemeData.from(brightness: brightness);
    }
    final swatches = palette.swatchesFor(brightness);
    final made = CivicThemeData.from(
      brightness: brightness,
      action: swatches.first,
    );
    if (swatches.length == 1) return made;
    return made.copyWith(
      scaffoldBackground: swatches[1],
      background: swatches.length > 2 ? swatches[2] : null,
      textPrimary: swatches.length > 3 ? swatches[3] : null,
    );
  }

  /// Civic's own palette, its blue, as a [RawNamedPalette]: the first entry
  /// of an app's palette picker beside its own ([CivicPaletteSwatch] draws
  /// any), and what [CivicHost] and [CivicApp] use when given no palette.
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'civic',
    label: 'Civic',
    swatches: [Color(0xFF0F4C81)],
    darkSwatches: [Color(0xFF7DB8F2)],
  );

  /// Civic from an app's own colours: [action] for buttons and links,
  /// [danger] for errors, [success] for what went well, [focus] for the
  /// focus plate; and its own typeface ([typeface], see
  /// [CivicTextTheme.standard]).
  ///
  /// Each colour is drawn as given: on the page and its background as words, on a
  /// solid button's surface, with white or Civic's deep text colour on it, whichever
  /// reads better ([RawPalette.mostReadable]). Civic's own read plainly on the
  /// page; an app picks its own to read as well. In dark mode Civic's
  /// own blue and red deepen on a button's surface to carry white words, an
  /// app's stand as given ([buttonFill], [destructiveFill]).
  ///
  /// [fontFamilyFallback] names the families every step of both ramps falls
  /// back on after Civic's own (see [CivicTextTheme.standard]).
  ///
  /// [shapeScheme] gives an app's shapes, drawn as given.
  factory CivicThemeData.from({
    required Brightness brightness,
    Color? action,
    Color? danger,
    Color? success,
    Color? focus,
    RawTypeface typeface = CivicTextTheme.atkinson,
    List<String> fontFamilyFallback = const [],
    RawShapeScheme? shapeScheme,
  }) {
    final dark = brightness == Brightness.dark;
    final ink = dark ? const Color(0xFFF1F3F5) : const Color(0xFF0C1116);
    final secondary = dark ? const Color(0xFFB8C0C7) : const Color(0xFF474F57);
    final page = dark ? const Color(0xFF151B20) : const Color(0xFFFFFFFF);
    // The ground pages stand on: a cool blue-grey by day, the deepest slate
    // by night; cards, fields and lists stand on it in the page's colour.
    final scaffoldBackground = dark
        ? const Color(0xFF0B0F12)
        : const Color(0xFFECF0F4);
    // Civic's own tones: deep by day and light by night, plain to read on the
    // page and its ground.
    final act =
        action ?? (dark ? const Color(0xFF7DB8F2) : const Color(0xFF0F4C81));
    final onAct = _onColor(act);
    final err =
        danger ?? (dark ? const Color(0xFFFF9A8F) : const Color(0xFFA11207));
    final ok =
        success ?? (dark ? const Color(0xFF7FD6A2) : const Color(0xFF045D33));
    const onPlate = Color(0xFF0C1116);
    final plate = focus ?? const Color(0xFFFFD21F);
    // A solid button's face: by day the action itself; by night Civic's own
    // light blue (and red) for words deepen on a face to carry white words,
    // an app's colour stands as given.
    final (buttonFill, onButtonFill, buttonEdge) = !dark
        ? (act, onAct, _edgeOf(act, dark))
        : action == null
        ? (
            const Color(0xFF006FCE),
            const Color(0xFFFFFFFF),
            const Color(0xFF004B8C),
          )
        : (act, onAct, _edgeOf(act, dark));
    final (destructiveFill, onDestructiveFill, destructiveEdge) = !dark
        ? (err, _onColor(err), _edgeOf(err, dark))
        : danger == null
        ? (
            const Color(0xFFDC1905),
            const Color(0xFFFFFFFF),
            const Color(0xFF961103),
          )
        : (err, _onColor(err), _edgeOf(err, dark));
    // A secondary button's face: the action's own tint, no stroke round it.
    final tint = Color.alphaBlend(
      act.withValues(alpha: dark ? 0.2 : 0.13),
      page,
    );
    return CivicThemeData(
      brightness: brightness,
      scaffoldBackground: scaffoldBackground,
      background: page,
      surface: dark ? const Color(0xFF1E262C) : const Color(0xFFF0F2F4),
      textPrimary: ink,
      textSecondary: secondary,
      textDisabled: dark ? const Color(0xFF7D868E) : const Color(0xFF6B7178),
      action: act,
      onAction: onAct,
      actionEdge: _edgeOf(act, dark),
      // The secondary button: a face of the action's tint with its words in
      // the action colour, on a deeper tint's edge: a button by its shape,
      // its seat and its edge, as the primary is, quieter than it, and never
      // a box drawn round words (no stroke) nor a link (it has a face).
      secondaryFill: tint,
      onSecondary: act,
      secondaryEdge: Color.alphaBlend(
        act.withValues(alpha: dark ? 0.45 : 0.4),
        page,
      ),
      danger: err,
      onDanger: _onColor(err),
      dangerEdge: _edgeOf(err, dark),
      success: ok,
      onSuccess: _onColor(ok),
      buttonFill: buttonFill,
      onButtonFill: onButtonFill,
      buttonEdge: buttonEdge,
      destructiveFill: destructiveFill,
      onDestructiveFill: onDestructiveFill,
      destructiveEdge: destructiveEdge,
      border: dark ? const Color(0xFFC9D0D6) : const Color(0xFF0C1116),
      rule: dark ? const Color(0xFF3F484F) : const Color(0xFFB4B8BC),
      // By night a floating surface's hairline is lighter than the rows' rule,
      // so it carries the surface on the dark ground.
      floatingEdge: dark ? const Color(0xFF667077) : const Color(0xFFB4B8BC),
      focus: plate,
      onFocus: onPlate,
      disabledFill: dark ? const Color(0xFF222A30) : const Color(0xFFE3E5E7),
      tones: dark ? _darkTones : _lightTones,
      text: CivicTextTheme.standard(
        color: ink,
        secondary: secondary,
        wide: true,
        typeface: typeface,
        fontFamilyFallback: fontFamilyFallback,
      ),
      compactText: CivicTextTheme.standard(
        color: ink,
        secondary: secondary,
        typeface: typeface,
        fontFamilyFallback: fontFamilyFallback,
      ),
      shapeScheme: shapeScheme,
      typeface: typeface,
    );
  }

  static const Map<CivicTone, (Color, Color)> _lightTones = {
    CivicTone.neutral: (Color(0xFFE8EAEC), Color(0xFF2E3338)),
    CivicTone.info: (Color(0xFFDCE9F6), Color(0xFF0B3B66)),
    CivicTone.success: (Color(0xFFD9EFE2), Color(0xFF0A4D2A)),
    CivicTone.warning: (Color(0xFFFFF1B8), Color(0xFF5C4300)),
    CivicTone.error: (Color(0xFFF7DCD8), Color(0xFF7A1209)),
  };

  static const Map<CivicTone, (Color, Color)> _darkTones = {
    CivicTone.neutral: (Color(0xFF2A3238), Color(0xFFE1E5E8)),
    CivicTone.info: (Color(0xFF15324E), Color(0xFFADD4FF)),
    CivicTone.success: (Color(0xFF123A26), Color(0xFFB4EBC9)),
    CivicTone.warning: (Color(0xFF3D3104), Color(0xFFFFE58A)),
    CivicTone.error: (Color(0xFF4A1612), Color(0xFFFFC7C0)),
  };

  /// The text on a surface of [c]: white or the deep text colour, whichever reads
  /// better.
  static Color _onColor(Color c) => RawPalette.mostReadable(
    const [Color(0xFFFFFFFF), Color(0xFF0A1A2B)],
    on: [c],
  );

  /// The solid edge under a button of [c]: darker in light mode, deeper in dark mode.
  static Color _edgeOf(Color c, bool dark) {
    final hsl = HSLColor.fromColor(c);
    // By night a light face stands on a deep, quieter edge: darker than the
    // face and less saturated, never a brighter line under it, yet apart
    // from the night page, so the base still reads.
    return hsl
        .withLightness((hsl.lightness * (dark ? 0.55 : 0.68)).clamp(0, 1))
        .withSaturation((hsl.saturation * (dark ? 0.7 : 1)).clamp(0, 1))
        .toColor();
  }

  /// Light or dark.
  final Brightness brightness;

  /// The background pages stand on, behind their cards: a cool blue-grey in
  /// light mode, the deepest slate in dark mode.
  final Color scaffoldBackground;

  /// The same as [scaffoldBackground].
  @Deprecated('Use scaffoldBackground. This was deprecated in civic_ui 4.1.0.')
  Color get ground => scaffoldBackground;

  /// The hairline between the rows of a card: the [rule], halfway to the
  /// card's surface, so rows read as one card and never as boxes.
  Color get hairline => Color.lerp(rule, background, 0.5)!;

  /// A card's, a field's, a list's and a dialog's surface, on the [scaffoldBackground].
  final Color background;

  /// The band a part sinks into: a pressed row, a hint's well, the inset.
  final Color surface;

  /// Words people read, and every field's and box's text colour.
  final Color textPrimary;

  /// Hints, captions and second lines: quieter than [textPrimary], still
  /// plain to read on the page.
  final Color textSecondary;

  /// Words of a part that cannot be used now.
  final Color textDisabled;

  /// The one colour for action: buttons and links. In dark mode a solid
  /// button's surface is this hue deepened to carry white words.
  final Color action;

  /// Words on [action].
  final Color onAction;

  /// The solid edge under an action button in light mode, which a press sinks
  /// onto.
  final Color actionEdge;

  /// A secondary button's surface.
  final Color secondaryFill;

  /// Words on [secondaryFill].
  final Color onSecondary;

  /// The solid edge under a secondary button.
  final Color secondaryEdge;

  /// A solid button's surface: [action] in light mode; in dark mode Civic's own is its blue
  /// deepened to carry white words. An app's colour is drawn as given.
  final Color buttonFill;

  /// Words on [buttonFill].
  final Color onButtonFill;

  /// The solid edge under a solid button, which a press sinks onto.
  final Color buttonEdge;

  /// A destructive button's surface: [danger] in light mode; in dark mode Civic's own is
  /// its red deepened to carry white words.
  final Color destructiveFill;

  /// Words on [destructiveFill].
  final Color onDestructiveFill;

  /// The solid edge under a destructive button.
  final Color destructiveEdge;

  /// The hairline round a surface that floats over the page (an open list, a
  /// menu, a popover, a dialog, a sheet): the [rule] in light mode; in dark mode
  /// Civic's is lighter, so the edge carries the surface on the dark background.
  final Color floatingEdge;

  /// Errors: their words, their rule, a destructive button's surface.
  final Color danger;

  /// Words on [danger].
  final Color onDanger;

  /// The solid edge under a destructive button.
  final Color dangerEdge;

  /// What went well: a confirmation panel, a success notice's rule.
  final Color success;

  /// Words on [success].
  final Color onSuccess;

  /// A field's and a box's 2 pt edge.
  final Color border;

  /// A hairline between rows and sections.
  final Color rule;

  /// The focus plate: what floods a focused part.
  final Color focus;

  /// The dark text colour used for words on the focus plate.
  final Color onFocus;

  /// The bar beneath the focus plate uses the same text colour in both themes.
  Color get focusBar => onFocus;

  /// A part's surface when it cannot be used.
  final Color disabledFill;

  /// Each tone's background and words, for tags and statuses.
  final Map<CivicTone, (Color, Color)> tones;

  /// The type ramp from [CivicLayout.medium] up.
  final CivicTextTheme text;

  /// The type ramp of a phone.
  final CivicTextTheme compactText;

  /// A page's heading on a phone's ramp: what a page that has only the
  /// theme writes (`Text(title, style: t.h1)`). One that knows its window
  /// reads `context.civicText.headingXL`, which grows from 600 wide.
  TextStyle get h1 => compactText.headingXL;

  /// Body words on a phone's ramp, as [h1] is the heading;
  /// `context.civicText.body` follows the window.
  TextStyle get body => compactText.body;

  /// The minimums a tap reaches: ui_core's 40 for a finger, 24 for a pointer
  /// by default. An app's own are drawn as given, smaller ones too (as
  /// Material's `MaterialTapTargetSize.shrinkWrap`).
  final RawTapTargets tapTargets;

  /// The solid edge Civic's buttons stand on: 4 deep by default, [CivicEdge.flat]
  /// for none. A part's style's `depth` wins over its depth.
  final CivicEdge edge;

  /// How links are underlined: Civic's always shows the line, 1.2 at rest and
  /// 3 under a pointer.
  final CivicUnderline underline;

  /// The edge of a field's well (a text field, a select, a date input, a
  /// search field); null: Civic's, 2 wide in [border]. A part's style's
  /// `side` wins over it.
  final BorderSide? fieldSide;

  /// How wide the rule is that a hint, a warning, an inset, an error summary
  /// and a field in error stand on, in their tone's colour: Civic's 4.
  final double noticeRule;

  /// How roomy the controls stand: each step of its vertical takes 4 from
  /// (or adds 4 to) a control's 48 and a radio's or a checkbox's 40, each
  /// step of its horizontal 2 from a button's, a tab's and a chip's padding
  /// at either side. Civic's own: [RawDensity.standard]. The tap targets
  /// ([tapTargets]) stand as they are.
  final RawDensity density;

  /// How a tab bar shows its tabs: Civic's underlined links, or boxed in a
  /// row with the chosen one filled ([CivicTabForm]).
  final CivicTabForm tabForm;

  /// How a tag shows its tone: Civic's tint with the tone's words on it, or
  /// solid in the tone's text colour ([CivicTagForm]).
  final CivicTagForm tagForm;

  /// A control's height: a field's, a button's (its edge included), a
  /// select's, a row's least. An app's height is drawn as given (a part's
  /// style's `minimumSize` or `fixedSize` wins over it); null takes Civic's
  /// 48 at [density], a step at a time. A target under the base keeps the
  /// minimum's space to a tap ([tapTargets]).
  double get controlHeight =>
      _ownControlHeight ?? density.height(CivicMetrics.controlHeight);

  final double? _ownControlHeight;

  /// A radio's and a checkbox's box at [density]: Civic's 40 a step at a
  /// time.
  double get choiceBox => density.height(CivicMetrics.box);

  /// The longest measure of a page's words and fields: Civic's 640, about 70
  /// characters of body text.
  final double measure;

  /// The spacing scale the parts under the theme read ([RawSpacingScope]):
  /// ui_core's 4 pt grid.
  final RawSpacing spacing;

  /// How Civic's parts move: [CivicMotion.standard], critically damped
  /// springs; [CivicMotion.none] lands every change at once.
  final CivicMotion motion;

  /// The glyphs Civic's parts draw by role (close, the chevrons, check, the
  /// sort marks, ...): [CivicGlyphs.roles], Lucide's. [copyWith] lays an
  /// app's roles over them.
  final RawGlyphs glyphs;

  /// An app's own tokens on the theme, found by type
  /// (`theme.extensions.get<BrandTokens>()`), lerped with it.
  final RawThemeExtensions extensions;

  /// The surface the ramps set words in, with its cap height: Atkinson
  /// Hyperlegible Next. [CivicTheme] installs it in a [RawTypefaceScope], so a
  /// part centres words on its capitals.
  final RawTypeface typeface;

  /// Civic's shapes: its corner steps, as given. A bar, a badge and a
  /// sheet's handle take extra small; a button, a tag, a tooltip, a menu and
  /// an open list small; a card, a dialog and a sheet medium; large and extra
  /// large are an app's, for a part it rounds further. Civic's own fields,
  /// selects, rows, table cells and notices are square and its radios,
  /// switches and avatars round; a part's style changes any of them.
  ///
  /// ```dart
  /// CivicThemeData.light().copyWith(shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(corners: CivicThemeData.defaultShapeScheme.corners.copyWith(medium: 4)))
  /// ```
  final RawShapeScheme shapeScheme;

  /// Civic's own shapes: round corners of 2, 4, 8, 12 and 16.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 2,
      small: 4,
      medium: 8,
      large: 12,
      extraLarge: 16,
    ),
  );

  /// [CivicButton]'s component theme: the page's one action.
  final CivicStyle? primaryButtonStyle;

  /// [CivicButton.secondary]'s component theme, and the file upload's button's.
  final CivicStyle? secondaryButtonStyle;

  /// [CivicButton.start]'s component theme.
  final CivicStyle? startButtonStyle;

  /// The component theme of a [CivicButton] with `isDestructiveAction`.
  final CivicStyle? destructiveButtonStyle;

  /// [CivicIconButton]'s component theme.
  final CivicStyle? iconButtonStyle;

  /// [CivicLink]'s and [CivicBackLink]'s component theme, and the links of
  /// [CivicBreadcrumbs].
  final CivicStyle? linkStyle;

  /// [CivicTextField]'s component theme, and the boxes of [CivicDateInput],
  /// [CivicPasswordField], [CivicSearchField] and [CivicCombobox].
  final CivicStyle? textFieldStyle;

  /// [CivicSearchField]'s search button's component theme.
  final CivicStyle? searchButtonStyle;

  /// [CivicSelect]'s component theme.
  final CivicStyle? selectStyle;

  /// [CivicCheckbox]'s component theme.
  final CivicStyle? checkboxStyle;

  /// [CivicRadio]'s component theme.
  final CivicStyle? radioStyle;

  /// [CivicSwitch]'s component theme.
  final CivicStyle? switchStyle;

  /// [CivicTabBar]'s component theme.
  final CivicStyle? tabStyle;

  /// [CivicNavigationBar]'s and [CivicSideNavigation]'s component theme.
  final CivicStyle? navigationStyle;

  /// [CivicTopBar]'s component theme.
  final CivicStyle? topBarStyle;

  /// [CivicPagination]'s page numbers' component theme.
  final CivicStyle? paginationStyle;

  /// [CivicListRow]'s component theme.
  final CivicStyle? listRowStyle;

  /// [CivicTag]'s component theme.
  final CivicStyle? tagStyle;

  /// [CivicDetails]'s component theme.
  final CivicStyle? detailsStyle;

  /// [CivicTable]'s component theme.
  final CivicStyle? tableStyle;

  /// [CivicSummaryList]'s and [CivicSummaryCard]'s component theme.
  final CivicStyle? summaryListStyle;

  /// [CivicTimeline]'s component theme.
  final CivicStyle? timelineStyle;

  /// [CivicInset]'s and [CivicWarning]'s component theme.
  final CivicStyle? insetStyle;

  /// [CivicConfirmationPanel]'s component theme.
  final CivicStyle? panelStyle;

  /// [CivicNotificationBanner]'s component theme.
  final CivicStyle? bannerStyle;

  /// [CivicErrorSummary]'s component theme.
  final CivicStyle? errorSummaryStyle;

  /// [CivicDialog]'s component theme.
  final CivicStyle? dialogStyle;

  /// The toast's component theme ([CivicToast]).
  final CivicStyle? toastStyle;

  /// [CivicToggleGroup]'s and [CivicSegmentedControl]'s component theme.
  final CivicStyle? toggleStyle;

  /// [CivicChip]'s component theme.
  final CivicStyle? chipStyle;

  /// [CivicSlider]'s and [CivicRangeSlider]'s component theme.
  final CivicStyle? sliderStyle;

  /// [CivicRating]'s component theme.
  final CivicStyle? ratingStyle;

  /// [CivicCalendar]'s component theme, and the calendar a [CivicDatePicker] or a [CivicDateRangePicker] opens.
  final CivicStyle? calendarStyle;

  /// [CivicWheelPicker]'s component theme.
  final CivicStyle? wheelPickerStyle;

  /// [CivicColorPicker]'s component theme.
  final CivicStyle? colorPickerStyle;

  /// [CivicKbd]'s component theme.
  final CivicStyle? kbdStyle;

  /// [CivicMenu]'s and [CivicSplitButton]'s menu: its panel and rows.
  final CivicStyle? menuStyle;

  /// [CivicPopover]'s component theme.
  final CivicStyle? popoverStyle;

  /// [CivicTooltip]'s component theme.
  final CivicStyle? tooltipStyle;

  /// The sheets' component theme: [showCivicBottomSheet], [showCivicSideSheet] and [showCivicActionSheet].
  final CivicStyle? sheetStyle;

  /// [showCivicCommandPalette]'s component theme.
  final CivicStyle? commandPaletteStyle;

  /// [CivicCard]'s component theme.
  final CivicStyle? cardStyle;

  /// [CivicAccordion]'s component theme.
  final CivicStyle? accordionStyle;

  /// [CivicStepIndicator]'s component theme.
  final CivicStyle? stepIndicatorStyle;

  /// [CivicPageDots]'s component theme.
  final CivicStyle? pageDotsStyle;

  /// [CivicCarousel]'s component theme.
  final CivicStyle? carouselStyle;

  /// [CivicScrollArea]'s component theme.
  final CivicStyle? scrollAreaStyle;

  /// [CivicSplitView]'s component theme.
  final CivicStyle? splitViewStyle;

  /// [CivicReorderableList]'s component theme.
  final CivicStyle? reorderableListStyle;

  /// [CivicSwipeActions]'s component theme.
  final CivicStyle? swipeActionsStyle;

  /// [CivicTree]'s component theme.
  final CivicStyle? treeStyle;

  /// [CivicAvatar] and [CivicAvatarGroup]'s component theme.
  final CivicStyle? avatarStyle;

  /// [CivicBadge]'s component theme.
  final CivicStyle? badgeStyle;

  /// [CivicImage]'s component theme.
  final CivicStyle? imageStyle;

  /// [CivicKeyFigure]'s component theme.
  final CivicStyle? keyFigureStyle;

  /// [CivicSpinner]'s component theme.
  final CivicStyle? spinnerStyle;

  /// [CivicProgressBar]'s component theme.
  final CivicStyle? progressBarStyle;

  /// [CivicSkeleton]'s component theme.
  final CivicStyle? skeletonStyle;

  /// [CivicMeter]'s component theme.
  final CivicStyle? meterStyle;

  /// [CivicLineChart], [CivicBarChart], [CivicAreaChart] and [CivicSparkline]'s component theme.
  final CivicStyle? chartStyle;

  /// [CivicPieChart]'s component theme.
  final CivicStyle? pieChartStyle;

  /// [CivicPullToRefresh]'s component theme.
  final CivicStyle? pullToRefreshStyle;

  /// [CivicActionBar]'s component theme.
  final CivicStyle? actionBarStyle;

  /// [CivicSectionHeader]'s component theme.
  final CivicStyle? sectionHeaderStyle;

  /// [CivicPageHeading]'s component theme.
  final CivicStyle? pageHeadingStyle;

  /// [CivicAmount]'s component theme.
  final CivicStyle? amountStyle;

  /// [CivicEmptyState]'s component theme.
  final CivicStyle? emptyStateStyle;

  /// [CivicListGroup]'s component theme.
  final CivicStyle? listGroupStyle;

  /// [CivicBreadcrumbs]' trail (its links take [linkStyle])'s component theme.
  final CivicStyle? breadcrumbsStyle;

  /// [CivicBackLink] (over [linkStyle])'s component theme.
  final CivicStyle? backLinkStyle;

  /// [CivicFileUpload]'s component theme.
  final CivicStyle? fileUploadStyle;

  /// [CivicFieldset]'s component theme.
  final CivicStyle? fieldsetStyle;

  /// the dividers: [CivicRadioDivider], [CivicMenuDivider] and [CivicSectionBreak]'s component theme.
  final CivicStyle? dividerStyle;

  /// Whether this is the night theme.
  bool get isDark => brightness == Brightness.dark;

  /// [tone]'s background and words.
  (Color, Color) toneOf(CivicTone tone) => tones[tone]!;

  /// This theme with [change] made to its text, on a phone's ramp
  /// ([compactText]) and a wider window's ([text]) alike.
  ///
  /// ```dart
  /// final big = theme.mapText((text) => text.apply(fontSizeFactor: 1.2));
  /// ```
  CivicThemeData mapText(CivicTextTheme Function(CivicTextTheme text) change) =>
      copyWith(text: change(text), compactText: change(compactText));

  /// This theme with the given tokens changed.
  CivicThemeData copyWith({
    Brightness? brightness,
    Color? scaffoldBackground,
    @Deprecated(
      'Use scaffoldBackground. This was deprecated in civic_ui 4.1.0.',
    )
    Color? ground,
    Color? background,
    Color? surface,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? action,
    Color? onAction,
    Color? actionEdge,
    Color? secondaryFill,
    Color? onSecondary,
    Color? secondaryEdge,
    Color? buttonFill,
    Color? onButtonFill,
    Color? buttonEdge,
    Color? destructiveFill,
    Color? onDestructiveFill,
    Color? destructiveEdge,
    Color? floatingEdge,
    Color? danger,
    Color? onDanger,
    Color? dangerEdge,
    Color? success,
    Color? onSuccess,
    Color? border,
    Color? rule,
    Color? focus,
    Color? onFocus,
    Color? disabledFill,
    Map<CivicTone, (Color, Color)>? tones,
    CivicTextTheme? text,
    CivicTextTheme? compactText,
    RawTapTargets? tapTargets,
    CivicEdge? edge,
    CivicUnderline? underline,
    BorderSide? fieldSide,
    double? noticeRule,
    double? controlHeight,
    RawDensity? density,
    CivicTabForm? tabForm,
    CivicTagForm? tagForm,
    double? measure,
    RawSpacing? spacing,
    CivicMotion? motion,
    RawGlyphs? glyphs,
    RawThemeExtensions? extensions,
    RawTypeface? typeface,
    RawShapeScheme? shapeScheme,
    CivicStyle? primaryButtonStyle,
    CivicStyle? secondaryButtonStyle,
    CivicStyle? startButtonStyle,
    CivicStyle? destructiveButtonStyle,
    CivicStyle? iconButtonStyle,
    CivicStyle? linkStyle,
    CivicStyle? textFieldStyle,
    CivicStyle? searchButtonStyle,
    CivicStyle? selectStyle,
    CivicStyle? checkboxStyle,
    CivicStyle? radioStyle,
    CivicStyle? switchStyle,
    CivicStyle? tabStyle,
    CivicStyle? navigationStyle,
    CivicStyle? topBarStyle,
    CivicStyle? paginationStyle,
    CivicStyle? listRowStyle,
    CivicStyle? tagStyle,
    CivicStyle? detailsStyle,
    CivicStyle? tableStyle,
    CivicStyle? summaryListStyle,
    CivicStyle? timelineStyle,
    CivicStyle? insetStyle,
    CivicStyle? panelStyle,
    CivicStyle? bannerStyle,
    CivicStyle? errorSummaryStyle,
    CivicStyle? dialogStyle,
    CivicStyle? toastStyle,
    CivicStyle? toggleStyle,
    CivicStyle? chipStyle,
    CivicStyle? sliderStyle,
    CivicStyle? ratingStyle,
    CivicStyle? calendarStyle,
    CivicStyle? wheelPickerStyle,
    CivicStyle? colorPickerStyle,
    CivicStyle? kbdStyle,
    CivicStyle? menuStyle,
    CivicStyle? popoverStyle,
    CivicStyle? tooltipStyle,
    CivicStyle? sheetStyle,
    CivicStyle? commandPaletteStyle,
    CivicStyle? cardStyle,
    CivicStyle? accordionStyle,
    CivicStyle? stepIndicatorStyle,
    CivicStyle? pageDotsStyle,
    CivicStyle? carouselStyle,
    CivicStyle? scrollAreaStyle,
    CivicStyle? splitViewStyle,
    CivicStyle? reorderableListStyle,
    CivicStyle? swipeActionsStyle,
    CivicStyle? treeStyle,
    CivicStyle? avatarStyle,
    CivicStyle? badgeStyle,
    CivicStyle? imageStyle,
    CivicStyle? keyFigureStyle,
    CivicStyle? spinnerStyle,
    CivicStyle? progressBarStyle,
    CivicStyle? skeletonStyle,
    CivicStyle? meterStyle,
    CivicStyle? chartStyle,
    CivicStyle? pieChartStyle,
    CivicStyle? pullToRefreshStyle,
    CivicStyle? actionBarStyle,
    CivicStyle? sectionHeaderStyle,
    CivicStyle? pageHeadingStyle,
    CivicStyle? amountStyle,
    CivicStyle? emptyStateStyle,
    CivicStyle? listGroupStyle,
    CivicStyle? breadcrumbsStyle,
    CivicStyle? backLinkStyle,
    CivicStyle? fileUploadStyle,
    CivicStyle? fieldsetStyle,
    CivicStyle? dividerStyle,
  }) {
    return CivicThemeData(
      brightness: brightness ?? this.brightness,
      scaffoldBackground:
          scaffoldBackground ?? ground ?? this.scaffoldBackground,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      action: action ?? this.action,
      onAction: onAction ?? this.onAction,
      actionEdge: actionEdge ?? this.actionEdge,
      secondaryFill: secondaryFill ?? this.secondaryFill,
      onSecondary: onSecondary ?? this.onSecondary,
      secondaryEdge: secondaryEdge ?? this.secondaryEdge,
      buttonFill: buttonFill ?? this.buttonFill,
      onButtonFill: onButtonFill ?? this.onButtonFill,
      buttonEdge: buttonEdge ?? this.buttonEdge,
      destructiveFill: destructiveFill ?? this.destructiveFill,
      onDestructiveFill: onDestructiveFill ?? this.onDestructiveFill,
      destructiveEdge: destructiveEdge ?? this.destructiveEdge,
      floatingEdge: floatingEdge ?? this.floatingEdge,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      dangerEdge: dangerEdge ?? this.dangerEdge,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      border: border ?? this.border,
      rule: rule ?? this.rule,
      focus: focus ?? this.focus,
      onFocus: onFocus ?? this.onFocus,
      disabledFill: disabledFill ?? this.disabledFill,
      tones: tones ?? this.tones,
      text: text ?? this.text,
      compactText: compactText ?? this.compactText,
      tapTargets: tapTargets ?? this.tapTargets,
      edge: edge ?? this.edge,
      underline: underline ?? this.underline,
      fieldSide: fieldSide ?? this.fieldSide,
      noticeRule: noticeRule ?? this.noticeRule,
      controlHeight: controlHeight ?? _ownControlHeight,
      density: density ?? this.density,
      tabForm: tabForm ?? this.tabForm,
      tagForm: tagForm ?? this.tagForm,
      measure: measure ?? this.measure,
      spacing: spacing ?? this.spacing,
      motion: motion ?? this.motion,
      glyphs: this.glyphs.merge(glyphs),
      extensions: extensions ?? this.extensions,
      typeface: typeface ?? this.typeface,
      shapeScheme: shapeScheme ?? this.shapeScheme,
      primaryButtonStyle: primaryButtonStyle ?? this.primaryButtonStyle,
      secondaryButtonStyle: secondaryButtonStyle ?? this.secondaryButtonStyle,
      startButtonStyle: startButtonStyle ?? this.startButtonStyle,
      destructiveButtonStyle:
          destructiveButtonStyle ?? this.destructiveButtonStyle,
      iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
      linkStyle: linkStyle ?? this.linkStyle,
      textFieldStyle: textFieldStyle ?? this.textFieldStyle,
      searchButtonStyle: searchButtonStyle ?? this.searchButtonStyle,
      selectStyle: selectStyle ?? this.selectStyle,
      checkboxStyle: checkboxStyle ?? this.checkboxStyle,
      radioStyle: radioStyle ?? this.radioStyle,
      switchStyle: switchStyle ?? this.switchStyle,
      tabStyle: tabStyle ?? this.tabStyle,
      navigationStyle: navigationStyle ?? this.navigationStyle,
      topBarStyle: topBarStyle ?? this.topBarStyle,
      paginationStyle: paginationStyle ?? this.paginationStyle,
      listRowStyle: listRowStyle ?? this.listRowStyle,
      tagStyle: tagStyle ?? this.tagStyle,
      detailsStyle: detailsStyle ?? this.detailsStyle,
      tableStyle: tableStyle ?? this.tableStyle,
      summaryListStyle: summaryListStyle ?? this.summaryListStyle,
      timelineStyle: timelineStyle ?? this.timelineStyle,
      insetStyle: insetStyle ?? this.insetStyle,
      panelStyle: panelStyle ?? this.panelStyle,
      bannerStyle: bannerStyle ?? this.bannerStyle,
      errorSummaryStyle: errorSummaryStyle ?? this.errorSummaryStyle,
      dialogStyle: dialogStyle ?? this.dialogStyle,
      toastStyle: toastStyle ?? this.toastStyle,
      toggleStyle: toggleStyle ?? this.toggleStyle,
      chipStyle: chipStyle ?? this.chipStyle,
      sliderStyle: sliderStyle ?? this.sliderStyle,
      ratingStyle: ratingStyle ?? this.ratingStyle,
      calendarStyle: calendarStyle ?? this.calendarStyle,
      wheelPickerStyle: wheelPickerStyle ?? this.wheelPickerStyle,
      colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
      kbdStyle: kbdStyle ?? this.kbdStyle,
      menuStyle: menuStyle ?? this.menuStyle,
      popoverStyle: popoverStyle ?? this.popoverStyle,
      tooltipStyle: tooltipStyle ?? this.tooltipStyle,
      sheetStyle: sheetStyle ?? this.sheetStyle,
      commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
      cardStyle: cardStyle ?? this.cardStyle,
      accordionStyle: accordionStyle ?? this.accordionStyle,
      stepIndicatorStyle: stepIndicatorStyle ?? this.stepIndicatorStyle,
      pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
      carouselStyle: carouselStyle ?? this.carouselStyle,
      scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
      splitViewStyle: splitViewStyle ?? this.splitViewStyle,
      reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
      swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
      treeStyle: treeStyle ?? this.treeStyle,
      avatarStyle: avatarStyle ?? this.avatarStyle,
      badgeStyle: badgeStyle ?? this.badgeStyle,
      imageStyle: imageStyle ?? this.imageStyle,
      keyFigureStyle: keyFigureStyle ?? this.keyFigureStyle,
      spinnerStyle: spinnerStyle ?? this.spinnerStyle,
      progressBarStyle: progressBarStyle ?? this.progressBarStyle,
      skeletonStyle: skeletonStyle ?? this.skeletonStyle,
      meterStyle: meterStyle ?? this.meterStyle,
      chartStyle: chartStyle ?? this.chartStyle,
      pieChartStyle: pieChartStyle ?? this.pieChartStyle,
      pullToRefreshStyle: pullToRefreshStyle ?? this.pullToRefreshStyle,
      actionBarStyle: actionBarStyle ?? this.actionBarStyle,
      sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
      pageHeadingStyle: pageHeadingStyle ?? this.pageHeadingStyle,
      amountStyle: amountStyle ?? this.amountStyle,
      emptyStateStyle: emptyStateStyle ?? this.emptyStateStyle,
      listGroupStyle: listGroupStyle ?? this.listGroupStyle,
      breadcrumbsStyle: breadcrumbsStyle ?? this.breadcrumbsStyle,
      backLinkStyle: backLinkStyle ?? this.backLinkStyle,
      fileUploadStyle: fileUploadStyle ?? this.fileUploadStyle,
      fieldsetStyle: fieldsetStyle ?? this.fieldsetStyle,
      dividerStyle: dividerStyle ?? this.dividerStyle,
    );
  }

  /// Between [a] and [b]: colours, type and shapes blend, the rest snaps at
  /// the middle.
  static CivicThemeData lerp(CivicThemeData a, CivicThemeData b, double t) {
    if (identical(a, b)) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    final tones = {
      for (final tone in CivicTone.values)
        tone: (
          c(a.toneOf(tone).$1, b.toneOf(tone).$1),
          c(a.toneOf(tone).$2, b.toneOf(tone).$2),
        ),
    };
    return CivicThemeData(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      scaffoldBackground: c(a.scaffoldBackground, b.scaffoldBackground),
      background: c(a.background, b.background),
      surface: c(a.surface, b.surface),
      textPrimary: c(a.textPrimary, b.textPrimary),
      textSecondary: c(a.textSecondary, b.textSecondary),
      textDisabled: c(a.textDisabled, b.textDisabled),
      action: c(a.action, b.action),
      onAction: c(a.onAction, b.onAction),
      actionEdge: c(a.actionEdge, b.actionEdge),
      secondaryFill: c(a.secondaryFill, b.secondaryFill),
      onSecondary: c(a.onSecondary, b.onSecondary),
      secondaryEdge: c(a.secondaryEdge, b.secondaryEdge),
      buttonFill: c(a.buttonFill, b.buttonFill),
      onButtonFill: c(a.onButtonFill, b.onButtonFill),
      buttonEdge: c(a.buttonEdge, b.buttonEdge),
      destructiveFill: c(a.destructiveFill, b.destructiveFill),
      onDestructiveFill: c(a.onDestructiveFill, b.onDestructiveFill),
      destructiveEdge: c(a.destructiveEdge, b.destructiveEdge),
      floatingEdge: c(a.floatingEdge, b.floatingEdge),
      danger: c(a.danger, b.danger),
      onDanger: c(a.onDanger, b.onDanger),
      dangerEdge: c(a.dangerEdge, b.dangerEdge),
      success: c(a.success, b.success),
      onSuccess: c(a.onSuccess, b.onSuccess),
      border: c(a.border, b.border),
      rule: c(a.rule, b.rule),
      focus: c(a.focus, b.focus),
      onFocus: c(a.onFocus, b.onFocus),
      disabledFill: c(a.disabledFill, b.disabledFill),
      tones: tones,
      text: CivicTextTheme.lerp(a.text, b.text, t),
      compactText: CivicTextTheme.lerp(a.compactText, b.compactText, t),
      tapTargets: t < 0.5 ? a.tapTargets : b.tapTargets,
      edge: CivicEdge.lerp(a.edge, b.edge, t),
      underline: CivicUnderline.lerp(a.underline, b.underline, t),
      fieldSide: a.fieldSide == null || b.fieldSide == null
          ? (t < 0.5 ? a.fieldSide : b.fieldSide)
          : BorderSide.lerp(a.fieldSide!, b.fieldSide!, t),
      noticeRule: lerpDouble(a.noticeRule, b.noticeRule, t)!,
      controlHeight: a._ownControlHeight == null && b._ownControlHeight == null
          ? null
          : lerpDouble(a.controlHeight, b.controlHeight, t),
      density: RawDensity.lerp(a.density, b.density, t),
      tabForm: t < 0.5 ? a.tabForm : b.tabForm,
      tagForm: t < 0.5 ? a.tagForm : b.tagForm,
      measure: lerpDouble(a.measure, b.measure, t)!,
      spacing: RawSpacing.lerp(a.spacing, b.spacing, t),
      motion: CivicMotion.lerp(a.motion, b.motion, t),
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
      typeface: RawTypeface.lerp(a.typeface, b.typeface, t),
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      primaryButtonStyle: RawStyle.lerp(
        a.primaryButtonStyle,
        b.primaryButtonStyle,
        t,
      ),
      secondaryButtonStyle: RawStyle.lerp(
        a.secondaryButtonStyle,
        b.secondaryButtonStyle,
        t,
      ),
      startButtonStyle: RawStyle.lerp(
        a.startButtonStyle,
        b.startButtonStyle,
        t,
      ),
      destructiveButtonStyle: RawStyle.lerp(
        a.destructiveButtonStyle,
        b.destructiveButtonStyle,
        t,
      ),
      iconButtonStyle: RawStyle.lerp(a.iconButtonStyle, b.iconButtonStyle, t),
      linkStyle: RawStyle.lerp(a.linkStyle, b.linkStyle, t),
      textFieldStyle: RawStyle.lerp(a.textFieldStyle, b.textFieldStyle, t),
      searchButtonStyle: RawStyle.lerp(
        a.searchButtonStyle,
        b.searchButtonStyle,
        t,
      ),
      selectStyle: RawStyle.lerp(a.selectStyle, b.selectStyle, t),
      checkboxStyle: RawStyle.lerp(a.checkboxStyle, b.checkboxStyle, t),
      radioStyle: RawStyle.lerp(a.radioStyle, b.radioStyle, t),
      switchStyle: RawStyle.lerp(a.switchStyle, b.switchStyle, t),
      tabStyle: RawStyle.lerp(a.tabStyle, b.tabStyle, t),
      navigationStyle: RawStyle.lerp(a.navigationStyle, b.navigationStyle, t),
      topBarStyle: RawStyle.lerp(a.topBarStyle, b.topBarStyle, t),
      paginationStyle: RawStyle.lerp(a.paginationStyle, b.paginationStyle, t),
      listRowStyle: RawStyle.lerp(a.listRowStyle, b.listRowStyle, t),
      tagStyle: RawStyle.lerp(a.tagStyle, b.tagStyle, t),
      detailsStyle: RawStyle.lerp(a.detailsStyle, b.detailsStyle, t),
      tableStyle: RawStyle.lerp(a.tableStyle, b.tableStyle, t),
      summaryListStyle: RawStyle.lerp(
        a.summaryListStyle,
        b.summaryListStyle,
        t,
      ),
      timelineStyle: RawStyle.lerp(a.timelineStyle, b.timelineStyle, t),
      insetStyle: RawStyle.lerp(a.insetStyle, b.insetStyle, t),
      panelStyle: RawStyle.lerp(a.panelStyle, b.panelStyle, t),
      bannerStyle: RawStyle.lerp(a.bannerStyle, b.bannerStyle, t),
      errorSummaryStyle: RawStyle.lerp(
        a.errorSummaryStyle,
        b.errorSummaryStyle,
        t,
      ),
      dialogStyle: RawStyle.lerp(a.dialogStyle, b.dialogStyle, t),
      toastStyle: RawStyle.lerp(a.toastStyle, b.toastStyle, t),
      toggleStyle: RawStyle.lerp(a.toggleStyle, b.toggleStyle, t),
      chipStyle: RawStyle.lerp(a.chipStyle, b.chipStyle, t),
      sliderStyle: RawStyle.lerp(a.sliderStyle, b.sliderStyle, t),
      ratingStyle: RawStyle.lerp(a.ratingStyle, b.ratingStyle, t),
      calendarStyle: RawStyle.lerp(a.calendarStyle, b.calendarStyle, t),
      wheelPickerStyle: RawStyle.lerp(
        a.wheelPickerStyle,
        b.wheelPickerStyle,
        t,
      ),
      colorPickerStyle: RawStyle.lerp(
        a.colorPickerStyle,
        b.colorPickerStyle,
        t,
      ),
      kbdStyle: RawStyle.lerp(a.kbdStyle, b.kbdStyle, t),
      menuStyle: RawStyle.lerp(a.menuStyle, b.menuStyle, t),
      popoverStyle: RawStyle.lerp(a.popoverStyle, b.popoverStyle, t),
      tooltipStyle: RawStyle.lerp(a.tooltipStyle, b.tooltipStyle, t),
      sheetStyle: RawStyle.lerp(a.sheetStyle, b.sheetStyle, t),
      commandPaletteStyle: RawStyle.lerp(
        a.commandPaletteStyle,
        b.commandPaletteStyle,
        t,
      ),
      cardStyle: RawStyle.lerp(a.cardStyle, b.cardStyle, t),
      accordionStyle: RawStyle.lerp(a.accordionStyle, b.accordionStyle, t),
      stepIndicatorStyle: RawStyle.lerp(
        a.stepIndicatorStyle,
        b.stepIndicatorStyle,
        t,
      ),
      pageDotsStyle: RawStyle.lerp(a.pageDotsStyle, b.pageDotsStyle, t),
      carouselStyle: RawStyle.lerp(a.carouselStyle, b.carouselStyle, t),
      scrollAreaStyle: RawStyle.lerp(a.scrollAreaStyle, b.scrollAreaStyle, t),
      splitViewStyle: RawStyle.lerp(a.splitViewStyle, b.splitViewStyle, t),
      reorderableListStyle: RawStyle.lerp(
        a.reorderableListStyle,
        b.reorderableListStyle,
        t,
      ),
      swipeActionsStyle: RawStyle.lerp(
        a.swipeActionsStyle,
        b.swipeActionsStyle,
        t,
      ),
      treeStyle: RawStyle.lerp(a.treeStyle, b.treeStyle, t),
      avatarStyle: RawStyle.lerp(a.avatarStyle, b.avatarStyle, t),
      badgeStyle: RawStyle.lerp(a.badgeStyle, b.badgeStyle, t),
      imageStyle: RawStyle.lerp(a.imageStyle, b.imageStyle, t),
      keyFigureStyle: RawStyle.lerp(a.keyFigureStyle, b.keyFigureStyle, t),
      spinnerStyle: RawStyle.lerp(a.spinnerStyle, b.spinnerStyle, t),
      progressBarStyle: RawStyle.lerp(
        a.progressBarStyle,
        b.progressBarStyle,
        t,
      ),
      skeletonStyle: RawStyle.lerp(a.skeletonStyle, b.skeletonStyle, t),
      meterStyle: RawStyle.lerp(a.meterStyle, b.meterStyle, t),
      chartStyle: RawStyle.lerp(a.chartStyle, b.chartStyle, t),
      pieChartStyle: RawStyle.lerp(a.pieChartStyle, b.pieChartStyle, t),
      pullToRefreshStyle: RawStyle.lerp(
        a.pullToRefreshStyle,
        b.pullToRefreshStyle,
        t,
      ),
      actionBarStyle: RawStyle.lerp(a.actionBarStyle, b.actionBarStyle, t),
      sectionHeaderStyle: RawStyle.lerp(
        a.sectionHeaderStyle,
        b.sectionHeaderStyle,
        t,
      ),
      pageHeadingStyle: RawStyle.lerp(
        a.pageHeadingStyle,
        b.pageHeadingStyle,
        t,
      ),
      amountStyle: RawStyle.lerp(a.amountStyle, b.amountStyle, t),
      emptyStateStyle: RawStyle.lerp(a.emptyStateStyle, b.emptyStateStyle, t),
      listGroupStyle: RawStyle.lerp(a.listGroupStyle, b.listGroupStyle, t),
      breadcrumbsStyle: RawStyle.lerp(
        a.breadcrumbsStyle,
        b.breadcrumbsStyle,
        t,
      ),
      backLinkStyle: RawStyle.lerp(a.backLinkStyle, b.backLinkStyle, t),
      fileUploadStyle: RawStyle.lerp(a.fileUploadStyle, b.fileUploadStyle, t),
      fieldsetStyle: RawStyle.lerp(a.fieldsetStyle, b.fieldsetStyle, t),
      dividerStyle: RawStyle.lerp(a.dividerStyle, b.dividerStyle, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CivicThemeData &&
      other.brightness == brightness &&
      other.scaffoldBackground == scaffoldBackground &&
      other.background == background &&
      other.surface == surface &&
      other.textPrimary == textPrimary &&
      other.textSecondary == textSecondary &&
      other.textDisabled == textDisabled &&
      other.action == action &&
      other.onAction == onAction &&
      other.actionEdge == actionEdge &&
      other.secondaryFill == secondaryFill &&
      other.onSecondary == onSecondary &&
      other.secondaryEdge == secondaryEdge &&
      other.buttonFill == buttonFill &&
      other.onButtonFill == onButtonFill &&
      other.buttonEdge == buttonEdge &&
      other.destructiveFill == destructiveFill &&
      other.onDestructiveFill == onDestructiveFill &&
      other.destructiveEdge == destructiveEdge &&
      other.floatingEdge == floatingEdge &&
      other.danger == danger &&
      other.onDanger == onDanger &&
      other.dangerEdge == dangerEdge &&
      other.success == success &&
      other.onSuccess == onSuccess &&
      other.border == border &&
      other.rule == rule &&
      other.focus == focus &&
      other.onFocus == onFocus &&
      other.disabledFill == disabledFill &&
      mapEquals(other.tones, tones) &&
      other.text == text &&
      other.compactText == compactText &&
      other.tapTargets == tapTargets &&
      other.edge == edge &&
      other.underline == underline &&
      other.fieldSide == fieldSide &&
      other.noticeRule == noticeRule &&
      other._ownControlHeight == _ownControlHeight &&
      other.density == density &&
      other.tabForm == tabForm &&
      other.tagForm == tagForm &&
      other.measure == measure &&
      other.spacing == spacing &&
      other.motion == motion &&
      other.glyphs == glyphs &&
      other.extensions == extensions &&
      other.typeface == typeface &&
      other.shapeScheme == shapeScheme &&
      other.primaryButtonStyle == primaryButtonStyle &&
      other.secondaryButtonStyle == secondaryButtonStyle &&
      other.startButtonStyle == startButtonStyle &&
      other.destructiveButtonStyle == destructiveButtonStyle &&
      other.iconButtonStyle == iconButtonStyle &&
      other.linkStyle == linkStyle &&
      other.textFieldStyle == textFieldStyle &&
      other.searchButtonStyle == searchButtonStyle &&
      other.selectStyle == selectStyle &&
      other.checkboxStyle == checkboxStyle &&
      other.radioStyle == radioStyle &&
      other.switchStyle == switchStyle &&
      other.tabStyle == tabStyle &&
      other.navigationStyle == navigationStyle &&
      other.topBarStyle == topBarStyle &&
      other.paginationStyle == paginationStyle &&
      other.listRowStyle == listRowStyle &&
      other.tagStyle == tagStyle &&
      other.detailsStyle == detailsStyle &&
      other.tableStyle == tableStyle &&
      other.summaryListStyle == summaryListStyle &&
      other.timelineStyle == timelineStyle &&
      other.insetStyle == insetStyle &&
      other.panelStyle == panelStyle &&
      other.bannerStyle == bannerStyle &&
      other.errorSummaryStyle == errorSummaryStyle &&
      other.dialogStyle == dialogStyle &&
      other.toastStyle == toastStyle &&
      other.toggleStyle == toggleStyle &&
      other.chipStyle == chipStyle &&
      other.sliderStyle == sliderStyle &&
      other.ratingStyle == ratingStyle &&
      other.calendarStyle == calendarStyle &&
      other.wheelPickerStyle == wheelPickerStyle &&
      other.colorPickerStyle == colorPickerStyle &&
      other.kbdStyle == kbdStyle &&
      other.menuStyle == menuStyle &&
      other.popoverStyle == popoverStyle &&
      other.tooltipStyle == tooltipStyle &&
      other.sheetStyle == sheetStyle &&
      other.commandPaletteStyle == commandPaletteStyle &&
      other.cardStyle == cardStyle &&
      other.accordionStyle == accordionStyle &&
      other.stepIndicatorStyle == stepIndicatorStyle &&
      other.pageDotsStyle == pageDotsStyle &&
      other.carouselStyle == carouselStyle &&
      other.scrollAreaStyle == scrollAreaStyle &&
      other.splitViewStyle == splitViewStyle &&
      other.reorderableListStyle == reorderableListStyle &&
      other.swipeActionsStyle == swipeActionsStyle &&
      other.treeStyle == treeStyle &&
      other.avatarStyle == avatarStyle &&
      other.badgeStyle == badgeStyle &&
      other.imageStyle == imageStyle &&
      other.keyFigureStyle == keyFigureStyle &&
      other.spinnerStyle == spinnerStyle &&
      other.progressBarStyle == progressBarStyle &&
      other.skeletonStyle == skeletonStyle &&
      other.meterStyle == meterStyle &&
      other.chartStyle == chartStyle &&
      other.pieChartStyle == pieChartStyle &&
      other.pullToRefreshStyle == pullToRefreshStyle &&
      other.actionBarStyle == actionBarStyle &&
      other.sectionHeaderStyle == sectionHeaderStyle &&
      other.pageHeadingStyle == pageHeadingStyle &&
      other.amountStyle == amountStyle &&
      other.emptyStateStyle == emptyStateStyle &&
      other.listGroupStyle == listGroupStyle &&
      other.breadcrumbsStyle == breadcrumbsStyle &&
      other.backLinkStyle == backLinkStyle &&
      other.fileUploadStyle == fileUploadStyle &&
      other.fieldsetStyle == fieldsetStyle &&
      other.dividerStyle == dividerStyle;

  @override
  int get hashCode => Object.hashAll([
    brightness,
    scaffoldBackground,
    background,
    surface,
    textPrimary,
    textSecondary,
    textDisabled,
    action,
    onAction,
    actionEdge,
    secondaryFill,
    onSecondary,
    secondaryEdge,
    danger,
    buttonFill,
    onButtonFill,
    buttonEdge,
    destructiveFill,
    onDestructiveFill,
    destructiveEdge,
    floatingEdge,
    onDanger,
    dangerEdge,
    success,
    onSuccess,
    border,
    rule,
    focus,
    onFocus,
    disabledFill,
    Object.hashAll(tones.entries.map((e) => Object.hash(e.key, e.value))),
    text,
    compactText,
    tapTargets,
    shapeScheme,
    edge,
    underline,
    fieldSide,
    noticeRule,
    _ownControlHeight,
    density,
    tabForm,
    tagForm,
    measure,
    spacing,
    motion,
    glyphs,
    extensions,
    typeface,
    primaryButtonStyle,
    secondaryButtonStyle,
    startButtonStyle,
    destructiveButtonStyle,
    iconButtonStyle,
    linkStyle,
    textFieldStyle,
    searchButtonStyle,
    selectStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    tabStyle,
    navigationStyle,
    topBarStyle,
    paginationStyle,
    listRowStyle,
    tagStyle,
    detailsStyle,
    tableStyle,
    summaryListStyle,
    timelineStyle,
    insetStyle,
    panelStyle,
    bannerStyle,
    errorSummaryStyle,
    dialogStyle,
    toastStyle,
    toggleStyle,
    chipStyle,
    sliderStyle,
    ratingStyle,
    calendarStyle,
    wheelPickerStyle,
    colorPickerStyle,
    kbdStyle,
    menuStyle,
    popoverStyle,
    tooltipStyle,
    sheetStyle,
    commandPaletteStyle,
    cardStyle,
    accordionStyle,
    stepIndicatorStyle,
    pageDotsStyle,
    carouselStyle,
    scrollAreaStyle,
    splitViewStyle,
    reorderableListStyle,
    swipeActionsStyle,
    treeStyle,
    avatarStyle,
    badgeStyle,
    imageStyle,
    keyFigureStyle,
    spinnerStyle,
    progressBarStyle,
    skeletonStyle,
    meterStyle,
    chartStyle,
    pieChartStyle,
    pullToRefreshStyle,
    actionBarStyle,
    sectionHeaderStyle,
    pageHeadingStyle,
    amountStyle,
    emptyStateStyle,
    listGroupStyle,
    breadcrumbsStyle,
    backLinkStyle,
    fileUploadStyle,
    fieldsetStyle,
    dividerStyle,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Brightness>('brightness', brightness));
    for (final (name, color) in [
      ('scaffoldBackground', scaffoldBackground),
      ('background', background),
      ('surface', surface),
      ('textPrimary', textPrimary),
      ('textSecondary', textSecondary),
      ('textDisabled', textDisabled),
      ('action', action),
      ('onAction', onAction),
      ('actionEdge', actionEdge),
      ('secondaryFill', secondaryFill),
      ('onSecondary', onSecondary),
      ('secondaryEdge', secondaryEdge),
      ('buttonFill', buttonFill),
      ('onButtonFill', onButtonFill),
      ('buttonEdge', buttonEdge),
      ('destructiveFill', destructiveFill),
      ('onDestructiveFill', onDestructiveFill),
      ('destructiveEdge', destructiveEdge),
      ('floatingEdge', floatingEdge),
      ('danger', danger),
      ('onDanger', onDanger),
      ('dangerEdge', dangerEdge),
      ('success', success),
      ('onSuccess', onSuccess),
      ('border', border),
      ('rule', rule),
      ('focus', focus),
      ('onFocus', onFocus),
      ('disabledFill', disabledFill),
    ]) {
      properties.add(ColorProperty(name, color));
    }
    properties
      ..add(DiagnosticsProperty<CivicTextTheme>('text', text))
      ..add(DiagnosticsProperty<CivicTextTheme>('compactText', compactText))
      ..add(DiagnosticsProperty<RawTapTargets>('tapTargets', tapTargets))
      ..add(
        DiagnosticsProperty<CivicEdge>(
          'edge',
          edge,
          defaultValue: const CivicEdge(),
        ),
      )
      ..add(
        DiagnosticsProperty<CivicUnderline>(
          'underline',
          underline,
          defaultValue: const CivicUnderline(),
        ),
      )
      ..add(
        DiagnosticsProperty<BorderSide>(
          'fieldSide',
          fieldSide,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<double>('noticeRule', noticeRule, defaultValue: 4),
      )
      ..add(
        DiagnosticsProperty<double>(
          'controlHeight',
          _ownControlHeight,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawDensity>(
          'density',
          density,
          defaultValue: RawDensity.standard,
        ),
      )
      ..add(
        EnumProperty<CivicTabForm>(
          'tabForm',
          tabForm,
          defaultValue: CivicTabForm.underlined,
        ),
      )
      ..add(
        EnumProperty<CivicTagForm>(
          'tagForm',
          tagForm,
          defaultValue: CivicTagForm.tinted,
        ),
      )
      ..add(
        DiagnosticsProperty<double>(
          'measure',
          measure,
          defaultValue: CivicLayout.readingWidth,
        ),
      )
      ..add(
        DiagnosticsProperty<RawSpacing>(
          'spacing',
          spacing,
          defaultValue: RawSpacing.fallback,
        ),
      )
      ..add(
        DiagnosticsProperty<CivicMotion>(
          'motion',
          motion,
          defaultValue: CivicMotion.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<RawGlyphs>(
          'glyphs',
          glyphs,
          defaultValue: CivicGlyphs.roles,
        ),
      )
      ..add(
        DiagnosticsProperty<RawThemeExtensions>(
          'extensions',
          extensions,
          defaultValue: RawThemeExtensions.empty,
        ),
      )
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'typeface',
          typeface,
          defaultValue: CivicTextTheme.atkinson,
        ),
      )
      ..add(DiagnosticsProperty<RawShapeScheme>('shapeScheme', shapeScheme));
    for (final (name, style) in [
      ('primaryButtonStyle', primaryButtonStyle),
      ('secondaryButtonStyle', secondaryButtonStyle),
      ('startButtonStyle', startButtonStyle),
      ('destructiveButtonStyle', destructiveButtonStyle),
      ('iconButtonStyle', iconButtonStyle),
      ('linkStyle', linkStyle),
      ('textFieldStyle', textFieldStyle),
      ('searchButtonStyle', searchButtonStyle),
      ('selectStyle', selectStyle),
      ('checkboxStyle', checkboxStyle),
      ('radioStyle', radioStyle),
      ('switchStyle', switchStyle),
      ('tabStyle', tabStyle),
      ('navigationStyle', navigationStyle),
      ('topBarStyle', topBarStyle),
      ('paginationStyle', paginationStyle),
      ('listRowStyle', listRowStyle),
      ('tagStyle', tagStyle),
      ('detailsStyle', detailsStyle),
      ('tableStyle', tableStyle),
      ('summaryListStyle', summaryListStyle),
      ('timelineStyle', timelineStyle),
      ('insetStyle', insetStyle),
      ('panelStyle', panelStyle),
      ('bannerStyle', bannerStyle),
      ('errorSummaryStyle', errorSummaryStyle),
      ('dialogStyle', dialogStyle),
      ('toastStyle', toastStyle),
      ('toggleStyle', toggleStyle),
      ('chipStyle', chipStyle),
      ('sliderStyle', sliderStyle),
      ('ratingStyle', ratingStyle),
      ('calendarStyle', calendarStyle),
      ('wheelPickerStyle', wheelPickerStyle),
      ('colorPickerStyle', colorPickerStyle),
      ('kbdStyle', kbdStyle),
      ('menuStyle', menuStyle),
      ('popoverStyle', popoverStyle),
      ('tooltipStyle', tooltipStyle),
      ('sheetStyle', sheetStyle),
      ('commandPaletteStyle', commandPaletteStyle),
      ('cardStyle', cardStyle),
      ('accordionStyle', accordionStyle),
      ('stepIndicatorStyle', stepIndicatorStyle),
      ('pageDotsStyle', pageDotsStyle),
      ('carouselStyle', carouselStyle),
      ('scrollAreaStyle', scrollAreaStyle),
      ('splitViewStyle', splitViewStyle),
      ('reorderableListStyle', reorderableListStyle),
      ('swipeActionsStyle', swipeActionsStyle),
      ('treeStyle', treeStyle),
      ('avatarStyle', avatarStyle),
      ('badgeStyle', badgeStyle),
      ('imageStyle', imageStyle),
      ('keyFigureStyle', keyFigureStyle),
      ('spinnerStyle', spinnerStyle),
      ('progressBarStyle', progressBarStyle),
      ('skeletonStyle', skeletonStyle),
      ('meterStyle', meterStyle),
      ('chartStyle', chartStyle),
      ('pieChartStyle', pieChartStyle),
      ('pullToRefreshStyle', pullToRefreshStyle),
      ('actionBarStyle', actionBarStyle),
      ('sectionHeaderStyle', sectionHeaderStyle),
      ('pageHeadingStyle', pageHeadingStyle),
      ('amountStyle', amountStyle),
      ('emptyStateStyle', emptyStateStyle),
      ('listGroupStyle', listGroupStyle),
      ('breadcrumbsStyle', breadcrumbsStyle),
      ('backLinkStyle', backLinkStyle),
      ('fileUploadStyle', fileUploadStyle),
      ('fieldsetStyle', fieldsetStyle),
      ('dividerStyle', dividerStyle),
    ]) {
      properties.add(
        DiagnosticsProperty<CivicStyle>(name, style, defaultValue: null),
      );
    }
  }
}

class _CivicScope extends InheritedTheme {
  const _CivicScope({required this.data, required super.child});

  final CivicThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      _CivicScope(data: data, child: child);

  @override
  bool updateShouldNotify(_CivicScope oldWidget) => data != oldWidget.data;
}

/// Puts Civic in scope for everything under it, as Material's `Theme` does.
/// An app mounts `CivicHost`, which puts one over it with the theme for the
/// brightness in force; put one yourself over a part of a tree (a section
/// in dark mode, a test) or in the `builder:` of an app that mounts no host,
/// under a `MaterialApp`, a `CupertinoApp` or a `WidgetsApp` alike. Under it, every
/// text has Civic's body style to fall back on, Flutter's own text field
/// wears Civic's caret and selection with no text colour, taps reach 40 by 40 for a
/// finger and 24 by 24 for a pointer, and spacing stands on a 4 pt grid.
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => CivicTheme(
///     data: MediaQuery.platformBrightnessOf(context) == Brightness.dark
///         ? CivicThemeData.dark()
///         : CivicThemeData.light(),
///     child: child!,
///   ),
///   home: const ApplyPage(),
/// )
/// ```
class CivicTheme extends StatelessWidget {
  /// Scopes [data] over [child].
  const CivicTheme({super.key, required this.data, required this.child});

  /// The theme for what is under it.
  final CivicThemeData data;

  /// What it styles.
  final Widget child;

  /// The theme in scope at [context]; with none, Civic in the platform's
  /// brightness, as Material's `Theme.of` falls back to its own.
  /// `context.civicTheme` is the same.
  static CivicThemeData of(BuildContext context) =>
      maybeOf(context) ??
      switch (MediaQuery.maybePlatformBrightnessOf(context)) {
        Brightness.dark => _darkDefault,
        _ => _lightDefault,
      };

  static final CivicThemeData _lightDefault = CivicThemeData.light();
  static final CivicThemeData _darkDefault = CivicThemeData.dark();

  /// The theme in scope at [context], or null.
  static CivicThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_CivicScope>()?.data;

  /// The type ramp for [context]'s window: the phone's below
  /// [CivicLayout.medium], the wider window's from there.
  static CivicTextTheme textOf(BuildContext context) {
    final theme = of(context);
    final width = MediaQuery.maybeSizeOf(context)?.width ?? 1024;
    return width < CivicLayout.medium ? theme.compactText : theme.text;
  }

  @override
  Widget build(BuildContext context) {
    Widget under = child;
    // Civic's text field asks for the words of the Material library it is
    // built on, and a field's menu on iOS for Cupertino's. An app with none
    // gets Civic's own (parts/platform_words.dart), never a throw; an app
    // that has them keeps its own. The app's own direction is kept.
    final missing = Localizations.maybeLocaleOf(context) == null
        ? const <LocalizationsDelegate<Object?>>[]
        : <LocalizationsDelegate<Object?>>[
            if (Localizations.of<MaterialLocalizations>(
                  context,
                  MaterialLocalizations,
                ) ==
                null)
              civicMaterialWords,
            if (Localizations.of<CupertinoLocalizations>(
                  context,
                  CupertinoLocalizations,
                ) ==
                null)
              civicCupertinoWords,
          ];
    if (missing.isNotEmpty) {
      final direction = Directionality.maybeOf(context);
      under = Localizations.override(
        context: context,
        delegates: missing,
        child: direction == null
            ? under
            : Directionality(textDirection: direction, child: under),
      );
    }
    // The ramp from [data] for the window's width: [textOf] would read the
    // theme above this one, not [data].
    final width = MediaQuery.maybeSizeOf(context)?.width ?? 1024;
    final text = width < CivicLayout.medium ? data.compactText : data.text;
    // The app's page change, from the Material theme round Civic (an app
    // puts civicPageTransitions there): the theme Civic puts under its parts
    // is the one a MaterialPageRoute under them reads.
    final transitions = Theme.of(context).pageTransitionsTheme;
    var bridge = _bridges[data];
    if (bridge == null || bridge.pageTransitionsTheme != transitions) {
      bridge = _bridges[data] = _materialUnder(data)
          .copyWith(pageTransitionsTheme: transitions);
    }
    under = RawTypefaceScope.merge(typefaces: [data.typeface], child: under);
    return _CivicScope(
      data: data,
      child: RawTapTargetScope(
        targets: data.tapTargets,
        child: RawSpacingScope(
          spacing: data.spacing,
          child: Theme(
            data: bridge,
            // Civic's own bar on a desktop, never Material's or Flutter's
            // grey one, whatever app widget hosts it.
            child: ScrollConfiguration(
              behavior: CivicScrollBehavior(data.textSecondary),
              child: IconTheme.merge(
                data: IconThemeData(color: data.textPrimary, size: 24),
                child: DefaultTextStyle(style: text.body, child: under),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static final Expando<ThemeData> _bridges = Expando<ThemeData>('civic');

  /// What Flutter's own widgets under Civic read (a text field's caret and
  /// selection, a route's background), in Civic's colours, with no text colour, splash or
  /// highlight, and Material's density pinned to standard (a route's page
  /// change is the app's own, put in by [build]). Private: no Material type
  /// is in Civic's API, and no Civic part reads a token from it.
  static ThemeData _materialUnder(CivicThemeData t) => ThemeData(
    useMaterial3: true,
    brightness: t.brightness,
    fontFamily: t.text.body.fontFamily,
    fontFamilyFallback: t.text.body.fontFamilyFallback,
    scaffoldBackgroundColor: t.scaffoldBackground,
    canvasColor: t.background,
    splashFactory: NoSplash.splashFactory,
    highlightColor: const Color(0x00000000),
    hoverColor: const Color(0x00000000),
    splashColor: const Color(0x00000000),
    focusColor: const Color(0x00000000),
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: t.textPrimary,
      selectionColor: t.action.withValues(alpha: 0.28),
      selectionHandleColor: t.action,
    ),
    colorScheme: ColorScheme(
      brightness: t.brightness,
      primary: t.action,
      onPrimary: t.onAction,
      secondary: t.textPrimary,
      onSecondary: t.background,
      error: t.danger,
      onError: t.onDanger,
      surface: t.background,
      onSurface: t.textPrimary,
      outline: t.border,
      outlineVariant: t.rule,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<CivicThemeData>('data', data));
  }
}

/// Animates to a new [data] over [duration], as `AnimatedTheme` does:
/// colours and type blend through [CivicThemeData.lerp].
///
/// ```dart
/// AnimatedCivicTheme(
///   data: night ? CivicThemeData.dark() : CivicThemeData.light(),
///   child: page,
/// )
/// ```
class AnimatedCivicTheme extends ImplicitlyAnimatedWidget {
  /// Animates [child]'s theme to [data].
  const AnimatedCivicTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// The theme to arrive at.
  final CivicThemeData data;

  /// What it styles.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedCivicTheme> createState() =>
      _AnimatedCivicThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<CivicThemeData>('data', data));
  }
}

class _AnimatedCivicThemeState
    extends AnimatedWidgetBaseState<AnimatedCivicTheme> {
  CivicThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (value) => CivicThemeDataTween(begin: value as CivicThemeData),
    ) as CivicThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) =>
      CivicTheme(data: _data!.evaluate(animation), child: widget.child);
}

/// A tween between two Civic themes, through [CivicThemeData.lerp].
class CivicThemeDataTween extends Tween<CivicThemeData> {
  /// From [begin] to [end].
  CivicThemeDataTween({super.begin, super.end});

  @override
  CivicThemeData lerp(double t) => CivicThemeData.lerp(begin!, end!, t);
}

/// The accessors every Civic part reads its tokens through.
extension CivicThemeContext on BuildContext {
  /// The theme in scope: `context.civicTheme.action`, ...
  CivicThemeData get civicTheme => CivicTheme.of(this);

  /// The type ramp for this window: `context.civicText.body`, ...
  CivicTextTheme get civicText => CivicTheme.textOf(this);
}

/// How a scroll looks under Civic: a square bar in [thumb] on a desktop
/// (macOS, Windows, Linux, a browser on one), the stretch on Android, and
/// nothing of Material's. [CivicTheme] installs it, so an app's own scroll
/// views take it under [CivicApp] and under any other app widget's host;
/// [CivicScrollArea] draws its own track and thumb instead.
///
/// ```dart
/// ScrollConfiguration(behavior: CivicScrollBehavior(context.civicTheme.textSecondary), child: ListView(children: const [Text('Permits')]))
/// ```
@immutable
class CivicScrollBehavior extends ScrollBehavior {
  /// A behaviour whose bar is drawn in [thumb].
  const CivicScrollBehavior(this.thumb);

  /// The bar's colour, solid.
  final Color thumb;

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
      thickness: 8,
      radius: Radius.zero,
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
  bool shouldNotify(CivicScrollBehavior oldDelegate) =>
      thumb != oldDelegate.thumb;
}
