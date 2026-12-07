// Five ways to make Brutal an app's own, written with the look's public API
// only (README "Make it yours"). Each preset is a style (its rule, shadow,
// shape, type, density and motion, with no colours) and its own colours by
// day and by night: `preset.theme(brightness)` draws it in its own colours,
// and `preset.style(colors)` draws the same style in any others, such as a
// brand's (`BrutalThemeData.from(signal: brand).colors`).
// Copy the one nearest your brand and change what you like; none is part of
// the package's API.
import 'package:brutal_ui/brutal_ui.dart';

/// A preset: its name, a line on what it is, its style and its own colours.
class BrutalPreset {
  /// A preset called [name].
  const BrutalPreset({
    required this.id,
    required this.name,
    required this.description,
    required this.style,
    required this.colors,
  });

  /// A short id (`ledger`).
  final String id;

  /// Its name as a person reads it.
  final String name;

  /// What it is, in a line. A preset whose identity is its colours says so,
  /// and is shown in them first.
  final String description;

  /// Its style on [colors]: everything but the colours.
  final BrutalThemeData Function(BrutalColors colors) style;

  /// Its own colours by day and by night.
  final BrutalColors Function(Brightness brightness) colors;

  /// The preset in its own colours.
  BrutalThemeData theme(Brightness brightness) => style(colors(brightness));
}

/// The look as it ships, then the five presets.
const brutalPresets = <BrutalPreset>[
  BrutalPreset(
    id: 'brutal',
    name: 'Brutal',
    description:
        'The look as it ships: square, a 2 px rule, a hard ink shadow.',
    style: brutalStyle,
    colors: brutalColors,
  ),
  BrutalPreset(
    id: 'ledger',
    name: 'Ledger',
    description:
        "A quiet working tool: a short shadow in the blue block, compact "
        "controls that don't move when pressed, a focus outline.",
    style: ledgerStyle,
    colors: ledgerColors,
  ),
  BrutalPreset(
    id: 'billboard',
    name: 'Billboard',
    description:
        'Louder than the look: capitals tracked wide, a 4 px rule, a 10 px '
        'striped shadow.',
    style: billboardStyle,
    colors: billboardColors,
  ),
  BrutalPreset(
    id: 'newsprint',
    name: 'Newsprint',
    description:
        'Ink and paper only, its identity in its colours (shown in them '
        'first): a 3 px double rule and a halftone shadow.',
    style: newsprintStyle,
    colors: newsprintColors,
  ),
  BrutalPreset(
    id: 'sticker',
    name: 'Pop sticker',
    description:
        '16 px corners and pill buttons and chips, a heavy hatched shadow, '
        'controls that lift.',
    style: stickerStyle,
    colors: stickerColors,
  ),
  BrutalPreset(
    id: 'blueprint',
    name: 'Blueprint',
    description:
        'White lines on blueprint blue, its identity in its colours (shown in '
        'them first): chamfered corners, an outline shadow.',
    style: blueprintStyle,
    colors: blueprintColors,
  ),
];

/// The look's style untouched.
BrutalThemeData brutalStyle(BrutalColors colors) =>
    BrutalThemeData(colors: colors);

/// The look's own colours.
BrutalColors brutalColors(Brightness brightness) =>
    brightness == Brightness.dark
    ? const BrutalColors.dark()
    : const BrutalColors.light();

/// Ledger: square, a 2 px rule, a short solid shadow in the blue block,
/// compact controls that don't move when pressed, words as written and a
/// focus outline.
BrutalThemeData ledgerStyle(BrutalColors colors) => BrutalThemeData(
  colors: colors,
  density: BrutalDensity.compact,
  shadow: BrutalShadow(offset: const Offset(3, 3), color: colors.blue),
  press: BrutalPress.none,
  lettering: BrutalLettering.asWritten,
  focusStyle: const BrutalFocusStyle(form: BrutalFocusForm.outline),
);

/// Ledger's colours: a deep blue signal, cool pastel blocks.
BrutalColors ledgerColors(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return (dark ? const BrutalColors.dark() : const BrutalColors.light())
      .copyWith(
        signal: dark ? const Color(0xFF8EA6FF) : const Color(0xFF1D3FBF),
        onSignal: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
        lead: const Color(0xFFC9D3FF),
        blue: const Color(0xFF7C9CFF),
        pink: const Color(0xFFB8E8D2),
        violet: const Color(0xFFD9CCFF),
      );
}

/// Billboard: capitals tracked wide, a 4 px rule, a 10 px striped shadow.
/// Give it a poster face of your own through `typeface:`.
BrutalThemeData billboardStyle(BrutalColors colors) {
  final words = BrutalTextTheme.from(colors);
  return BrutalThemeData(
    colors: colors,
    textTheme: words.copyWith(
      headline: words.headline.copyWith(fontSize: 34, letterSpacing: -1),
      title: words.title.copyWith(fontSize: 22),
      label: words.label.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    ),
    borderWidth: 4,
    shadow: const BrutalShadow(
      offset: Offset(10, 10),
      fill: BrutalShadowFill.striped,
    ),
  );
}

