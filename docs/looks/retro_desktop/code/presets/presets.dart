// Five presets, each written from the public API as an app writes its own: a name, a line on what it is, a style and
// the colours it comes in. A style sets shapes, sizes, strokes, effects, type, density and motion over whatever colours
// it is given and names none of its own, so any palette can wear it; the colours are the preset's own palette, in light
// and dark mode. Across them every option appears at least once. None is a constructor of the package; copy one into an
// app and change what it likes.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

/// A preset: its name, a line on what it is, its style over any colours, and its own colours in light and dark mode.
typedef RetroDesktopPreset = ({
  String name,
  String description,
  RetroDesktopThemeData Function(RetroDesktopThemeData theme) style,
  RetroDesktopColors Function(Brightness brightness) colors,
});

/// [preset]'s theme at [brightness]: its style over its own colours, or over [colors] (another palette of the look's,
/// an app's own) when given.
///
/// `RetroDesktopApp(theme: presetTheme(tealDesk, Brightness.light), darkTheme: presetTheme(tealDesk, Brightness.dark))`
RetroDesktopThemeData presetTheme(
  RetroDesktopPreset preset,
  Brightness brightness, {
  RetroDesktopColors? colors,
}) => preset.style(
  RetroDesktopThemeData(colors: colors ?? preset.colors(brightness)),
);

/// The presets the gallery and the README show, in order.
final List<RetroDesktopPreset> retroDesktopPresets = [
  tealDesk,
  graphite,
  oneBit,
  workstation,
  paper,
];

/// Teal desk: the chiselled appearance on a teal dither.
final RetroDesktopPreset tealDesk = (
  name: 'Teal desk',
  description:
      'The chiselled appearance on a teal dither: the title in a band at the start with buttons at the end, arrows '
      'at both ends of a scroll bar, the compact density and the PC\'s 13-point checks and radios.',
  style: (theme) {
    // Checks and radios 13 square; their reach stays the look's.
    final box = RetroDesktopStyle.from(fixedSize: const Size.square(13));
    return theme.copyWith(
      appearance: RetroDesktopAppearance.chisel,
      desktop: RetroDesktopPattern.dither,
      titleBar: const RetroDesktopTitleBar(
        finish: RetroDesktopTitleFinish.band,
        centerTitle: false,
        controls: RetroDesktopTitleControls.buttons,
      ),
      scrollArrows: RetroDesktopScrollArrows.split,
      density: RetroDesktopDensity.compact,
      checkboxTheme: box,
      radioTheme: box,
    );
  },
  colors: (brightness) {
    final dark = brightness == Brightness.dark;
    return RetroDesktopThemeData.classic(brightness).colors.copyWith(
      desktop: dark ? const Color(0xFF0B4A4A) : const Color(0xFF008080),
      desktopThreadDark: dark
          ? const Color(0xFF083838)
          : const Color(0xFF006A6A),
    );
  },
);

/// Graphite: greys with no hue anywhere, built fine.
final RetroDesktopPreset graphite = (
  name: 'Graphite',
  description:
      'Greys with no hue anywhere, built fine: a hairline bevel, sharper buttons under heavier rings, 14-point '
      'checks and radios, the compact density, capsule tags, a wide focus ring, a pencil hatch on the desk, dithered '
      'title bars and the scroll arrows together at the end.',
  style: (theme) => theme.copyWith(
    desktop: const RetroDesktopPattern.bitmap([
      '10000000',
      '01000000',
      '00100000',
      '00010000',
      '00001000',
      '00000100',
      '00000010',
      '00000001',
    ]),
    titleBar: const RetroDesktopTitleBar(
      finish: RetroDesktopTitleFinish.dither,
    ),
    shapes: RetroDesktopShapes.platinum.copyWith(
      button: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(2)),
      ),
    ),
    // A bevel of half a point a step: a single device pixel on a 2x screen.
    bevel: const RetroDesktopBevel(depth: .5),
    strokes: const RetroDesktopStrokes(heavy: 3),
    focus: RetroDesktopFocusRing(
      color: theme.colors.highlight,
      width: 3,
      gap: 2,
    ),
    scrollArrows: RetroDesktopScrollArrows.together,
    density: RetroDesktopDensity.compact,
    // Checks and radios 14 square; their reach stays the look's.
    checkboxTheme: RetroDesktopStyle.from(fixedSize: const Size.square(14)),
    radioTheme: RetroDesktopStyle.from(fixedSize: const Size.square(14)),
    // Tags as capsules.
    tagTheme: RetroDesktopStyle.from(shape: const StadiumBorder()),
  ),
  colors: (brightness) {
    final dark = brightness == Brightness.dark;
    return RetroDesktopColors.from(
      primary: dark ? const Color(0xFFA8A8A8) : const Color(0xFF3E3E3E),
      brightness: brightness,
    ).copyWith(
      desktop: dark ? const Color(0xFF2A2A2A) : const Color(0xFFBDBDBD),
      desktopThreadDark: dark
          ? const Color(0xFF3A3A3A)
          : const Color(0xFF9A9A9A),
    );
  },
);

