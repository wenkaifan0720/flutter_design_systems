/// Studio's theme: its colours in light and dark mode, its type, its measures,
/// its motion, its density, and the [StudioTheme] every app installs once in
/// its `builder:`.
library;

import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoLocalizations, DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'glyphs.dart';
import 'signature.dart';
import 'parts/fonts.dart';
import 'transitions.dart' show studioPageTransitions;

// Below this chroma an indicator is a white or a grey: a light with no hue of
// its own, which keeps the set it lights hue-free.
const double _hueFreeChroma = 10;

// The tone of that light itself, where it shows through the dark by day.
const double _hueFreeLightTone = 90;

/// How one part of Studio looks, as Material's `ButtonStyle` is: every slot a
/// `WidgetStateProperty`, read from a part's `style:` first, then from its
/// component theme on [StudioThemeData], then from the look's own default.
///
/// ```dart
/// const wide = StudioStyle(padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)));
/// ```
typedef StudioStyle = RawStyle;

/// How tight Studio's controls stand: [RawDensity.standard] (a 44 px
/// key), [RawDensity.comfortable] (40) or [RawDensity.compact] (36). A
/// control's tap target stays at the minimum for the input whatever the
/// density.
typedef StudioDensity = RawDensity;

/// Studio's measures. The corners, the light (always from the top) and the
/// three depths are the look's and are not settings: a key, a pane and a
/// panel are cut the same way on every app.
abstract final class StudioMetrics {
  /// A key's height at [RawDensity.standard], before density: every
  /// control that shares a row takes it.
  static const double controlHeight = 44;

  /// A list row's height on a display or a panel, before density.
  static const double rowHeight = 52;

  /// The width of a focused surface's lit edge, hugging its outline.
  static const double focusWidth = 1.5;

  /// How far a pressed key sinks.
  static const double pressTravel = 1.5;

  /// The widest a form, a dialog or a reading column stands.
  static const double readingWidth = 600;

  /// An indicator lamp's diameter.
  static const double lampSize = 8;

  /// The lip of a recess round the keys it holds (a bank, a slot): the inset
  /// that makes their corners concentric with its own.
  static const double recessInset = 4;

  /// The lip a fitted part leaves round what rides in it, thinner than a
  /// recess (a lamp in its bezel, a photograph in its key's edge, a trace in
  /// its readout window): fitted, not set in.
  static const double lip = 3;

  /// How far a timeline's lamp drops from its row's top, to stand on the
  /// line of its title's capitals.
  static const double lampDrop = 5;

  /// Below this an avatar's edge narrows from [lip] to a hair.
  static const double smallAvatar = 32;

  /// The height from which a sunk surface is a pane a page reads on (a
  /// display, a list's glass), not a slot: its lip casts a deeper shadow.
  static const double paneDepthFrom = 48;

  /// From this window width a tablet's: the places are a rail, a sheet
  /// stands 560 wide, a segmented bank stops spanning the width.
  static const double tablet = 600;

  /// From this window width a desk's: the places are a side panel, and a
  /// page lays its groups side by side.
  static const double desk = 1024;
}

/// Glyph sizes, from a field's small affordance to a dish's glyph.
abstract final class StudioIconSizes {
  /// A small affordance inside a field or a row (a chevron, a clear key).
  static const double small = 14;

  /// A glyph beside text in a control.
  static const double medium = 18;

  /// A key's or a bar's glyph.
  static const double regular = 20;

  /// A large key's glyph.
  static const double large = 24;

  /// A glyph standing for a whole pane (an empty state's dish, a picture's place).
  static const double huge = 28;
}

/// Studio's spacing, on a 4 px grid ([RawSpacingScope] declares it).
abstract final class StudioSpacing {
  /// The grid every gap, inset and offset stands on.
  static const double grid = 4;

  /// Half the grid, only inside one small part: a meter's segments from
  /// their window, a bank key's glyph from its legend, a subtitle from its
  /// title, the rows of the side panel, half the gap between a bank's keys.
  static const double hair = grid / 2;

  /// Inside a control: a lamp and its text, an icon and its text.
  static const double tight = 4;

  /// Between a label and its field, between the lines of one item.
  static const double small = 8;

  /// Between keys in a row; the page margin on a phone.
  static const double medium = 12;

  /// A panel's and a row's inset.
  static const double regular = 16;

  /// Between groups; the page margin on a tablet.
  static const double large = 24;

  /// Between sections; the page margin on a desktop.
  static const double extraLarge = 32;

  /// Above a page's first heading on a wide screen.
  static const double huge = 48;

  /// The page margin for a window [width] wide: 12 on a phone (panels sit in
  /// the chassis as modules in a rack), 24 on a tablet, 32 on a desktop.
  static double pageMargin(double width) => width >= StudioMetrics.desk
      ? extraLarge
      : width >= StudioMetrics.tablet
      ? large
      : medium;
}

/// Studio's motion, from the objects: springs, critically damped unless the object has a click in it (a knob's
/// detent). Each role is a spring an app can change on [StudioThemeData.motion], as the overlays, tabs and toasts
/// that run them take one; the parts run them through [RawMotionPolicy], which honours Reduce Motion and
/// [RawMotionScope]. A part's style can give its own [RawMotion] (`RawStyle.motion`), a timed one included.
///
/// ```dart
/// StudioThemeData.dark().copyWith(motion: const StudioMotion(press: RawSpringMotion(dampingRatio: .8, stiffness: 1400)))
/// ```
@immutable
class StudioMotion with Diagnosticable {
  /// The roles given; each left out is the look's.
  const StudioMotion({
    this.press = const RawSpringMotion(dampingRatio: 1, stiffness: 2200),
    this.toggle = const RawSpringMotion(dampingRatio: 1, stiffness: 2000),
    this.detent = const RawSpringMotion(dampingRatio: 0.72, stiffness: 1800),
    this.move = const RawSpringMotion(dampingRatio: 1, stiffness: 2000),
    this.lamp = const RawSpringMotion(dampingRatio: 1, stiffness: 2000),
    this.overlay = const RawSpringMotion(dampingRatio: 1, stiffness: 650),
  });

  /// The look's own.
  static const StudioMotion standard = StudioMotion();

  /// A key sinking under a press and coming back: settled (within 1%) in about 142 ms.
  final RawSpringMotion press;

  /// A toggle's cap snapping through its throw: settled in about 148 ms.
  final RawSpringMotion toggle;

  /// A knob settling into its detent: a little under critical, the click.
  final RawSpringMotion detent;

  /// A fader's cap or a lit bar moving to a new place by itself (a key, a tab): settled in about 148 ms, so a held
  /// arrow key never outruns it.
  final RawSpringMotion move;

  /// A lamp warming up or going dark (a hover, a chosen row): settled in about 148 ms.
  final RawSpringMotion lamp;

  /// A dialog, a drawer, a menu or a message arriving or leaving.
  final RawSpringMotion overlay;

  /// A copy with the given roles replaced.
  StudioMotion copyWith({
    RawSpringMotion? press,
    RawSpringMotion? toggle,
    RawSpringMotion? detent,
    RawSpringMotion? move,
    RawSpringMotion? lamp,
    RawSpringMotion? overlay,
  }) => StudioMotion(
    press: press ?? this.press,
    toggle: toggle ?? this.toggle,
    detent: detent ?? this.detent,
    move: move ?? this.move,
    lamp: lamp ?? this.lamp,
    overlay: overlay ?? this.overlay,
  );

  /// [a] before half way, [b] from there: a spring does not blend.
  static StudioMotion lerp(StudioMotion a, StudioMotion b, double t) =>
      t < 0.5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is StudioMotion &&
      other.press == press &&
      other.toggle == toggle &&
      other.detent == detent &&
      other.move == move &&
      other.lamp == lamp &&
      other.overlay == overlay;

  @override
  int get hashCode => Object.hash(press, toggle, detent, move, lamp, overlay);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const d = StudioMotion.standard;
    properties
      ..add(
        DiagnosticsProperty<RawMotion>('press', press, defaultValue: d.press),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'toggle',
          toggle,
          defaultValue: d.toggle,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'detent',
          detent,
          defaultValue: d.detent,
        ),
      )
      ..add(DiagnosticsProperty<RawMotion>('move', move, defaultValue: d.move))
      ..add(DiagnosticsProperty<RawMotion>('lamp', lamp, defaultValue: d.lamp))
      ..add(
        DiagnosticsProperty<RawMotion>(
          'overlay',
          overlay,
          defaultValue: d.overlay,
        ),
      );
  }
}

