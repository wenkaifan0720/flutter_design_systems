/// Studio's theme: the colours for light and dark mode, the text styles, the sizes, the motion and the density, and
/// [StudioTheme], which gives them to an app.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'device.dart';
import 'glyphs.dart';
import 'signature.dart';
import 'parts/fonts.dart';

// Below this chroma an indicator is a white or a grey: a light with no hue of
// its own, which keeps the set it lights hue-free.
const double _hueFreeChroma = 10;

// The tone of that light itself, where it shows through the dark in light mode.
const double _hueFreeLightTone = 90;

/// The style of one component, as `ButtonStyle` is in Material. For each property a component's own `style` comes
/// first, then its style in [StudioThemeData.components], then Studio's default.
///
/// `backgroundColor` is the colour of the surface, `foregroundColor` of the text and icons, and `sideColor` of the
/// edge. A component uses these, `iconColor`, `side`, `shape`, `borderRadius`, `corners`, `padding`, the sizes,
/// `alignment`, `textStyle`, `iconSize`, `depth`, `mouseCursor`, `shadows`, `backgroundBuilder` and
/// `foregroundBuilder`, unless its `style` says otherwise.
///
/// ```dart
/// const wide = StudioStyle(padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)));
/// ```
typedef StudioStyle = RawStyle;

/// How much space the controls take: [RawDensity.standard] (buttons 44 high), [RawDensity.comfortable] (40) or
/// [RawDensity.compact] (36). It doesn't make the area to press smaller than the platform's minimum.
typedef StudioDensity = RawDensity;

/// Studio's fixed sizes. For the corners, see [StudioThemeData.shapeScheme].
abstract final class StudioMetrics {
  /// The height of a button and of other controls in its row, at [RawDensity.standard].
  static const double controlHeight = 44;

  /// The height of a list row at [RawDensity.standard].
  static const double rowHeight = 52;

  /// The width of the edge that 5.1 drew round what had the focus. The focus is a light round it now, without an edge.
  @Deprecated(
    'Keyboard focus is light, with no drawn edge: use paintStudioFocusLight '
    'or studioFocusLight. Will be removed in 6.0.0.',
  )
  static const double focusWidth = 1.5;

  /// How far a pressed button goes down.
  static const double pressTravel = 1.5;

  /// The largest width of a form, a dialog or a column of text.
  static const double readingWidth = 600;

  /// The diameter of an indicator light.
  static const double lampSize = 8;

  /// The space between a recess and the buttons in it. Their corners follow those of the recess.
  static const double recessInset = 4;

  /// The space round what is fitted into something, as a light in its ring or a picture in a button. It is less than
  /// [recessInset].
  static const double lip = 3;

  /// The distance from the top of a timeline's row to its light, which lines up with the title.
  static const double lampDrop = 5;

  /// Below this size an avatar's edge gets narrower than [lip].
  static const double smallAvatar = 32;

  /// The height from which a recess has a deeper shadow, as a display or a list has, unlike a slot.
  static const double paneDepthFrom = 48;

  /// The window width from which an app has a tablet's layout: a rail for the navigation, sheets 560 wide, and groups
  /// of buttons that don't fill the width.
  static const double tablet = 600;

  /// The window width from which an app has a desktop's layout, with a sidebar for the navigation and content side by
  /// side.
  static const double desk = 1024;
}

/// The sizes of icons.
abstract final class StudioIconSizes {
  /// A small icon in a field or a row, as an arrow or a button to clear.
  static const double small = 14;

  /// An icon beside a control's text.
  static const double medium = 18;

  /// The icon of a button or a bar.
  static const double regular = 20;

  /// The icon of a large button.
  static const double large = 24;

  /// The icon of an empty page or in place of a picture.
  static const double huge = 28;
}

/// Studio's spacing, in steps of 4 ([RawSpacingScope] has them for widgets).
abstract final class StudioSpacing {
  /// The step that all spaces are a multiple of.
  static const double grid = 4;