/// Billboard's colours: a hot pink signal over yellow, cyan and pink blocks.
BrutalColors billboardColors(Brightness brightness) =>
    (brightness == Brightness.dark
            ? const BrutalColors.dark()
            : const BrutalColors.light())
        .copyWith(
          signal: const Color(0xFFFF2E88),
          onSignal: const Color(0xFF000000),
          lead: const Color(0xFFFFE14D),
          blue: const Color(0xFF3DE0FF),
          pink: const Color(0xFFFF8AD8),
          violet: const Color(0xFFFFB238),
        );

/// Newsprint: a 3 px double rule and a halftone (dotted) shadow.
BrutalThemeData newsprintStyle(BrutalColors colors) => BrutalThemeData(
  colors: colors,
  borderWidth: 3,
  borderLine: BrutalBorderLine.double,
  shadow: const BrutalShadow(
    offset: Offset(6, 6),
    fill: BrutalShadowFill.dotted,
    weight: 1.5,
  ),
);

/// Newsprint's colours, its identity: cream stock, newsprint greys for every
/// block, the ink as the signal.
BrutalColors newsprintColors(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final paper = dark ? const Color(0xFF1B1915) : const Color(0xFFF3EBD8);
  final ink = dark ? const Color(0xFFF3EBD8) : const Color(0xFF15130F);
  return (dark ? const BrutalColors.dark() : const BrutalColors.light())
      .copyWith(
        paper: paper,
        surface: dark ? const Color(0xFF25221C) : const Color(0xFFFBF6EA),
        foreground: ink,
        textMuted: dark ? const Color(0xFFBDB29C) : const Color(0xFF5A5346),
        signal: ink,
        onSignal: paper,
        lead: const Color(0xFFE4DCC8),
        blue: const Color(0xFFD3CAB4),
        pink: const Color(0xFFEDE6D4),
        violet: const Color(0xFFC9C0A9),
      );
}

/// Pop sticker: 16 px corners and pill buttons and chips, a heavy hatched
/// shadow, controls that lift as they are pressed, words as written.
BrutalThemeData stickerStyle(BrutalColors colors) {
  const pill = BrutalStyle(shape: WidgetStatePropertyAll(StadiumBorder()));
  return BrutalThemeData(
    colors: colors,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    shadow: const BrutalShadow(
      offset: Offset(6, 6),
      fill: BrutalShadowFill.hatched,
      weight: 3,
    ),
    press: BrutalPress.lift,
    lettering: BrutalLettering.asWritten,
    filledButtonStyle: pill,
    framedButtonStyle: pill,
    chipStyle: pill,
  );
}

/// Pop sticker's colours: a magenta signal, pink and yellow blocks.
BrutalColors stickerColors(Brightness brightness) =>
    (brightness == Brightness.dark
            ? const BrutalColors.dark()
            : const BrutalColors.light())
        .copyWith(
          signal: const Color(0xFFD6246E),
          onSignal: const Color(0xFFFFFFFF),
          lead: const Color(0xFFFFE14D),
          blue: const Color(0xFFFF9AD5),
          pink: const Color(0xFFFFC94D),
          violet: const Color(0xFFFFB3E0),
        );

/// Blueprint: chamfered corners, an outline shadow, words as written.
BrutalThemeData blueprintStyle(BrutalColors colors) => BrutalThemeData(
  colors: colors,
  shape: BeveledRectangleBorder(borderRadius: BorderRadius.circular(6)),
  shadow: const BrutalShadow(
    offset: Offset(5, 5),
    fill: BrutalShadowFill.outline,
  ),
  lettering: BrutalLettering.asWritten,
);

/// Blueprint's colours, its identity: white lines on a blueprint blue ground
/// by day and by night, a yellow signal and focus.
BrutalColors blueprintColors(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  return (dark ? const BrutalColors.dark() : const BrutalColors.light())
      .copyWith(
        paper: dark ? const Color(0xFF0D2552) : const Color(0xFF2456A6),
        surface: dark ? const Color(0xFF133166) : const Color(0xFF2C62B6),
        foreground: const Color(0xFFFFFFFF),
        textMuted: const Color(0xFFCFE0FF),
        disabled: const Color(0xFF8FA9D6),
        signal: const Color(0xFFFFD23F),
        onSignal: const Color(0xFF000000),
        danger: const Color(0xFFFF8A80),
        onDanger: const Color(0xFF000000),
        lead: const Color(0xFFBFE3FF),
        blue: const Color(0xFF9FD3FF),
        pink: const Color(0xFFD7ECFF),
        violet: const Color(0xFFA9C4FF),
      );
}