/// Studio's colours by role.
///
/// The metal is chrome: [chassis], [panel] and [bar] (each with its lower
/// tone), printed with [legend] and [legendMuted], cut with [groove]. The
/// glass is content: [display] with [onDisplay], and the [readout] windows:
/// in dark mode dark glass whose figures glow in [indicator], in light mode pale glass
/// lit from behind in [indicator]'s hue, its figures [readoutLit]. [indicator]
/// is the one accent (amber in the anodised preset),
/// the light of a lamp, a backlit key or a lit legend ([litLegend] where a lit
/// word must still read on the metal in light mode). [danger] is the meaning of a
/// live recording or a failure, nothing else.
@immutable
class StudioColors with Diagnosticable {
  /// Colours given one by one; [StudioColors.light] and [StudioColors.dark]
  /// are the look's own. The last six (`lampEdge` to `keyDangerLegend`) may be left out: each is then drawn from the
  /// colours it sits on, as its getter says.
  const StudioColors({
    required this.brightness,
    required this.chassis,
    required this.chassisLow,
    required this.panel,
    required this.panelLow,
    required this.bar,
    required this.barLow,
    required this.legend,
    required this.legendMuted,
    required this.groove,
    required this.edgeLight,
    required this.display,
    required this.displayLow,
    required this.onDisplay,
    required this.onDisplayMuted,
    required this.displayLine,
    required this.readout,
    required this.readoutLow,
    required this.key,
    required this.keyLow,
    required this.onKey,
    required this.disabled,
    required this.slot,
    required this.cap,
    required this.capLow,
    required this.indicator,
    required this.onIndicator,
    required this.litLegend,
    required this.lampOff,
    required this.danger,
    required this.onDanger,
    required this.dangerLegend,
    required this.focusRing,
    required this.shadow,
    this._lampEdge,
    this._onLitKey,
    this._onReadoutMuted,
    this._readoutLit,
    this._readoutDim,
    this._keyDangerLegend,
  });

  /// The gear in a bright room: light silver anodised panels, pale warm
  /// glass displays with graphite text, readout windows of pale glass lit
  /// amber from behind (as a backlit LCD is in light mode).
  const StudioColors.light()
    : brightness = Brightness.light,
      chassis = const Color(0xFFBEC2C7),
      chassisLow = const Color(0xFFB2B6BC),
      panel = const Color(0xFFE3E5E8),
      panelLow = const Color(0xFFD2D5D9),
      bar = const Color(0xFFE9EBED),
      barLow = const Color(0xFFD5D8DC),
      legend = const Color(0xFF202328),
      legendMuted = const Color(0xFF4B5058),
      groove = const Color(0x2E000000),
      edgeLight = const Color(0xCCFFFFFF),
      // Pale glass with a faint green-grey tint, a shade under the metal
      // round it: its own material, set in rather than laid on (cream read
      // as card stock, untinted grey as the metal itself).
      display = const Color(0xFFDFE4E2),
      displayLow = const Color(0xFFD3D9D7),
      onDisplay = const Color(0xFF1A1C1F),
      onDisplayMuted = const Color(0xFF4D5056),
      displayLine = const Color(0x17000000),
      readout = const Color(0xFFF7E0BC),
      readoutLow = const Color(0xFFF0D2A2),
      key = const Color(0xFFF6F7F8),
      keyLow = const Color(0xFFD9DCE0),
      onKey = const Color(0xFF202328),
      disabled = const Color(0xFF8E939A),
      slot = const Color(0xFF2B2E33),
      cap = const Color(0xFFF2F3F5),
      capLow = const Color(0xFFB4B9BF),
      indicator = const Color(0xFFFFAE3A),
      onIndicator = const Color(0xFF2A1700),
      litLegend = const Color(0xFF7D4000),
      lampOff = const Color(0xFF6E6A62),
      danger = const Color(0xFFC4281C),
      onDanger = const Color(0xFFFFFFFF),
      dangerLegend = const Color(0xFFA0140E),
      focusRing = const Color(0xFF9A5200),
      shadow = const Color(0xFF000000),
      // The figures 1.0 drew on the lit glass: the amber deepened to read there.
      _readoutLit = const Color(0xFF835300),
      _readoutDim = const Color(0xFF95733A),
      _lampEdge = null,
      _onLitKey = null,
      _onReadoutMuted = null,
      _keyDangerLegend = null;

  /// The same gear in low light: graphite panels, dark glass displays with
  /// warm-white text, legends faintly backlit.
  const StudioColors.dark()
    : brightness = Brightness.dark,
      chassis = const Color(0xFF0E0F11),
      chassisLow = const Color(0xFF0A0A0C),
      panel = const Color(0xFF292B2F),
      panelLow = const Color(0xFF1F2124),
      bar = const Color(0xFF2C2E32),
      barLow = const Color(0xFF212326),
      legend = const Color(0xFFE8E2D6),
      legendMuted = const Color(0xFFA8A296),
      groove = const Color(0x8C000000),
      edgeLight = const Color(0x1FFFFFFF),
      display = const Color(0xFF131518),
      displayLow = const Color(0xFF0B0C0E),
      onDisplay = const Color(0xFFF1EBDF),
      onDisplayMuted = const Color(0xFFABA599),
      displayLine = const Color(0x14FFFFFF),
      readout = const Color(0xFF0E0F11),
      readoutLow = const Color(0xFF060607),
      key = const Color(0xFF3A3D42),
      keyLow = const Color(0xFF282A2E),
      onKey = const Color(0xFFE8E2D6),
      disabled = const Color(0xFF6C6A66),
      slot = const Color(0xFF08090A),
      cap = const Color(0xFF8A8E95),
      capLow = const Color(0xFF4A4E54),
      indicator = const Color(0xFFFFAE3A),
      onIndicator = const Color(0xFF2A1700),
      litLegend = const Color(0xFFFFB547),
      lampOff = const Color(0xFF5A4E3C),
      danger = const Color(0xFFFF5446),
      onDanger = const Color(0xFF1F0402),
      dangerLegend = const Color(0xFFFF7468),
      focusRing = const Color(0xFFFFAE3A),
      shadow = const Color(0xFF000000),
      // The unlit lamp's edge and a destructive key's legend as 1.0 drew them.
      _lampEdge = const Color(0xFF9A8C77),
      _keyDangerLegend = const Color(0xFFFF8276),
      _onLitKey = null,
      _onReadoutMuted = null,
      _readoutLit = null,
      _readoutDim = null;

  /// Light mode (a bright room) or dark mode (low light).
  final Brightness brightness;

  /// The frame round the panels: the page behind everything.
  final Color chassis;

  /// The chassis's lower tone (its gradient falls to it).
  final Color chassisLow;

  /// A panel module's metal, lit from the top.
  final Color panel;

  /// The panel's lower tone.
  final Color panelLow;

  /// The faceplate of the top bar and the bottom bar.
  final Color bar;

  /// The bar's lower tone.
  final Color barLow;

  /// Text printed on the metal.
  final Color legend;

  /// Secondary print on the metal, readable on every metal it is printed on:
  /// the chassis, a panel and a bar, at their tops and their lower tones.
  final Color legendMuted;

  /// A machined groove's dark line.
  final Color groove;

  /// The light catching a top edge (and a groove's lower lip).
  final Color edgeLight;

  /// A glass display's surface at its top.
  final Color display;

  /// The display's lower tone.
  final Color displayLow;

  /// Text on a display.
  final Color onDisplay;

  /// Supporting text on a display, readable on its glass and on the metal
  /// round it (a row laid on a panel or on the chassis).
  final Color onDisplayMuted;

  /// A rule between rows on a display.
  final Color displayLine;

  /// A readout window's glass: in dark mode dark, in light mode pale and lit from
  /// behind by the indicator.
  final Color readout;

  /// The readout's lower tone.
  final Color readoutLow;