  /// Half a step, for use inside a small component only, as between a title and its subtitle.
  static const double hair = grid / 2;

  /// Between a light or an icon and its text.
  static const double tight = 4;

  /// Between a label and its field, or between the lines of an item.
  static const double small = 8;

  /// Between the buttons of a row, and the margin of a page on a phone.
  static const double medium = 12;

  /// The padding of a panel and of a row.
  static const double regular = 16;

  /// Between groups, and the margin of a page on a tablet.
  static const double large = 24;

  /// Between sections, and the margin of a page on a desktop.
  static const double extraLarge = 32;

  /// Above the first heading of a page in a wide window.
  static const double huge = 48;

  /// The margin of a page in a window of [width]: 12 on a phone, 24 on a tablet and 32 on a desktop.
  static double pageMargin(double width) => width >= StudioMetrics.desk
      ? extraLarge
      : width >= StudioMetrics.tablet
      ? large
      : medium;
}

/// How things move in Studio, as a spring for each kind. Set them in [StudioThemeData.motion]. A component's own
/// [RawStyle.motion] comes first. With Reduce Motion, the components follow [RawMotionPolicy].
///
/// ```dart
/// StudioThemeData.dark().copyWith(motion: const StudioMotion(press: RawSpringMotion(dampingRatio: .8, stiffness: 1400)))
/// ```
@immutable
class StudioMotion with Diagnosticable {
  /// The springs given; the others keep the defaults.
  const StudioMotion({
    this.press = const RawSpringMotion(dampingRatio: 1, stiffness: 2200),
    this.toggle = const RawSpringMotion(dampingRatio: 1, stiffness: 2000),
    this.detent = const RawSpringMotion(dampingRatio: 0.72, stiffness: 1800),
    this.move = const RawSpringMotion(dampingRatio: 1, stiffness: 2000),
    this.lamp = const RawSpringMotion(dampingRatio: 1, stiffness: 2000),
    this.overlay = const RawSpringMotion(dampingRatio: 1, stiffness: 650),
  });

  /// The defaults.
  static const StudioMotion standard = StudioMotion();

  /// A button going down and coming back, in about 142 ms.
  final RawSpringMotion press;

  /// A switch changing over, in about 148 ms.
  final RawSpringMotion toggle;

  /// A knob coming to rest at a step, a little past it and back.
  final RawSpringMotion detent;

  /// A slider or a bar moving to another value by itself, as after a key or a press on a tab, in about 148 ms.
  final RawSpringMotion move;

  /// A light going on or off, as under the pointer or in a chosen row, in about 148 ms.
  final RawSpringMotion lamp;

  /// A dialog, a sheet, a menu or a toast opening or closing.
  final RawSpringMotion overlay;

  /// A copy with the given values replaced.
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

  /// [a] in the first half and [b] in the second, as springs don't blend.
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

/// Studio's colours.
///
/// [chassis], [panel] and [bar] are the metal, with [legend] and [legendMuted] for the text on it. [display] is the
/// glass that content stands on, with [onDisplay] for its text, and [readout] the small displays with numbers.
///
/// [indicator] is the accent, the colour of the lights: amber by default. [litLegend] is for text in the accent colour.
/// [danger] is for a running recording, an error or an action that destroys something, and nothing else.
@immutable
class StudioColors with Diagnosticable {
  /// Colours given one by one. [StudioColors.light] and [StudioColors.dark] are Studio's own. `lampEdge`, `onLitKey`,
  /// `onReadoutMuted`, `readoutLit`, `readoutDim` and `keyDangerLegend` may be left out: each is then made from the
  /// others, as its getter says.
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

  /// The colours of light mode: light silver metal, pale displays with dark text, and numbers on amber glass.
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

  /// The colours of dark mode: dark grey metal, dark displays with warm white text, and amber numbers.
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