/// One-bit: its colours are the point, black and white only.
final RetroDesktopPreset oneBit = (
  name: 'One-bit',
  description:
      'Its colours are the point: black and white only, every edge in ink. Its style: square corners on a checkered '
      'desk, solid title bars, heavy rings, 12-point checks and radios and a dotted focus rectangle inside the part. '
      'An app with a pixel face of '
      'its own puts it in RetroDesktopTypeface.chrome.',
  style: (theme) {
    // Checks and radios 12 square; their reach stays the look's.
    final box = RetroDesktopStyle.from(fixedSize: const Size.square(12));
    return theme.copyWith(
      shapes: RetroDesktopShapes.chisel,
      desktop: RetroDesktopPattern.checker,
      titleBar: RetroDesktopTitleBar.platinum,
      strokes: const RetroDesktopStrokes(heavy: 3),
      focus: RetroDesktopFocusRing(
        color: theme.colors.text,
        width: 1,
        gap: 3,
        inside: true,
        dotted: true,
      ),
      checkboxTheme: box,
      radioTheme: box,
    );
  },
  colors: (brightness) {
    final dark = brightness == Brightness.dark;
    const black = Color(0xFF000000), white = Color(0xFFFFFFFF);
    final ink = dark ? white : black, paper = dark ? black : white;
    return RetroDesktopThemeData.classic(brightness).colors.copyWith(
      desktop: paper,
      desktopThreadLight: paper,
      desktopThreadDark: ink,
      platinum: paper,
      platinumLight: paper,
      platinumDark: paper,
      bevelLight: ink,
      bevelDark: ink,
      bevelDarker: ink,
      outline: ink,
      control: ink,
      controlSurface: paper,
      paper: paper,
      paperDim: paper,
      divider: ink,
      text: ink,
      textSecondary: ink,
      textTertiary: ink,
      highlight: ink,
      highlightDark: ink,
      highlightMid: ink,
      highlightContainer: ink,
      onHighlight: paper,
      highlightSurfaceTop: ink,
      highlightSurfaceMiddle: ink,
      highlightSurfaceBottom: ink,
      thumbTop: paper,
      thumbBottom: paper,
      hatch: ink,
      shade: ink,
      titleBoxDark: ink,
      titleBoxLight: paper,
    );
  },
);

/// Workstation: a hard two-pixel bevel and the aligned mono face to read, in the default's colours.
final RetroDesktopPreset workstation = (
  name: 'Workstation',
  description:
      "A hard two-pixel bevel that sinks when pressed, bricks on the desk, a gradient title bar with its title at the "
      "start and buttons at the end, split scroll arrows, the comfortable density, 16-point checks and radios, "
      "controls at least 36 high and the aligned mono face to read, as a terminal's.",
  style: (theme) {
    // Checks and radios 16 square; their reach stays the look's.
    final box = RetroDesktopStyle.from(fixedSize: const Size.square(16));
    // Buttons, fields and popups at least 36 high, growing with their words.
    final tall = RetroDesktopStyle.from(minimumSize: const Size(0, 36));
    return theme.copyWith(
      bevel: const RetroDesktopBevel(depth: 2, hard: true, insetOnPress: true),
      desktop: RetroDesktopPattern.bricks,
      titleBar: const RetroDesktopTitleBar(
        finish: RetroDesktopTitleFinish.gradient,
        centerTitle: false,
        controls: RetroDesktopTitleControls.buttons,
      ),
      scrollArrows: RetroDesktopScrollArrows.split,
      density: RetroDesktopDensity.comfortable,
      typeface: const RetroDesktopTypeface(
        body: RetroDesktopTypeface.atkinsonMono,
      ),
      checkboxTheme: box,
      radioTheme: box,
      defaultButtonTheme: tall,
      buttonTheme: tall,
      textFieldTheme: tall,
      optionTheme: tall,
    );
  },
  colors: (brightness) => RetroDesktopThemeData.classic(brightness).colors,
);

/// Paper: rounder corners, a deeper soft bevel and one reading face, in warm paper and terracotta.
final RetroDesktopPreset paper = (
  name: 'Paper',
  description:
      'Rounder corners, a deeper soft bevel, a plain title bar, one reading face for every word and figure, the '
      'comfortable density, 20-point checks and radios and controls at least 40 high, on a woven desk; its own '
      'colours are warm paper and a terracotta accent.',
  style: (theme) {
    // Checks and radios 20 square; their reach stays the look's.
    final box = RetroDesktopStyle.from(fixedSize: const Size.square(20));
    // Buttons, fields and popups at least 40 high, growing with their words.
    final tall = RetroDesktopStyle.from(minimumSize: const Size(0, 40));
    return theme.copyWith(
      desktop: RetroDesktopPattern.weave,
      shapes: const RetroDesktopShapes(
        small: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        medium: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(6)),
        ),
        large: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        button: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
      bevel: const RetroDesktopBevel(depth: 2),
      titleBar: const RetroDesktopTitleBar(
        finish: RetroDesktopTitleFinish.plain,
      ),
      typeface: const RetroDesktopTypeface(
        chrome: RetroDesktopTypeface.atkinsonNext,
        mono: RetroDesktopTypeface.atkinsonNext,
      ),
      textStyles: const RetroDesktopTextStyles(
        chrome: TextStyle(fontWeight: FontWeight.w600),
      ),
      density: RetroDesktopDensity.comfortable,
      checkboxTheme: box,
      radioTheme: box,
      defaultButtonTheme: tall,
      buttonTheme: tall,
      textFieldTheme: tall,
      optionTheme: tall,
    );
  },
  colors: (brightness) {
    final dark = brightness == Brightness.dark;
    return RetroDesktopColors.from(
      primary: dark ? const Color(0xFFE08A62) : const Color(0xFFB5542D),
      brightness: brightness,
      surface: dark ? const Color(0xFF2B2520) : const Color(0xFFF4EBDD),
    ).copyWith(
      desktop: dark ? const Color(0xFF3A2F26) : const Color(0xFFE3D3BC),
      desktopThreadDark: dark
          ? const Color(0xFF4A3D31)
          : const Color(0xFFD2BE9F),
    );
  },
);