  /// A key's cap at its top.
  final Color key;

  /// The key's lower tone.
  final Color keyLow;

  /// A key's legend.
  final Color onKey;

  /// A legend that cannot be pressed.
  final Color disabled;

  /// The dark slot a toggle's or a fader's cap rides in.
  final Color slot;

  /// A toggle's or a fader's metal cap at its top.
  final Color cap;

  /// The cap's lower tone.
  final Color capLow;

  /// The indicator light: a lit lamp, a backlit key, a glowing readout. The
  /// one accent.
  final Color indicator;

  /// Text on a lit key's cap.
  final Color onIndicator;

  /// A lit legend on the metal, a display or a key: [indicator] in dark mode, a
  /// deeper amber in light mode, readable on each.
  final Color litLegend;

  /// A lamp that is off: a dark dimple.
  final Color lampOff;

  /// A live recording, a failure, a destructive key's light.
  final Color danger;

  /// Text on [danger].
  final Color onDanger;

  /// A destructive legend on the metal or a display, readable on each.
  final Color dangerLegend;

  /// The keyboard focus ring, standing out from the metal and the keys.
  final Color focusRing;

  /// Every cast and inner shadow.
  final Color shadow;

  /// The glow round a lit lamp or a backlit legend.
  Color get glow => indicator.withValues(alpha: 0.55);

  final Color? _lampEdge, _onLitKey, _onReadoutMuted, _readoutLit, _readoutDim;
  final Color? _keyDangerLegend;

  /// An unlit lamp's edge: the bezel round its dark glass, an unlit star's outline. The colour given, else in dark mode
  /// [lampOff] a third of the way to [legend] (the look's own night stores the edge 1.0 drew), in light mode [lampOff].
  Color get lampEdge =>
      _lampEdge ??
      (brightness == Brightness.dark
          ? Color.lerp(lampOff, legend, 0.3)!
          : lampOff);

  /// A destructive plain key's legend: the colour given, else [dangerLegend].
  Color get keyDangerLegend => _keyDangerLegend ?? dangerLegend;

  /// The light where it shows through the dark: in a switch's or a fader's
  /// slot, in the graphite main key's lamp and legend. [indicator], save in
  /// light mode in a set under a white light: the silver is too bright for a white
  /// light to read on, so there [indicator] is text colour, and this is the white.
  Color get lightInDark {
    final light = RawHct.fromColor(indicator);
    return brightness == Brightness.light &&
            light.chroma < _hueFreeChroma &&
            light.tone < 50
        ? light.withTone(_hueFreeLightTone).toColor()
        : indicator;
  }

  /// The main key's cap: graphite in light and dark mode, so its legend can be lit.
  /// (Amber means on: the main key is not filled with it; its legend and
  /// its lamp are lit.)
  Color get litKey => brightness == Brightness.dark
      // By night a pale graphite cap, the brightest key on the bar, so the
      // main key leads (a black cap sank into the dark bar).
      ? const Color(0xFF4A4D53)
      : const Color(0xFF3A3D42);

  /// The main key's lower tone.
  Color get litKeyLow => brightness == Brightness.dark
      ? const Color(0xFF34373C)
      : const Color(0xFF26282C);

  /// The main key's lit legend: the colour given, else the indicator a little whiter.
  Color get onLitKey =>
      _onLitKey ?? Color.lerp(lightInDark, const Color(0xFFFFFFFF), 0.12)!;

  /// A destructive main key's lit legend: red light, readable on [litKey].
  Color get onLitKeyDanger => const Color(0xFFFF8A7E);

  /// The main key's legend with no power: unlit, still readable.
  Color get onLitKeyOff => const Color(0xFFA19C92);

  /// Whether the readout windows are pale glass lit from behind (in light mode)
  /// rather than dark glass (in dark mode), read off [readout] itself.
  bool get litReadout => readout.computeLuminance() > 0.4;

  /// Text on a readout window's glass: warm white on the dark glass; on the
  /// lit glass a near-black in the glass's own hue (warm on the look's amber
  /// pane).
  Color get onReadout => litReadout
      ? _paneInk(const Color(0xFF2A2116))
      : _nightInk(const Color(0xFFF1EBDF));

  /// Supporting text on a readout window's glass (a drum's figures round the chosen one): the colour given, else the
  /// look's muted text colour in the glass's hue.
  Color get onReadoutMuted =>
      _onReadoutMuted ??
      (litReadout
          ? _paneInk(const Color(0xFF5E4C33))
          : _nightInk(const Color(0xFFBDB6A8)));

  // [ink] as the look prints it on its own lit pane; on a pane lit in
  // another hue, the same depth in that pane's hue, at no more chroma than
  // the pane's own, so a blue pane's words are a blue-black, not the amber
  // pane's brown, and an ice pane's a plain black.
  Color _paneInk(Color ink) {
    if (readout == const StudioColors.light().readout) return ink;
    final own = RawHct.fromColor(ink);
    final pane = RawHct.fromColor(readout);
    return pane
        .withChroma(math.min(own.chroma, pane.chroma))
        .withTone(own.tone)
        .toColor();
  }

  // [ink] on the dark glass: the look's warm white, or under a light with
  // no hue of its own, that light's white.
  Color _nightInk(Color ink) {
    final light = RawHct.fromColor(indicator);
    if (light.chroma >= _hueFreeChroma) return ink;
    final own = RawHct.fromColor(ink);
    return light
        .withChroma(math.min(own.chroma, light.chroma))
        .withTone(own.tone)
        .toColor();
  }

  // Whether [indicator] is a white or a grey: a light with no hue of its
  // own.
  bool get _hueFreeLight => RawHct.fromColor(indicator).chroma < _hueFreeChroma;

  /// A readout's lit figures and segments: the colour given, else [indicator] glowing on the dark glass, on the lit
  /// glass the indicator half-way to the pane's colour (as a backlit LCD's figures are dark), under a white light the
  /// pane's own near-black ([onReadout]). The look's own day stores the figures 1.0 drew.
  Color get readoutLit =>
      _readoutLit ??
      (litReadout
          ? (_hueFreeLight ? onReadout : Color.lerp(indicator, onReadout, 0.5)!)
          : indicator);

  /// A dimmer light on a readout (a third trace): the colour given, else [readoutLit] a little under half-way to the
  /// glass.
  Color get readoutDim => _readoutDim ?? Color.lerp(readoutLit, readout, 0.45)!;

  /// The glow round a readout's lit figures: on the dark glass only; the lit
  /// glass is lit from behind, and its figures stay sharp.
  List<Shadow> readoutGlow(
    Color light, {
    double alpha = 0.55,
    double blur = 6,
  }) => litReadout
      ? const []
      : [
          Shadow(
            color: light.withValues(alpha: alpha),
            blurRadius: blur,
          ),
        ];

  /// The dimming over a page under a dialog or a sheet.
  Color get scrim =>
      shadow.withValues(alpha: brightness == Brightness.dark ? 0.62 : 0.38);

  /// The same as [textOn].
  @Deprecated('Use textOn. This was deprecated in studio_ui 4.1.0.')
  static Color wordsOn(Color fill) => textOn(fill);

  /// Black or white text, whichever reads better on [fill].
  static Color textOn(Color fill) =>
      RawPalette.contrastRatio(const Color(0xFF000000), fill) >=
          RawPalette.contrastRatio(const Color(0xFFFFFFFF), fill)
      ? const Color(0xFF1A1206)
      : const Color(0xFFFFFFFF);

