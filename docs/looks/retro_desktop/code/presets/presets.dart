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
      'An app with a pixel typeface of '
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
    final classic = RetroDesktopThemeData.classic(brightness).colors;
    return classic.copyWith(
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
      markLabel: ink,
      iconPage: paper,
      iconFold: paper,
      iconLine: ink,
      // The charts' own hatches tell the series apart.
      chartTones: List.filled(5, ink),
      // The marks in the small pictures, which are black on white in both modes.
      illustration: classic.illustration.copyWith(
        note: black,
        stop: black,
        caution: white,
      ),
    );
  },
);

/// The orange a Unix workstation framed the window in use with.
Color _inUse(Brightness brightness) => brightness == Brightness.dark
    ? const Color(0xFFEDA870)
    : const Color(0xFFE8893A);

/// Workstation: a Unix workstation of the nineties, after CDE: clay plates, teal bars and an orange frame round what is
/// in use.
final RetroDesktopPreset workstation = (
  name: 'Workstation',
  description:
      "A Unix workstation of the nineties: warm clay plates with a hard two-pixel bevel that sinks when pressed, "
      "wells of darker clay, an orange frame and an orange title bar on the window in use, teal keys, a woven teal "
      "desk, square corners and a bold sans in place of the pixel face.",
  style: (theme) {
    final colors = theme.colors;
    final inUse = _inUse(colors.brightness);
    // Checks and radios 16 square, orange while chosen; their reach stays the look's.
    final box = RetroDesktopStyle(
      fixedSize: const WidgetStatePropertyAll(Size.square(16)),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected) ? inUse : null,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? const Color(0xFF1A1512)
            : null,
      ),
    );
    // Buttons, fields and popups at least 36 high, growing with their words.
    final tall = RetroDesktopStyle.from(minimumSize: const Size(0, 36));
    // Round the window, dialog or sheet in use.
    final frame = BorderSide(color: inUse, width: 5);
    final framed = RetroDesktopStyle.from(side: frame);
    return theme.copyWith(
      shapes: RetroDesktopShapes.chisel,
      bevel: const RetroDesktopBevel(depth: 2, hard: true, insetOnPress: true),
      desktop: RetroDesktopPattern.dither,
      titleBar: RetroDesktopTitleBar(
        finish: RetroDesktopTitleFinish.band,
        color: inUse,
        textColor: const Color(0xFF1A1512),
      ),
      windowTheme: RetroDesktopStyle(
        side: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? frame : null,
        ),
      ),
      dialogTheme: framed,
      sheetTheme: framed,
      focus: RetroDesktopFocusRing(color: colors.text, width: 2, gap: 0),
      scrollArrows: RetroDesktopScrollArrows.split,
      typeface: const RetroDesktopTypeface(
        chrome: RetroDesktopTypeface.atkinsonNext,
      ),
      textStyles: const RetroDesktopTextStyles(
        chrome: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        small: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        sub: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        head: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        big: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        title: TextStyle(fontSize: 36, fontWeight: FontWeight.w700),
      ),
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
      primary: dark ? const Color(0xFF539FB2) : const Color(0xFF2A6678),
      brightness: brightness,
      surface: dark ? const Color(0xFF4A3F3A) : const Color(0xFFC6B2A8),
    ).copyWith(
      highlightContainer: dark
          ? const Color(0xFF2B4850)
          : const Color(0xFF93B2B9),
      desktop: dark ? const Color(0xFF16323A) : const Color(0xFF3F8394),
      desktopThreadDark: dark
          ? const Color(0xFF0F252C)
          : const Color(0xFF2F6E80),
      bevelLight: dark ? const Color(0xFF85756C) : const Color(0xFFEFE4DD),
      bevelDark: dark ? const Color(0xFF2C2420) : const Color(0xFF8A766C),
      bevelDarker: dark ? const Color(0xFF1B1512) : const Color(0xFF5C4D46),
      outline: dark ? const Color(0xFF120E0C) : const Color(0xFF3B302B),
      control: dark ? const Color(0xFF120E0C) : const Color(0xFF3B302B),
      paper: dark ? const Color(0xFF332A26) : const Color(0xFFB3A198),
      paperDim: dark ? const Color(0xFF2C2420) : const Color(0xFFA9978E),
      controlSurface: dark ? const Color(0xFF6A5B53) : const Color(0xFFD9C9C0),
      divider: dark ? const Color(0xFF5A4D47) : const Color(0xFF97857B),
      text: dark ? const Color(0xFFF6EEE9) : const Color(0xFF14100E),
      textSecondary: dark ? const Color(0xFFD9CCC4) : const Color(0xFF2F2622),
      textTertiary: dark ? const Color(0xFFCBBCB3) : const Color(0xFF382E29),
    );
  },
);

/// Paper: rounder corners, a deeper soft bevel and one reading face, in warm paper and terracotta.
final RetroDesktopPreset paper = (
  name: 'Paper',
  description:
      'Rounder corners, a deeper soft bevel, a plain title bar, one reading typeface for every word and figure, the '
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
        chrome: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        small: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
        sub: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        head: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
        big: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
        title: TextStyle(fontSize: 36, fontWeight: FontWeight.w600),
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
    final colors = RetroDesktopColors.from(
      primary: dark ? const Color(0xFFE08A62) : const Color(0xFFB5542D),
      brightness: brightness,
      surface: dark ? const Color(0xFF2B2520) : const Color(0xFFF4EBDD),
    );
    return colors.copyWith(
      // Shadows in its own ink, not the default's indigo.
      shade: dark ? null : colors.text,
      desktop: dark ? const Color(0xFF3A2F26) : const Color(0xFFE3D3BC),
      desktopThreadDark: dark
          ? const Color(0xFF4A3D31)
          : const Color(0xFFD2BE9F),
    );
  },
);