  /// Whether these are the colours of light or dark mode.
  final Brightness brightness;

  /// The background of a page, round the panels.
  final Color chassis;

  /// The background at the bottom, as it has a gradient.
  final Color chassisLow;

  /// A panel.
  final Color panel;

  /// A panel at the bottom.
  final Color panelLow;

  /// The bars at the top and the bottom of a page.
  final Color bar;

  /// A bar at the bottom.
  final Color barLow;

  /// Text on the metal.
  final Color legend;

  /// Secondary text on the metal: the background, a panel or a bar.
  final Color legendMuted;

  /// The dark line of a groove.
  final Color groove;

  /// The light on a top edge, and on the lower edge of a groove.
  final Color edgeLight;

  /// A display.
  final Color display;

  /// A display at the bottom.
  final Color displayLow;

  /// Text on a display.
  final Color onDisplay;

  /// Secondary text on a display, or on the metal round it.
  final Color onDisplayMuted;

  /// The line between rows on a display.
  final Color displayLine;

  /// The glass of a readout: dark in dark mode, pale and lit from behind in light mode.
  final Color readout;

  /// The glass of a readout at the bottom.
  final Color readoutLow;

  /// A button.
  final Color key;

  /// A button at the bottom.
  final Color keyLow;

  /// The text and icons on a button.
  final Color onKey;

  /// Text on something that is disabled.
  final Color disabled;

  /// The dark slot of a switch or a slider.
  final Color slot;

  /// The knob of a switch or a slider.
  final Color cap;

  /// The knob of a switch or a slider at the bottom.
  final Color capLow;

  /// The accent, for a light that is on, a lit button and a glowing number.
  final Color indicator;

  /// Text on [indicator].
  final Color onIndicator;

  /// Text in the accent colour on the metal, a display or a button. In light mode it is darker than [indicator], so
  /// that it can be read.
  final Color litLegend;

  /// A light that is off.
  final Color lampOff;

  /// A running recording, an error or the light of a button that destroys something.
  final Color danger;

  /// Text on [danger].
  final Color onDanger;

  /// Text in the danger colour on the metal or on a display.
  final Color dangerLegend;

  /// The light of the keyboard focus.
  final Color focusRing;

  /// All shadows.
  final Color shadow;

  /// The glow round a light or a lit text.
  Color get glow => indicator.withValues(alpha: 0.55);

  final Color? _lampEdge, _onLitKey, _onReadoutMuted, _readoutLit, _readoutDim;
  final Color? _keyDangerLegend;

  /// The edge of a light that is off, and of an empty star. Without a colour of its own it is made from [lampOff].
  Color get lampEdge =>
      _lampEdge ??
      (brightness == Brightness.dark
          ? Color.lerp(lampOff, legend, 0.3)!
          : lampOff);

  /// The text of a button that destroys something; [dangerLegend] when not given.
  Color get keyDangerLegend => _keyDangerLegend ?? dangerLegend;

  /// The accent on a dark surface, as in the slot of a switch or on [litKey]. It is [indicator], except in light mode
  /// with an accent that is grey or black: then it is nearly white.
  Color get lightInDark {
    final light = RawHct.fromColor(indicator);
    return brightness == Brightness.light &&
            light.chroma < _hueFreeChroma &&
            light.tone < 50
        ? light.withTone(_hueFreeLightTone).toColor()
        : indicator;
  }

  /// The surface of the main button, dark grey in light and dark mode. Its text and light are in the accent colour.
  Color get litKey => brightness == Brightness.dark
      // In dark mode a pale graphite cap, the brightest key on the bar, so the
      // main key leads (a black cap sank into the dark bar).
      ? const Color(0xFF4A4D53)
      : const Color(0xFF3A3D42);

  /// The main button at the bottom.
  Color get litKeyLow => brightness == Brightness.dark
      ? const Color(0xFF34373C)
      : const Color(0xFF26282C);