  /// A copy with the given colours replaced.
  StudioColors copyWith({
    Color? chassis,
    Color? chassisLow,
    Color? panel,
    Color? panelLow,
    Color? bar,
    Color? barLow,
    Color? legend,
    Color? legendMuted,
    Color? groove,
    Color? edgeLight,
    Color? display,
    Color? displayLow,
    Color? onDisplay,
    Color? onDisplayMuted,
    Color? displayLine,
    Color? readout,
    Color? readoutLow,
    Color? key,
    Color? keyLow,
    Color? onKey,
    Color? disabled,
    Color? slot,
    Color? cap,
    Color? capLow,
    Color? indicator,
    Color? onIndicator,
    Color? litLegend,
    Color? lampOff,
    Color? focusRing,
    Color? danger,
    Color? onDanger,
    Color? dangerLegend,
    Color? shadow,
    Color? lampEdge,
    Color? onLitKey,
    Color? onReadoutMuted,
    Color? readoutLit,
    Color? readoutDim,
    Color? keyDangerLegend,
  }) => StudioColors(
    brightness: brightness,
    chassis: chassis ?? this.chassis,
    chassisLow: chassisLow ?? this.chassisLow,
    panel: panel ?? this.panel,
    panelLow: panelLow ?? this.panelLow,
    bar: bar ?? this.bar,
    barLow: barLow ?? this.barLow,
    legend: legend ?? this.legend,
    legendMuted: legendMuted ?? this.legendMuted,
    groove: groove ?? this.groove,
    edgeLight: edgeLight ?? this.edgeLight,
    display: display ?? this.display,
    displayLow: displayLow ?? this.displayLow,
    onDisplay: onDisplay ?? this.onDisplay,
    onDisplayMuted: onDisplayMuted ?? this.onDisplayMuted,
    displayLine: displayLine ?? this.displayLine,
    readout: readout ?? this.readout,
    readoutLow: readoutLow ?? this.readoutLow,
    key: key ?? this.key,
    keyLow: keyLow ?? this.keyLow,
    onKey: onKey ?? this.onKey,
    disabled: disabled ?? this.disabled,
    slot: slot ?? this.slot,
    cap: cap ?? this.cap,
    capLow: capLow ?? this.capLow,
    indicator: indicator ?? this.indicator,
    onIndicator: onIndicator ?? this.onIndicator,
    litLegend: litLegend ?? this.litLegend,
    lampOff: lampOff ?? this.lampOff,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    dangerLegend: dangerLegend ?? this.dangerLegend,
    focusRing: focusRing ?? this.focusRing,
    shadow: shadow ?? this.shadow,
    // A stored role follows the colours it is drawn from: changing one of them drops it back to its recipe.
    lampEdge:
        lampEdge ?? (lampOff == null && legend == null ? _lampEdge : null),
    onLitKey: onLitKey ?? (indicator == null ? _onLitKey : null),
    onReadoutMuted:
        onReadoutMuted ??
        (readout == null && indicator == null ? _onReadoutMuted : null),
    readoutLit:
        readoutLit ??
        (readout == null && indicator == null ? _readoutLit : null),
    readoutDim:
        readoutDim ??
        (readout == null &&
                readoutLow == null &&
                indicator == null &&
                readoutLit == null
            ? _readoutDim
            : null),
    keyDangerLegend:
        keyDangerLegend ??
        (dangerLegend == null && key == null && keyLow == null
            ? _keyDangerLegend
            : null),
  );

  /// Between [a] and [b] at [t].
  static StudioColors lerp(StudioColors a, StudioColors b, double t) {
    if (identical(a, b)) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return StudioColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      chassis: c(a.chassis, b.chassis),
      chassisLow: c(a.chassisLow, b.chassisLow),
      panel: c(a.panel, b.panel),
      panelLow: c(a.panelLow, b.panelLow),
      bar: c(a.bar, b.bar),
      barLow: c(a.barLow, b.barLow),
      legend: c(a.legend, b.legend),
      legendMuted: c(a.legendMuted, b.legendMuted),
      groove: c(a.groove, b.groove),
      edgeLight: c(a.edgeLight, b.edgeLight),
      display: c(a.display, b.display),
      displayLow: c(a.displayLow, b.displayLow),
      onDisplay: c(a.onDisplay, b.onDisplay),
      onDisplayMuted: c(a.onDisplayMuted, b.onDisplayMuted),
      displayLine: c(a.displayLine, b.displayLine),
      readout: c(a.readout, b.readout),
      readoutLow: c(a.readoutLow, b.readoutLow),
      key: c(a.key, b.key),
      keyLow: c(a.keyLow, b.keyLow),
      onKey: c(a.onKey, b.onKey),
      disabled: c(a.disabled, b.disabled),
      slot: c(a.slot, b.slot),
      cap: c(a.cap, b.cap),
      capLow: c(a.capLow, b.capLow),
      indicator: c(a.indicator, b.indicator),
      onIndicator: c(a.onIndicator, b.onIndicator),
      litLegend: c(a.litLegend, b.litLegend),
      lampOff: c(a.lampOff, b.lampOff),
      danger: c(a.danger, b.danger),
      onDanger: c(a.onDanger, b.onDanger),
      dangerLegend: c(a.dangerLegend, b.dangerLegend),
      focusRing: c(a.focusRing, b.focusRing),
      shadow: c(a.shadow, b.shadow),
      lampEdge: c(a.lampEdge, b.lampEdge),
      onLitKey: c(a.onLitKey, b.onLitKey),
      onReadoutMuted: c(a.onReadoutMuted, b.onReadoutMuted),
      readoutLit: c(a.readoutLit, b.readoutLit),
      readoutDim: c(a.readoutDim, b.readoutDim),
      keyDangerLegend: c(a.keyDangerLegend, b.keyDangerLegend),
    );
  }

  List<Object> get _all => [
    brightness,
    chassis,
    chassisLow,
    panel,
    panelLow,
    bar,
    barLow,
    legend,
    legendMuted,
    groove,
    edgeLight,
    display,
    displayLow,
    onDisplay,
    onDisplayMuted,
    displayLine,
    readout,
    readoutLow,
    key,
    keyLow,
    onKey,
    disabled,
    slot,
    cap,
    capLow,
    indicator,
    onIndicator,
    litLegend,
    lampOff,
    danger,
    onDanger,
    dangerLegend,
    focusRing,
    shadow,
    lampEdge,
    onLitKey,
    onReadoutMuted,
    readoutLit,
    readoutDim,
    keyDangerLegend,
  ];

  @override
  bool operator ==(Object other) =>
      other is StudioColors && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('panel', panel))
      ..add(ColorProperty('display', display))
      ..add(ColorProperty('indicator', indicator))
      ..add(ColorProperty('danger', danger))
      ..add(ColorProperty('readoutLit', readoutLit))
      ..add(ColorProperty('lampEdge', lampEdge));
  }
}

/// The surface Studio sets its text in: Barlow unless an app gives its own. A [RawTypeface], so the theme takes any
/// surface an app builds ([RawTypeface.fromAsset] included) as it is.
@immutable
class StudioTypeface extends RawTypeface {
  /// A surface of [family], bundled by [package] (null when the app bundles it), whose capitals stand [capHeight] of
  /// its size.
  const StudioTypeface({
    required String super.family,
    super.package,
    super.capHeight = 0.7,
    super.fallback,
  });

  /// Barlow, the look's own.
  static const StudioTypeface barlow = StudioTypeface(
    family: studioFontFamily,
    package: studioFontPackage,
    capHeight: studioCapHeightFactor,
  );
}

/// Studio's type, in its colours. At most four on a screen: a title, body,
/// secondary and one label.
@immutable
class StudioTextTheme with Diagnosticable {
  /// Styles given one by one; [StudioTextTheme.of] derives them.
  const StudioTextTheme({
    required this.display,
    required this.headline,
    required this.title,
    required this.body,
    required this.label,
    required this.secondary,
    required this.legend,
    required this.readout,
    required this.caption,
  });

  /// The scale in [colors], set in [typeface].
  factory StudioTextTheme.of(
    StudioColors colors, {
    RawTypeface typeface = StudioTypeface.barlow,
  }) {
    TextStyle s(double size, double height, FontWeight weight, Color color) =>
        TextStyle(
          inherit: false,
          fontFamily: typeface.fontFamily,
          fontFamilyFallback: typeface.fallback.isEmpty
              ? null
              : typeface.fallback,
          fontSize: size,
          height: height / size,
          fontWeight: weight,
          color: color,
          leadingDistribution: TextLeadingDistribution.even,
          textBaseline: TextBaseline.alphabetic,
          decoration: TextDecoration.none,
        );
    return StudioTextTheme(
      display: s(34, 40, FontWeight.w600, colors.onDisplay),
      headline: s(24, 30, FontWeight.w600, colors.onDisplay),
      title: s(17, 22, FontWeight.w600, colors.legend),
      body: s(16, 24, FontWeight.w400, colors.onDisplay),
      label: s(15, 20, FontWeight.w500, colors.legend),
      secondary: s(14, 20, FontWeight.w400, colors.onDisplayMuted),
      legend: s(
        12,
        16,
        FontWeight.w600,
        colors.legendMuted,
      ).copyWith(letterSpacing: 1.6),
      readout: s(20, 24, FontWeight.w600, colors.readoutLit).copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
        letterSpacing: 0.4,
      ),
      caption: s(13, 18, FontWeight.w400, colors.onDisplayMuted),
    );
  }

  /// The one big thing on a screen: a large figure, an Overview's line.
  final TextStyle display;

  /// A page's object: an episode's title.
  final TextStyle headline;

  /// A bar's or a dialog's title, a row's title.
  final TextStyle title;

  /// What people read.
  final TextStyle body;

  /// A control's text, sentence case.
  final TextStyle label;

  /// Supporting lines.
  final TextStyle secondary;

  /// An engraved panel legend: small capitals with tracking in scripts that
  /// have capitals ([StudioLegend] sets it).
  final TextStyle legend;

  /// Figures in a readout window: tabular, glowing.
  final TextStyle readout;

  /// A short note under a field, a timestamp.
  final TextStyle caption;

  /// This scale with the given styles in place of its own.
  StudioTextTheme copyWith({
    TextStyle? display,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? body,
    TextStyle? label,
    TextStyle? secondary,
    TextStyle? legend,
    TextStyle? readout,
    TextStyle? caption,
  }) => StudioTextTheme(
    display: display ?? this.display,
    headline: headline ?? this.headline,
    title: title ?? this.title,
    body: body ?? this.body,
    label: label ?? this.label,
    secondary: secondary ?? this.secondary,
    legend: legend ?? this.legend,
    readout: readout ?? this.readout,
    caption: caption ?? this.caption,
  );

  /// Between [a] and [b] at [t].
  static StudioTextTheme lerp(StudioTextTheme a, StudioTextTheme b, double t) {
    if (identical(a, b)) return a;
    TextStyle l(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return StudioTextTheme(
      display: l(a.display, b.display),
      headline: l(a.headline, b.headline),
      title: l(a.title, b.title),
      body: l(a.body, b.body),
      label: l(a.label, b.label),
      secondary: l(a.secondary, b.secondary),
      legend: l(a.legend, b.legend),
      readout: l(a.readout, b.readout),
      caption: l(a.caption, b.caption),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StudioTextTheme &&
      other.display == display &&
      other.headline == headline &&
      other.title == title &&
      other.body == body &&
      other.label == label &&
      other.secondary == secondary &&
      other.legend == legend &&
      other.readout == readout &&
      other.caption == caption;

  @override
  int get hashCode => Object.hash(
    display,
    headline,
    title,
    body,
    label,
    secondary,
    legend,
    readout,
    caption,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<TextStyle>('body', body))
      ..add(DiagnosticsProperty<TextStyle>('label', label));
  }
}

/// Studio's theme: its colours, its type, its density, how strongly its metal
/// shows its brush, and each part's style.
@immutable
class StudioThemeData with Diagnosticable {
  /// A theme from its parts; [StudioThemeData.light] and
  /// [StudioThemeData.dark] are the look's own.
  ///
  /// [textureStrength] is the brush's strength: 0 is smooth anodised metal, 1 the look's brush, more a heavier grain.
  /// Every value is drawn as given.
  StudioThemeData({
    required StudioColors colors,
    StudioTextTheme? textTheme,
    this.typeface = StudioTypeface.barlow,
    StudioDensity? density,
    this.textureStrength = 1,
    this.panel = StudioPanelMaterial.brushed,
    this.display = StudioDisplayTech.glass,
    this.knob = StudioKnobForm.standard,
    this.key = StudioKeyForm.cap,
    this.legend = StudioLegendPrint.printed,
    this.lamp = StudioLampForm.round,
    this.components = const StudioComponentThemes(),
    RawShapeScheme? shapeScheme,
    RawGlyphs? glyphs,
    this.motion = StudioMotion.standard,
    this.tapTargets,
    Iterable<RawThemeExtension<dynamic>> extensions = const [],
  }) : colors = _behind(display, colors),
       glyphs = StudioGlyphs.roles.merge(glyphs),
       extensions = RawThemeExtensions(extensions),
       _givenColors = colors,
       shapeScheme = shapeScheme ?? defaultShapeScheme,
       textTheme =
           textTheme ??
           StudioTextTheme.of(_behind(display, colors), typeface: typeface),
       density = density ?? StudioDensity.adaptivePlatformDensity;

  /// The gear in a bright room.
  factory StudioThemeData.light({
    StudioDensity? density,
    RawTypeface typeface = StudioTypeface.barlow,
  }) => StudioThemeData(
    colors: const StudioColors.light(),
    density: density,
    typeface: typeface,
  );

  /// The gear in low light.
  factory StudioThemeData.dark({
    StudioDensity? density,
    RawTypeface typeface = StudioTypeface.barlow,
  }) => StudioThemeData(
    colors: const StudioColors.dark(),
    density: density,
    typeface: typeface,
  );

  /// The look in [brightness]: [StudioThemeData.light] or
  /// [StudioThemeData.dark].
  factory StudioThemeData.anodised(
    Brightness brightness, {
    StudioDensity? density,
    RawTypeface typeface = StudioTypeface.barlow,
  }) => brightness == Brightness.dark
      ? StudioThemeData.dark(density: density, typeface: typeface)
      : StudioThemeData.light(density: density, typeface: typeface);

  /// Studio in an app's own light: its [indicator] (the lamps, the backlit
  /// key, the readouts) and, if it names one, the [finish] its panels are
  /// anodised in. The corners, the light from the top and the three depths
  /// stay the look's.
  ///
  /// The indicator is used as given: the lamps, a lit key, the lit legends and the focus ring are that colour, and a
  /// lit key's text over it is the look's dark text colour or white, whichever stands further from it. An unlit lamp is the
  /// same lamp, dark. In light mode the readout windows' pale glass is lit from behind by the indicator's hue and keeps the
  /// look's brightness. The finish tints the metal at the metal's own tones, so in dark mode a cream or a sand gives a warm
  /// charcoal, never brown. No colour is moved to reach a contrast: an app that wants other colours passes them on
  /// [StudioColors] (`copyWith`).
  ///
  /// ```dart
  /// final theme = StudioThemeData.from(indicator: const Color(0xFF4FD1C5));
  /// ```
  factory StudioThemeData.from({
    required Color indicator,
    Color? finish,
    Brightness brightness = Brightness.light,
    StudioDensity? density,
    RawTypeface typeface = StudioTypeface.barlow,
  }) => StudioThemeData._lit(
    indicator: indicator,
    finish: finish,
    brightness: brightness,
    density: density,
    typeface: typeface,
  );

  // [StudioThemeData.from], the finish's metal [lift] tones over the look's
  // own; the words are then walked on the lifted metal.
  factory StudioThemeData._lit({
    required Color indicator,
    Color? finish,
    required Brightness brightness,
    StudioDensity? density,
    RawTypeface typeface = StudioTypeface.barlow,
    double lift = 0,
  }) {
    final base = brightness == Brightness.dark
        ? const StudioColors.dark()
        : const StudioColors.light();
    final metal = finish == null ? base : _anodise(base, finish, lift);
    // A light with no hue of its own (a white, a grey) keeps the set hue-free: a neutral black for the words on it,
    // and the glass lit as the light is, not in the look's cream.
    final hueFree = RawHct.fromColor(indicator).chroma < _hueFreeChroma;
    final ink = StudioColors.textOn(indicator) == const Color(0xFFFFFFFF)
        ? const Color(0xFFFFFFFF)
        : hueFree
        ? const Color(0xFF141414)
        : const Color(0xFF1A1206);
    // An unlit lamp is the indicator's lamp, dark: the look's unlit depth in the indicator's hue, at no more chroma
    // than the lamp's own.
    final off = RawHct.fromColor(base.lampOff);
    final lamp = RawHct.fromColor(indicator);
    var colors = metal.copyWith(
      indicator: indicator,
      onIndicator: ink,
      litLegend: indicator,
      focusRing: indicator,
      lampOff: lamp
          .withChroma(math.min(off.chroma, lamp.chroma))
          .withTone(off.tone)
          .toColor(),
    );
    if (brightness == Brightness.light) {
      // The glass keeps the look's brightness, tinted by the indicator.
      Color glass(Color own, double t) => hueFree
          ? RawNeutralTones.of(indicator).tone(RawHct.fromColor(own).tone)
          : RawHct.fromColor(Color.lerp(const Color(0xFFF4F1E7), indicator, t)!)
                .withTone(RawHct.fromColor(own).tone)
                .toColor();
      colors = colors.copyWith(
        readout: glass(base.readout, 0.25),
        readoutLow: glass(base.readoutLow, 0.38),
      );
    }
    return StudioThemeData(
      colors: colors,
      density: density,
      typeface: typeface,
    );
  }

  // The panels, bars and keys anodised in [finish]: its hue, at most half
  // its chroma and no more than a tint, at each metal's own tone (raised by
  // [lift]), so every word keeps its contrast. By night the tint eases to a
  // charcoal's.
  static StudioColors _anodise(StudioColors c, Color finish, double lift) {
    final f = RawHct.fromColor(finish);
    final tones = RawNeutralTones.of(
      f.withChroma(math.min(_finishChroma, f.chroma / 2)).toColor(),
    );
    Color tint(Color metal) =>
        tones.tone(math.min(100, RawHct.fromColor(metal).tone + lift));
    // The glass leans to the finish too, far fainter: a mint pane on plum
    // or brass would read as dirt.
    final glass = RawNeutralTones.of(
      f.withChroma(math.min(_glassChroma, f.chroma / 4)).toColor(),
    );
    Color pane(Color own) => glass.tone(RawHct.fromColor(own).tone);
    return c.copyWith(
      display: pane(c.display),
      displayLow: pane(c.displayLow),
      chassis: tint(c.chassis),
      chassisLow: tint(c.chassisLow),
      panel: tint(c.panel),
      panelLow: tint(c.panelLow),
      bar: tint(c.bar),
      barLow: tint(c.barLow),
      key: tint(c.key),
      keyLow: tint(c.keyLow),
    );
  }

  // The most chroma a finish lends the metal: a tint, as anodising leaves
  // the aluminium's grain showing.
  static const double _finishChroma = 7;

  // The most chroma a finish lends the display glass.
  static const double _glassChroma = 4;

  /// The colours, with [display]'s glass and figures on the readout windows.
  final StudioColors colors;

  // The colours as given, before [display]: what copyWith starts from.
  final StudioColors _givenColors;

  /// The type, set in [typeface].
  final StudioTextTheme textTheme;

  /// The surface every word is set in: [StudioTypeface.barlow] unless an app gives its own.
  final RawTypeface typeface;

  /// How tight the controls stand. By default the platform's: compact under
  /// a pointer (macOS, Windows, Linux), standard on touch.
  final StudioDensity density;

  /// How strongly the metal shows its brush: 0 smooth, 1 the look's. Glass
  /// is always smooth.
  final double textureStrength;

  /// What the panels are made of: brushed aluminium by default ([StudioPanelMaterial]).
  final StudioPanelMaterial panel;

  /// The technology behind the readout windows: the look's glass by default ([StudioDisplayTech]).
  final StudioDisplayTech display;

  /// The knobs' form: a ridged ring round a lit cap by default ([StudioKnobForm]).
  final StudioKnobForm knob;

  /// The keys' form: hard caps by default ([StudioKeyForm]).
  final StudioKeyForm key;

  /// How legends are put on the keys and panels: printed by default ([StudioLegendPrint]).
  final StudioLegendPrint legend;

  /// The lamps' form: round LEDs by default ([StudioLampForm]).
  final StudioLampForm lamp;

  /// The corners an app can change, drawn as given (any radius, a square or a pill): Studio's milled
  /// radii by default. [RawCorner.extraSmall] is a switch's cap and a fader's handle
  /// (3), [RawCorner.small] a readout's window and a toggle's slot (5),
  /// [RawCorner.medium] a key, a field's glass, a select's window (6),
  /// [RawCorner.large] a glass display pane (10) and [RawCorner.extraLarge]
  /// a panel module, a dialog, a sheet (12). The parts read them through
  /// [radiusCap] to [radiusPanel]; a bank that holds keys stays concentric
  /// with them ([radiusBank]). Lamps and knobs stay round, the corners stay
  /// arcs, and the groove pair and the relief stay the light's: Studio opens
  /// no stroke and no depth. A change of corners eases across with the
  /// theme ([lerp]).
  ///
  /// ```dart
  /// final rounder = StudioThemeData.dark().copyWith(
  ///   shapeScheme: StudioThemeData.defaultShapeScheme.copyWith(
  ///     corners: StudioThemeData.defaultShapeScheme.corners.scaled(1.5),
  ///   ),
  /// );
  /// ```
  final RawShapeScheme shapeScheme;

  /// Studio's own corners: round, 3, 5, 6, 10 and 12.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 3,
      small: 5,
      medium: 6,
      large: 10,
      extraLarge: 12,
    ),
  );

  /// The bands Studio holds a [shapeScheme] to, so every end still reads as
  /// milled hardware: a key from 4 to 10 (under 4 a key reads as a tile, over 10 as a pebble), each other step in
  /// proportion. A suggestion for an app that wants to stay near the look ([studioBandOf] reads it); the theme and
  /// the parts never hold a corner to it.
  static const RawShapeRanges shapeLimits = RawShapeRanges(
    extraSmall: RawBand(2, 5),
    small: RawBand(3, 8),
    medium: RawBand(4, 10),
    large: RawBand(6, 14),
    extraLarge: RawBand(8, 18),
  );

  /// A switch's cap, a fader's handle: 3 by default ([RawCorner.extraSmall]).
  double get radiusCap => shapeScheme.corners.extraSmall;

  /// A readout's window, a toggle's slot: 5 by default ([RawCorner.small]).
  double get radiusSmall => shapeScheme.corners.small;

  /// A key, a field's glass, a select's window: 6 by default
  /// ([RawCorner.medium]).
  double get radiusKey => shapeScheme.corners.medium;

  /// A glass display pane: 10 by default ([RawCorner.large]).
  double get radiusDisplay => shapeScheme.corners.large;

  /// A recess that holds keys (a bank, a rail): [radiusKey] plus
  /// [StudioMetrics.recessInset], so the keys in it stay concentric with it.
  double get radiusBank => radiusKey + StudioMetrics.recessInset;

  /// A panel module, a dialog, a sheet: 12 by default
  /// ([RawCorner.extraLarge]).
  double get radiusPanel => shapeScheme.corners.extraLarge;

  /// Every part's own theme: its style under the part's `style:` and over the theme-wide settings.
  final StudioComponentThemes components;

  /// The glyph each role draws ([RawGlyph]): [StudioGlyphs.roles] with an app's roles over them.
  ///
  /// ```dart
  /// StudioThemeData.dark().copyWith(glyphs: const RawGlyphs.icons({RawGlyph.close: LucideIcons.circleX}))
  /// ```
  final RawGlyphs glyphs;

  /// How the parts move: [StudioMotion.standard], the look's springs, by default.
  final StudioMotion motion;

  /// The least tap area each control stands at; null: an enclosing [RawTapTargetScope]'s, else ui_core's own
  /// (40 by 40 for a finger, 24 by 24 for a pointer).
  final RawTapTargets? tapTargets;

  /// An app's own tokens, kept on the theme by type and lerped with it ([RawThemeExtension]).
  final RawThemeExtensions extensions;

  /// The extension of type [T] in [extensions], or null.
  T? extension<T>() => extensions.get<T>();

  /// The glow round a readout's lit figures in [light], at [display]'s glow: [StudioColors.readoutGlow] scaled, none
  /// when the display's figures are crisp.
  List<Shadow> readoutGlow(
    Color light, {
    double alpha = 0.55,
    double blur = 6,
  }) {
    final g = display.glow;
    if (g <= 0) return const [];
    if (g == 1) return colors.readoutGlow(light, alpha: alpha, blur: blur);
    return colors.readoutGlow(
      light,
      alpha: (alpha * g).clamp(0.0, 1.0),
      blur: blur * g,
    );
  }

  /// A key's height at this density.
  double get controlHeight => density.height(StudioMetrics.controlHeight);

  /// A row's height at this density.
  double get rowHeight => density.height(StudioMetrics.rowHeight);

  /// The capitals' height as a fraction of the surface's size: the typeface's own; null when it gives none (a
  /// [RawCapCenter] then finds it).
  double? get capHeightFactor => typeface.capHeight;

  /// A copy with the given fields replaced.
  StudioThemeData copyWith({
    StudioColors? colors,
    StudioTextTheme? textTheme,
    RawTypeface? typeface,
    StudioDensity? density,
    double? textureStrength,
    StudioPanelMaterial? panel,
    StudioDisplayTech? display,
    StudioKnobForm? knob,
    StudioKeyForm? key,
    StudioLegendPrint? legend,
    StudioLampForm? lamp,
    StudioStyle? buttonStyle,
    StudioStyle? litButtonStyle,
    StudioStyle? textButtonStyle,
    StudioStyle? destructiveButtonStyle,
    StudioStyle? iconButtonStyle,
    StudioStyle? textFieldStyle,
    StudioStyle? selectStyle,
    StudioStyle? checkboxStyle,
    StudioStyle? radioStyle,
    StudioStyle? switchStyle,
    StudioStyle? segmentedButtonStyle,
    StudioStyle? faderStyle,
    StudioStyle? knobStyle,
    StudioStyle? meterStyle,
    StudioStyle? listTileStyle,
    StudioStyle? sectionHeaderStyle,
    StudioStyle? panelStyle,
    StudioStyle? displayStyle,
    StudioStyle? appBarStyle,
    StudioStyle? tabBarStyle,
    StudioStyle? popoverStyle,
    StudioStyle? tooltipStyle,
    StudioStyle? sideSheetStyle,
    StudioStyle? tagStyle,
    StudioStyle? dataTableStyle,
    StudioStyle? breadcrumbStyle,
    StudioStyle? menuBarStyle,
    StudioStyle? commandPaletteStyle,
    StudioStyle? calendarStyle,
    StudioStyle? chipStyle,
    StudioStyle? ratingStyle,
    StudioStyle? fileDropStyle,
    StudioStyle? floatingKeyStyle,
    StudioStyle? keyRowStyle,
    StudioStyle? toggleBankStyle,
    StudioStyle? linkStyle,
    StudioStyle? kbdStyle,
    StudioStyle? navigationBarStyle,
    StudioStyle? navigationRailStyle,
    StudioStyle? sideNavigationStyle,
    StudioStyle? dialogStyle,
    StudioStyle? bottomSheetStyle,
    StudioStyle? toastStyle,
    StudioComponentThemes? components,
    RawShapeScheme? shapeScheme,
    RawGlyphs? glyphs,
    StudioMotion? motion,
    RawTapTargets? tapTargets,
    Iterable<RawThemeExtension<dynamic>>? extensions,
  }) {
    final nextColors = colors ?? _givenColors;
    final nextFace = typeface ?? this.typeface;
    final nextDisplay = display ?? this.display;
    return StudioThemeData(
      colors: nextColors,
      typeface: nextFace,
      textTheme:
          textTheme ??
          (colors == null && typeface == null && display == null
              ? this.textTheme
              : StudioTextTheme.of(
                  _behind(nextDisplay, nextColors),
                  typeface: nextFace,
                )),
      density: density ?? this.density,
      textureStrength: textureStrength ?? this.textureStrength,
      panel: panel ?? this.panel,
      display: nextDisplay,
      knob: knob ?? this.knob,
      key: key ?? this.key,
      legend: legend ?? this.legend,
      lamp: lamp ?? this.lamp,
      components: (components ?? this.components).copyWith(
        button: buttonStyle,
        litButton: litButtonStyle,
        textButton: textButtonStyle,
        destructiveButton: destructiveButtonStyle,
        iconButton: iconButtonStyle,
        textField: textFieldStyle,
        select: selectStyle,
        checkbox: checkboxStyle,
        radio: radioStyle,
        switchTheme: switchStyle,
        segmentedButton: segmentedButtonStyle,
        fader: faderStyle,
        knob: knobStyle,
        meter: meterStyle,
        listTile: listTileStyle,
        sectionHeader: sectionHeaderStyle,
        panel: panelStyle,
        display: displayStyle,
        appBar: appBarStyle,
        tabBar: tabBarStyle,
        popover: popoverStyle,
        tooltip: tooltipStyle,
        sideSheet: sideSheetStyle,
        tag: tagStyle,
        dataTable: dataTableStyle,
        breadcrumb: breadcrumbStyle,
        menuBar: menuBarStyle,
        commandPalette: commandPaletteStyle,
        calendar: calendarStyle,
        chip: chipStyle,
        rating: ratingStyle,
        fileDrop: fileDropStyle,
        floatingKey: floatingKeyStyle,
        keyRow: keyRowStyle,
        toggleBank: toggleBankStyle,
        link: linkStyle,
        kbd: kbdStyle,
        navigationBar: navigationBarStyle,
        navigationRail: navigationRailStyle,
        sideNavigation: sideNavigationStyle,
        dialog: dialogStyle,
        bottomSheet: bottomSheetStyle,
        toast: toastStyle,
      ),
      shapeScheme: shapeScheme ?? this.shapeScheme,
      glyphs: glyphs == null ? this.glyphs : this.glyphs.merge(glyphs),
      motion: motion ?? this.motion,
      tapTargets: tapTargets ?? this.tapTargets,
      // The extensions given go over the ones held, as `ThemeData`'s do.
      extensions: this.extensions
          .merge(extensions == null ? null : RawThemeExtensions(extensions))
          .values,
    );
  }

  /// Between [a] and [b] at [t]: colours, type, density, brush and corners
  /// move; the part styles move where both name one.
  static StudioThemeData lerp(StudioThemeData a, StudioThemeData b, double t) {
    if (identical(a, b)) return a;
    return StudioThemeData(
      colors: StudioColors.lerp(a.colors, b.colors, t),
      textTheme: StudioTextTheme.lerp(a.textTheme, b.textTheme, t),
      typeface: t < 0.5 ? a.typeface : b.typeface,
      density: StudioDensity.lerp(a.density, b.density, t),
      textureStrength:
          a.textureStrength + (b.textureStrength - a.textureStrength) * t,
      panel: StudioPanelMaterial.lerp(a.panel, b.panel, t),
      // The colours already carry each side's display; between them only its glow and figures move.
      display: StudioDisplayTech(
        glow: a.display.glow + (b.display.glow - a.display.glow) * t,
        figures: t < 0.5 ? a.display.figures : b.display.figures,
      ),
      knob: StudioKnobForm.lerp(a.knob, b.knob, t),
      key: StudioKeyForm.lerp(a.key, b.key, t),
      legend: t < 0.5 ? a.legend : b.legend,
      lamp: StudioLampForm.lerp(a.lamp, b.lamp, t),
      components: StudioComponentThemes.lerp(a.components, b.components, t),
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      motion: StudioMotion.lerp(a.motion, b.motion, t),
      tapTargets: t < 0.5 ? a.tapTargets : b.tapTargets,
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t).values,
    );
  }

  List<Object?> get _all => [
    colors,
    textTheme,
    typeface,
    density,
    textureStrength,
    panel,
    display,
    knob,
    key,
    legend,
    lamp,
    components,
    shapeScheme,
    glyphs,
    motion,
    tapTargets,
    extensions,
  ];

  @override
  bool operator ==(Object other) =>
      other is StudioThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<StudioColors>('colors', colors))
      ..add(DiagnosticsProperty<RawTypeface>('typeface', typeface))
      ..add(DiagnosticsProperty<StudioDensity>('density', density))
      ..add(DoubleProperty('textureStrength', textureStrength))
      ..add(DiagnosticsProperty<StudioPanelMaterial>('panel', panel))
      ..add(DiagnosticsProperty<StudioDisplayTech>('display', display))
      ..add(DiagnosticsProperty<StudioKnobForm>('knob', knob))
      ..add(DiagnosticsProperty<StudioKeyForm>('key', key))
      ..add(EnumProperty<StudioLegendPrint>('legend', legend))
      ..add(DiagnosticsProperty<StudioLampForm>('lamp', lamp))
      ..add(
        DiagnosticsProperty<StudioComponentThemes>(
          'components',
          components,
          defaultValue: const StudioComponentThemes(),
        ),
      )
      ..add(
        DiagnosticsProperty<RawShapeScheme>(
          'shapeScheme',
          shapeScheme,
          defaultValue: defaultShapeScheme,
        ),
      )
      ..add(DiagnosticsProperty<RawGlyphs>('glyphs', glyphs))
      ..add(
        DiagnosticsProperty<StudioMotion>(
          'motion',
          motion,
          defaultValue: StudioMotion.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<RawTapTargets>(
          'tapTargets',
          tapTargets,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<RawThemeExtensions>('extensions', extensions));
  }
}