  /// The text of the main button; when not given, [indicator] a little lighter.
  Color get onLitKey =>
      _onLitKey ?? Color.lerp(lightInDark, const Color(0xFFFFFFFF), 0.12)!;

  /// The text of a main button that destroys something.
  Color get onLitKeyDanger => const Color(0xFFFF8A7E);

  /// The text of the main button when it is disabled.
  Color get onLitKeyOff => const Color(0xFFA19C92);

  /// Whether the readouts are pale and lit from behind, as in light mode.
  bool get litReadout => readout.computeLuminance() > 0.4;

  /// Text on a readout.
  Color get onReadout => litReadout
      ? _paneInk(const Color(0xFF2A2116))
      : _nightInk(const Color(0xFFF1EBDF));

  /// Secondary text on a readout, as the values beside the chosen one of a wheel.
  Color get onReadoutMuted =>
      _onReadoutMuted ??
      (litReadout
          ? RawPalette.readableTone(
              _paneInk(const Color(0xFF5E4C33)),
              on: [readout, readoutLow],
              ratio: 4.5,
            )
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

  /// The lit numbers of a readout. When not given, it is [indicator] on dark glass and a darker tone of it on pale
  /// glass.
  Color get readoutLit =>
      _readoutLit ??
      (litReadout
          ? (_hueFreeLight ? onReadout : Color.lerp(indicator, onReadout, 0.5)!)
          : indicator);

  /// A fainter colour on a readout, as for a third line of a chart. When not given, it is between [readoutLit] and the
  /// glass.
  Color get readoutDim =>
      _readoutDim ??
      RawPalette.readableTone(
        Color.lerp(readoutLit, readout, 0.45)!,
        on: [readout, readoutLow],
        ratio: 3,
      );

  /// The glow round the numbers of a readout in the colour [light]; none on pale glass.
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

  /// The colour over a page behind a dialog or a sheet.
  Color get scrim =>
      shadow.withValues(alpha: brightness == Brightness.dark ? 0.62 : 0.38);

  /// Black or white for text on [fill], whichever reads better.
  static Color textOn(Color fill) =>
      RawPalette.contrastRatio(const Color(0xFF000000), fill) >=
          RawPalette.contrastRatio(const Color(0xFFFFFFFF), fill)
      ? const Color(0xFF1A1206)
      : const Color(0xFFFFFFFF);

  /// A copy with the given values replaced. A colour that isn't given is made anew from the ones it depends on.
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

  /// The colours between [a] and [b] at [t].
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

/// The font of Studio's text, which is Barlow unless you give another. Every [RawTypeface] can be used, as one of
/// [RawTypeface.fromAsset].
@immutable
class StudioTypeface extends RawTypeface {
  /// The font [family] from [package], or from the app when that is null. [capHeight] is the height of its capitals as
  /// a part of the font size.
  const StudioTypeface({
    required String super.family,
    super.package,
    super.capHeight = 0.7,
    super.fallback,
  });

  /// Barlow, the default.
  static const StudioTypeface barlow = StudioTypeface(
    family: studioFontFamily,
    package: studioFontPackage,
    capHeight: studioCapHeightFactor,
  );
}

/// Studio's text styles, in its colours.
@immutable
class StudioTextTheme with Diagnosticable {
  /// Styles given one by one; [StudioTextTheme.of] makes them all.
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

  /// The styles in [colors] and [typeface].
  factory StudioTextTheme.of(
    StudioColors colors, {
    RawTypeface typeface = StudioTypeface.barlow,
  }) {
    TextStyle s(double size, double height, FontWeight weight, Color color) =>
        TextStyle(
          inherit: false,
          fontFamily: typeface.fontFamily,
          fontFamilyFallback: rawWithKeySigns(
            typeface.fallback.isEmpty ? null : typeface.fallback,
          ),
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

  /// The largest text, as one number on a page.
  final TextStyle display;

  /// The heading of a page.
  final TextStyle headline;

  /// The title of a bar, a dialog or a row.
  final TextStyle title;

  /// Text to read.
  final TextStyle body;

  /// The text of a control.
  final TextStyle label;

  /// Secondary text.
  final TextStyle secondary;

  /// A small label on the metal, in spaced capitals where the language has them ([StudioLegend] does that).
  final TextStyle legend;

  /// The numbers of a readout, all of the same width.
  final TextStyle readout;

  /// A short note below a field, or a time.
  final TextStyle caption;

  /// A copy with the given values replaced.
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

  /// The styles between [a] and [b] at [t].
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

  /// These styles with the colours of [to] in place of those of [from]. Colours that aren't in [from] stay, and so do
  /// the sizes, weights and fonts.
  StudioTextTheme _recoloured(StudioColors from, StudioColors to) {
    Color onDisplay(StudioColors c) => c.onDisplay;
    Color onDisplayMuted(StudioColors c) => c.onDisplayMuted;
    Color legendInk(StudioColors c) => c.legend;
    Color legendMuted(StudioColors c) => c.legendMuted;
    Color readoutLit(StudioColors c) => c.readoutLit;
    // Its own colour first: two of them may be the same.
    TextStyle on(TextStyle style, Color Function(StudioColors c) own) {
      for (final ink in [
        own,
        onDisplay,
        onDisplayMuted,
        legendInk,
        legendMuted,
        readoutLit,
      ]) {
        if (style.color == ink(from)) return style.copyWith(color: ink(to));
      }
      return style;
    }

    return StudioTextTheme(
      display: on(display, onDisplay),
      headline: on(headline, onDisplay),
      title: on(title, legendInk),
      body: on(body, onDisplay),
      label: on(label, legendInk),
      secondary: on(secondary, onDisplayMuted),
      legend: on(legend, legendMuted),
      readout: on(readout, readoutLit),
      caption: on(caption, onDisplayMuted),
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

/// Studio's theme: the colours, the text styles, the density, the shapes and the styles of the components.
@immutable
class StudioThemeData with Diagnosticable {
  /// A theme with these values; [StudioThemeData.light] and [StudioThemeData.dark] are Studio's own.
  ///
  /// [textureStrength] is the strength of the metal's texture: 0 is smooth, 1 is the default, and more is stronger.
  StudioThemeData({
    required StudioColors colors,
    StudioTextTheme? textTheme,
    this.typeface = StudioTypeface.barlow,
    this._density,
    this.device,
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
           StudioTextTheme.of(_behind(display, colors), typeface: typeface);

  /// The theme for light mode.
  factory StudioThemeData.light({
    StudioDensity? density,
    StudioDevice? device,
    RawTypeface typeface = StudioTypeface.barlow,
  }) => StudioThemeData(
    colors: const StudioColors.light(),
    density: density,
    device: device,
    typeface: typeface,
  );

  /// The theme for dark mode.
  factory StudioThemeData.dark({
    StudioDensity? density,
    StudioDevice? device,
    RawTypeface typeface = StudioTypeface.barlow,
  }) => StudioThemeData(
    colors: const StudioColors.dark(),
    density: density,
    device: device,
    typeface: typeface,
  );

  /// The theme for [brightness]: [StudioThemeData.light] or [StudioThemeData.dark].
  factory StudioThemeData.anodised(
    Brightness brightness, {
    StudioDensity? density,
    StudioDevice? device,
    RawTypeface typeface = StudioTypeface.barlow,
  }) => brightness == Brightness.dark
      ? StudioThemeData.dark(
          density: density,
          device: device,
          typeface: typeface,
        )
      : StudioThemeData.light(
          density: density,
          device: device,
          typeface: typeface,
        );

  /// Studio in your own colours: [indicator] is the accent, for the lights, the main button and the readouts, and
  /// [finish] tints the metal.
  ///
  /// [indicator] is used as given, and text on it is dark or white, whichever reads better. In light mode it also tints
  /// the pale readouts. [finish] only tints the metal and keeps it as light or dark as it is. No colour is changed to
  /// reach a contrast. To set other colours, use [StudioColors.copyWith].
  ///
  /// ```dart
  /// final theme = StudioThemeData.from(indicator: const Color(0xFF4FD1C5));
  /// ```
  factory StudioThemeData.from({
    required Color indicator,
    Color? finish,
    Brightness brightness = Brightness.light,
    StudioDensity? density,
    StudioDevice? device,
    RawTypeface typeface = StudioTypeface.barlow,
  }) => StudioThemeData._lit(
    indicator: indicator,
    finish: finish,
    brightness: brightness,
    density: density,
    device: device,
    typeface: typeface,
  );

  // [StudioThemeData.from], the finish's metal [lift] tones over the look's
  // own; the words are then walked on the lifted metal.
  factory StudioThemeData._lit({
    required Color indicator,
    Color? finish,
    required Brightness brightness,
    StudioDensity? density,
    StudioDevice? device,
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
      device: device,
      typeface: typeface,
    );
  }

  // The panels, bars and keys anodised in [finish]: its hue, at most half
  // its chroma and no more than a tint, at each metal's own tone (raised by
  // [lift]), so every word keeps its contrast. In dark mode the tint eases to a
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

  /// The colours, with those of [display] for the readouts.
  final StudioColors colors;

  // The colours as given, before [display]: what copyWith starts from.
  final StudioColors _givenColors;

  /// The text styles, in [typeface].
  final StudioTextTheme textTheme;

  /// The font of all text; [StudioTypeface.barlow] by default.
  final RawTypeface typeface;

  /// How much space the controls take. By default compact on macOS, Windows and Linux and standard elsewhere.
  StudioDensity get density =>
      _density ?? device?.density ?? StudioDensity.adaptivePlatformDensity;
  final StudioDensity? _density;

  /// The device that the components are made for: [StudioDevice.desktop] or
  /// [StudioDevice.mobile]. When null, it is the one that the app runs on.
  final StudioDevice? device;

  /// The strength of the metal's texture: 0 is smooth, 1 is the default. Glass is always smooth.
  final double textureStrength;

  /// What the panels are made of; brushed aluminium by default.
  final StudioPanelMaterial panel;

  /// The displays of the readouts; glass in the theme's colours by default.
  final StudioDisplayTech display;

  /// The shape of the knobs; with ridges round a smooth top by default.
  final StudioKnobForm knob;

  /// The shape of the buttons; hard plastic by default.
  final StudioKeyForm key;

  /// How the labels on buttons and panels look; printed by default.
  final StudioLegendPrint legend;

  /// The indicator lights; round by default.
  final StudioLampForm lamp;

  /// The corners, used as given. [RawCorner.extraSmall] is for the knob of a switch or a slider, [RawCorner.small] for
  /// a readout, [RawCorner.medium] for buttons and fields, [RawCorner.large] for a display and [RawCorner.extraLarge]
  /// for panels, dialogs and sheets. Lights and knobs always stay round.
  ///
  /// ```dart
  /// final rounder = StudioThemeData.dark().copyWith(
  ///   shapeScheme: StudioThemeData.defaultShapeScheme.copyWith(
  ///     corners: StudioThemeData.defaultShapeScheme.corners.scaled(1.5),
  ///   ),
  /// );
  /// ```
  final RawShapeScheme shapeScheme;

  /// Studio's own corners: 3, 5, 6, 10 and 12.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 3,
      small: 5,
      medium: 6,
      large: 10,
      extraLarge: 12,
    ),
  );

  /// The corners with which Studio still looks like equipment, as from 4 to 10 for a button. It is only advice, which
  /// [studioBandOf] reads: nothing is held to it.
  static const RawShapeRanges shapeLimits = RawShapeRanges(
    extraSmall: RawBand(2, 5),
    small: RawBand(3, 8),
    medium: RawBand(4, 10),
    large: RawBand(6, 14),
    extraLarge: RawBand(8, 18),
  );

  /// The corners of the knob of a switch or a slider; 3 by default.
  double get radiusCap => shapeScheme.corners.extraSmall;

  /// The corners of a readout; 5 by default.
  double get radiusSmall => shapeScheme.corners.small;

  /// The corners of a button or a field; 6 by default.
  double get radiusKey => shapeScheme.corners.medium;

  /// The corners of a display; 10 by default.
  double get radiusDisplay => shapeScheme.corners.large;

  /// The corners of a recess with buttons in it: [radiusKey] and [StudioMetrics.recessInset] together, so that they
  /// follow those of the buttons.
  double get radiusBank => radiusKey + StudioMetrics.recessInset;

  /// The corners of a panel, a dialog or a sheet; 12 by default.
  double get radiusPanel => shapeScheme.corners.extraLarge;

  /// The styles of all components of a kind. A component's own `style` comes before them.
  final StudioComponentThemes components;

  /// The icons the components draw: [StudioGlyphs.roles], with yours in place of those you give.
  ///
  /// ```dart
  /// StudioThemeData.dark().copyWith(glyphs: const RawGlyphs.icons({RawGlyph.close: LucideIcons.circleX}))
  /// ```
  final RawGlyphs glyphs;

  /// How the components move; [StudioMotion.standard] by default.
  final StudioMotion motion;

  /// The smallest area to press. Null uses that of a [RawTapTargetScope] above, else ui_core's: 40 by 40 for a finger
  /// and 24 by 24 for a pointer.
  final RawTapTargets? tapTargets;

  /// Values of your own on the theme, each a [RawThemeExtension].
  final RawThemeExtensions extensions;

  /// The extension of type [T], or null.
  T? extension<T>() => extensions.get<T>();

  /// The glow round the numbers of a readout in the colour [light], as strong as [display] says; none when that has no
  /// glow.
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

  /// The height of a button at this density.
  double get controlHeight => density.height(StudioMetrics.controlHeight);

  /// The height of a row at this density.
  double get rowHeight => density.height(StudioMetrics.rowHeight);

  /// The height of the font's capitals as a part of its size; null when the font doesn't say, and [RawCapCenter] then
  /// measures it.
  double? get capHeightFactor => typeface.capHeight;

  /// A copy with the given values replaced. Without a [textTheme], new [colors] or a new [display] also change the
  /// colours of the text, and a new [typeface] makes all styles anew in that font.
  StudioThemeData copyWith({
    StudioColors? colors,
    StudioTextTheme? textTheme,
    RawTypeface? typeface,
    StudioDensity? density,
    StudioDevice? device,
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
          (typeface != null
              ? StudioTextTheme.of(
                  _behind(nextDisplay, nextColors),
                  typeface: nextFace,
                )
              : colors == null && display == null
              ? this.textTheme
              : this.textTheme._recoloured(
                  this.colors,
                  _behind(nextDisplay, nextColors),
                )),
      density: density ?? _density,
      device: device ?? this.device,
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

  /// The theme between [a] and [b] at [t].
  static StudioThemeData lerp(StudioThemeData a, StudioThemeData b, double t) {
    if (identical(a, b)) return a;
    return StudioThemeData(
      colors: StudioColors.lerp(a.colors, b.colors, t),
      textTheme: StudioTextTheme.lerp(a.textTheme, b.textTheme, t),
      typeface: t < 0.5 ? a.typeface : b.typeface,
      density: a._density == null && b._density == null
          ? null
          : StudioDensity.lerp(a.density, b.density, t),
      device: (t < 0.5 ? a : b).device,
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
    _density,
    device,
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
      ..add(EnumProperty<StudioDevice>('device', device, defaultValue: null))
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

/// Gives Studio's theme to [child], with its text, icons, selection colours, spacing and the smallest area to press.
/// Put it once in an app's `builder:`.
///
/// ```dart
/// MaterialApp(builder: (context, child) => StudioTheme(data: StudioThemeData.dark(), child: child!), home: const Home())
/// ```
class StudioTheme extends StatelessWidget {
  /// The theme [data] for [child].
  const StudioTheme({super.key, required this.data, required this.child});

  /// The theme.
  final StudioThemeData data;

  /// The widget that gets the theme.
  final Widget child;

  static final StudioThemeData _fallback = StudioThemeData.light();

  /// The theme above [context]; Studio's light theme when there is none.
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
    final own =
        data.tapTargets ??
        RawTapTargets.maybeOf(context) ??
        RawTapTargets.fallback;
    // What is made for a finger is as large to press with a mouse.
    final targets = data.device == StudioDevice.mobile
        ? own.copyWith(pointer: own.touch)
        : own;
    // The face in use, so a label in it centres by its own capitals; an app's own faces above stay below it.
    Widget under = RawTypefaceScope.merge(
      typefaces: [data.typeface],
      child: _InheritedStudioTheme(
        theme: this,
        child: RawSpacingScope(
          spacing: RawSpacing.fallback,
          child: RawTapTargetScope(
            targets: targets,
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
    );
    return under;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<StudioThemeData>('data', data));
  }
}

class _InheritedStudioTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _InheritedStudioTheme({required this.theme, required super.child});

  final StudioTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      StudioTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedStudioTheme old) =>
      theme.data != old.theme.data;
}

/// A [StudioTheme] that changes to new [data] smoothly, as from light to dark mode. With Reduce Motion it changes at
/// once.
///
/// ```dart
/// AnimatedStudioTheme(data: dark ? StudioThemeData.dark() : StudioThemeData.light(), child: page)
/// ```
class AnimatedStudioTheme extends ImplicitlyAnimatedWidget {
  /// Changes to [data] whenever that is another one.
  const AnimatedStudioTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve = Curves.easeOut,
    super.duration = const Duration(milliseconds: 240),
    super.onEnd,
  });

  /// The theme to change to.
  final StudioThemeData data;

  /// The widget that gets the theme.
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
    data: rawReduceMotionOf(context) ? widget.data : _data!.evaluate(animation),
    child: widget.child,
  );
}

class _StudioThemeTween extends Tween<StudioThemeData> {
  _StudioThemeTween({super.begin});

  @override
  StudioThemeData lerp(double t) => StudioThemeData.lerp(begin!, end!, t);
}

/// Studio's theme from a [BuildContext].
extension StudioThemeContext on BuildContext {
  /// The theme of [StudioTheme.of].
  StudioThemeData get studioTheme => StudioTheme.of(this);
}

// The words of the Material and Cupertino libraries Studio is built on, which
// StudioTheme gives its parts when the app gives none: English in any locale.

/// [colors] with the glass and the numbers of [display] where it sets them.
StudioColors _behind(StudioDisplayTech display, StudioColors colors) {
  final StudioDisplayTech(:glassTone, :glassLow, color: ink) = display;
  if (glassTone == null && glassLow == null && ink == null) return colors;
  return colors.copyWith(
    readout: glassTone,
    readoutLow: glassLow ?? glassTone,
    readoutLit: ink,
    // A trace on its glass, however pale that is.
    readoutDim: ink == null
        ? null
        : RawPalette.readableTone(
            Color.lerp(ink, glassTone ?? colors.readout, 0.55)!,
            on: [
              glassTone ?? colors.readout,
              glassLow ?? glassTone ?? colors.readoutLow,
            ],
            ratio: 3,
          ),
  );
}