/// Studio for [child]: the theme, the grid its spacing stands on, the minimum
/// tap targets its controls stand at, and the Material theme under its parts.
/// Install it once, in an app's `builder:`.
///
/// ```dart
/// MaterialApp(builder: (context, child) => StudioTheme(data: StudioThemeData.dark(), child: child!), home: const Home())
/// ```
class StudioTheme extends StatelessWidget {
  /// Studio in [data] for [child].
  const StudioTheme({super.key, required this.data, required this.child});

  /// The theme.
  final StudioThemeData data;

  /// What wears it.
  final Widget child;

  static final StudioThemeData _fallback = StudioThemeData.light();

  /// The theme above [context], or the look in light mode when there is none, as
  /// `Theme.of` falls back to its default.
  static StudioThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static StudioThemeData? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_InheritedStudioTheme>()
      ?.theme
      .data;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    final bridge = _bridges[data] ??= _materialUnder(colors, data.typeface);
    // The Theme stands over the app's navigator when StudioTheme is in the
    // app's builder, so its routes change pages by this theme: Studio's,
    // unless the app's own theme chose another.
    final outer = Theme.of(context).pageTransitionsTheme;
    final material =
        outer == const PageTransitionsTheme() ||
            outer == bridge.pageTransitionsTheme
        ? bridge
        : bridge.copyWith(pageTransitionsTheme: outer);
    // The face in use, so a label in it centres by its own capitals; an app's own faces above stay below it.
    Widget under = RawTypefaceScope.merge(
      typefaces: [data.typeface],
      child: _InheritedStudioTheme(
        theme: this,
        child: Theme(
          data: material,
          child: RawSpacingScope(
            spacing: RawSpacing.fallback,
            child: RawTapTargetScope(
              targets:
                  data.tapTargets ??
                  RawTapTargets.maybeOf(context) ??
                  RawTapTargets.fallback,
              child: DefaultSelectionStyle(
                cursorColor: colors.indicator,
                selectionColor: colors.indicator.withValues(alpha: 0.35),
                child: IconTheme(
                  data: IconThemeData(color: colors.legend, size: 20),
                  child: DefaultTextStyle(
                    style: data.textTheme.body,
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // Studio's text field asks for the words of the Material library Studio
    // is built on, and its menu on iOS for Cupertino's. An app with none of
    // either gets Studio's own English, never a throw; an app that has them
    // keeps its own. The app's direction is kept.
    final missing = Localizations.maybeLocaleOf(context) == null
        ? const <LocalizationsDelegate<Object?>>[]
        : <LocalizationsDelegate<Object?>>[
            if (Localizations.of<MaterialLocalizations>(
                  context,
                  MaterialLocalizations,
                ) ==
                null)
              const _MaterialWords(),
            if (Localizations.of<CupertinoLocalizations>(
                  context,
                  CupertinoLocalizations,
                ) ==
                null)
              const _CupertinoWords(),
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
    return under;
  }

  static final Expando<ThemeData> _bridges = Expando('StudioTheme bridges');

  static ThemeData _materialUnder(StudioColors colors, RawTypeface typeface) =>
      ThemeData(
        brightness: colors.brightness,
        fontFamily: typeface.fontFamily,
        fontFamilyFallback: typeface.fallback.isEmpty
            ? null
            : typeface.fallback,
        useMaterial3: true,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: studioPageTransitions,
        ),
        visualDensity: VisualDensity.standard,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        splashFactory: NoSplash.splashFactory,
        highlightColor: const Color(0x00000000),
        splashColor: const Color(0x00000000),
        hoverColor: const Color(0x00000000),
        focusColor: const Color(0x00000000),
        scaffoldBackgroundColor: colors.chassis,
        canvasColor: colors.chassis,
        colorScheme: ColorScheme.fromSeed(
          seedColor: colors.indicator,
          brightness: colors.brightness,
          primary: colors.indicator,
          onPrimary: colors.onIndicator,
          surface: colors.panel,
          onSurface: colors.legend,
          error: colors.danger,
        ),
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: colors.indicator,
          selectionColor: colors.indicator.withValues(alpha: 0.35),
          selectionHandleColor: colors.indicator,
        ),
      );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<StudioThemeData>('data', data));
  }
}

class _InheritedStudioTheme extends InheritedTheme {
  const _InheritedStudioTheme({required this.theme, required super.child});

  final StudioTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      StudioTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedStudioTheme old) =>
      theme.data != old.theme.data;
}

/// [StudioTheme] that moves to a new [data] smoothly (a bright room to low
/// light, one density to another), as `AnimatedTheme` does; quickly under
/// Reduce Motion.
///
/// ```dart
/// AnimatedStudioTheme(data: night ? StudioThemeData.dark() : StudioThemeData.light(), child: page)
/// ```
class AnimatedStudioTheme extends ImplicitlyAnimatedWidget {
  /// Animates to [data] whenever it changes.
  const AnimatedStudioTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve = Curves.easeOut,
    super.duration = const Duration(milliseconds: 240),
    super.onEnd,
  });

  /// The theme to arrive at.
  final StudioThemeData data;

  /// What wears it.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedStudioTheme> createState() =>
      _AnimatedStudioThemeState();
}

class _AnimatedStudioThemeState
    extends AnimatedWidgetBaseState<AnimatedStudioTheme> {
  _StudioThemeTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (value) => _StudioThemeTween(begin: value as StudioThemeData),
    ) as _StudioThemeTween?;
  }

  @override
  Widget build(BuildContext context) => StudioTheme(
    data: MediaQuery.maybeDisableAnimationsOf(context) ?? false
        ? widget.data
        : _data!.evaluate(animation),
    child: widget.child,
  );
}

class _StudioThemeTween extends Tween<StudioThemeData> {
  _StudioThemeTween({super.begin});

  @override
  StudioThemeData lerp(double t) => StudioThemeData.lerp(begin!, end!, t);
}

/// Reads Studio's theme from a [BuildContext].
extension StudioThemeContext on BuildContext {
  /// [StudioTheme.of] this context.
  StudioThemeData get studioTheme => StudioTheme.of(this);
}

// The words of the Material and Cupertino libraries Studio is built on, which
// StudioTheme gives its parts when the app gives none: English in any locale.
class _MaterialWords extends LocalizationsDelegate<MaterialLocalizations> {
  const _MaterialWords();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      DefaultMaterialLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_MaterialWords old) => false;
}

class _CupertinoWords extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CupertinoWords();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(const Locale('en'));

  @override
  bool shouldReload(_CupertinoWords old) => false;
}

/// [colors] behind [display]: its readout glass and figures replaced where the display sets them. Kept here, beside
/// the theme that calls it, so a copy of this file that owns [StudioColors] reads the display's tokens as given.
StudioColors _behind(StudioDisplayTech display, StudioColors colors) {
  final StudioDisplayTech(:glassTone, :glassLow, color: ink) = display;
  if (glassTone == null && glassLow == null && ink == null) return colors;
  return colors.copyWith(
    readout: glassTone,
    readoutLow: glassLow ?? glassTone,
    readoutLit: ink,
    readoutDim: ink == null
        ? null
        : Color.lerp(ink, glassTone ?? colors.readout, 0.55),
  );
}
