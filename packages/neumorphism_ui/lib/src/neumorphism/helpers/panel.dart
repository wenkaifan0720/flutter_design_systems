// The raised panel every pop-up overlay opens (a split button's menu, a menu bar's menus, a popover, a hover card, a
// combobox's and a multi-select's list, the command palette), and the row a menu-like list draws: the same slab and the
// same pressed-in row as NeumorphicMenu, so a ui_core behaviour's surface is the look's menu exactly. Hidden from the
// barrel.
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../frames.dart';
import '../shapes.dart';
import '../chrome_metrics.dart';
import '../theme.dart';
import 'corners.dart';
import 'icon_slot.dart';
import 'cap_label.dart';
import 'cell_bank.dart' show NeumorphicChosenBand;
import 'moulded.dart';
import 'relief.dart';
import 'slot.dart';
import 'inner_shade.dart' show NeumorphicOutline;

/// The outline of a menu's panel.
OutlinedBorder _panelShape(NeumorphicThemeData t) =>
    t.shapes.corner(t.shapes.slab);

/// The outline of a row in the panel, [inset] inside it.
OutlinedBorder _panelRowShape(BuildContext context, {double inset = 12}) {
  final t = NeumorphicTheme.of(context);
  final look = neumorphicStyleOf([t.menuStyle], const {});
  final slab = _panelShape(t);
  return NeumorphicShapes.inset(
    neumorphicCut(context, look, slab),
    inset +
        (look.shape ?? slab).dimensions
            .resolve(Directionality.of(context))
            .left,
  );
}

/// The space between the edge of a menu and its rows.
const double neumorphicMenuInset = 6;

/// The height of an option in the list of a field, for a finger.
const double neumorphicOptionHeight = 48;

/// The style of an option in the list of a field, for a finger.
const NeumorphicStyle neumorphicOptionStyle = NeumorphicStyle(
  minimumSize: WidgetStatePropertyAll(Size(0, neumorphicOptionHeight)),
);

/// The height of an option in [theme]: [neumorphicOptionHeight], and as high as the controls of the device that the
/// theme names.
double neumorphicOptionHeightIn(NeumorphicThemeData theme) =>
    theme.device == null
    ? neumorphicOptionHeight
    : theme.density.height(neumorphicOptionHeight);

/// The style of an option as high as [neumorphicOptionHeightIn].
NeumorphicStyle neumorphicOptionStyleIn(NeumorphicThemeData theme) =>
    theme.device == null
    ? neumorphicOptionStyle
    : NeumorphicStyle(
        minimumSize: WidgetStatePropertyAll(
          Size(0, neumorphicOptionHeightIn(theme)),
        ),
      );

/// The space above and below the words of a row in [theme].
double neumorphicRowRoomIn(NeumorphicThemeData theme) =>
    theme.device == null ? 10 : math.max(4, 10 + theme.density.heightDelta / 2);

/// The space between the edge of a field's list and its rows.
const double _fieldListInset = 3;

/// The space round the rows of a field's list, and the space round their text. The text then begins where that of the
/// field does, [textStart] from its edge. [frame] is the space that the shape of the list takes.
({double panel, double row}) neumorphicFieldListInsets(
  double textStart, {
  double frame = 0,
}) {
  final panel = math.max(0.0, _fieldListInset - frame);
  return (panel: panel, row: math.max(4.0, textStart - panel - frame));
}

/// As [neumorphicFieldListInsets], for the panel below a field with [style].
({double panel, double row}) neumorphicFieldPanelInsets(
  BuildContext context,
  NeumorphicStyle? style,
) {
  final t = NeumorphicTheme.of(context);
  final direction = Directionality.of(context);
  final textStart = neumorphicFieldTextStart(context, style);
  final given = neumorphicStyleOf([t.menuStyle], const {}).shape;
  if (given != null) {
    return neumorphicFieldListInsets(
      textStart,
      frame: given.dimensions.resolve(direction).left,
    );
  }
  final list = neumorphicFieldListInsets(textStart);
  return (
    panel: list.panel - _panelShape(t).dimensions.resolve(direction).left,
    row: list.row,
  );
}

/// How far from its edge the text of a field with [style] begins.
double neumorphicFieldTextStart(BuildContext context, NeumorphicStyle? style) {
  final t = NeumorphicTheme.of(context);
  final direction = Directionality.of(context);
  final look = neumorphicStyleOf([style, t.textFieldStyle], const {});
  final inset =
      (look.padding(direction) ??
          t.density.padding(const EdgeInsets.symmetric(horizontal: 14))) +
      (look.shape?.dimensions.resolve(direction) ?? EdgeInsets.zero);
  return direction == TextDirection.rtl ? inset.right : inset.left;
}

/// Draws the keyboard focus of a surface with the outline [border]: it is raised further. A smaller [reach] is for a
/// small surface.
CustomPainter neumorphicFocusLift(
  NeumorphicThemeData t,
  OutlinedBorder border, {
  double reach = 1,
}) => _Lift(t.colors, t.reliefDepth, border, reach);

class _Lift extends CustomPainter {
  const _Lift(this.c, this.elevation, this.border, this.reach);
  final NeumorphicColors c;
  final NeumorphicReliefDepth elevation;
  final OutlinedBorder border;
  final double reach;

  @override
  void paint(Canvas canvas, Size size) => neumorphicPaintFocusLift(
    canvas,
    border.neumorphicPath(Offset.zero & size),
    c,
    reach: reach,
    elevation: elevation,
  );

  @override
  bool shouldRepaint(_Lift old) =>
      old.c != c ||
      old.elevation != elevation ||
      old.border != border ||
      old.reach != reach;
}

/// The panel of a menu, a popover or another list that opens. [child] scrolls when it is higher than [maxHeight].
class NeumorphicPanel extends StatelessWidget {
  /// A panel with [child].
  const NeumorphicPanel({
    super.key,
    required this.child,
    this.presence,
    this.side = RawPopoverSide.below,
    this.width,
    this.maxHeight,
    this.padding = const EdgeInsets.all(12),
    this.style,
    this.semanticLabel,
    this.menu = false,
  });

  /// The content.
  final Widget child;

  /// How much of it shows, from 0 to 1; null shows all of it.
  final Animation<double>? presence;

  /// The side of the button where the panel is, for the direction in which it moves in.
  final RawPopoverSide side;

  /// The width; null takes that of the content.
  final double? width;

  /// The largest height; null sets no limit.
  final double? maxHeight;

  /// The space round [child].
  final EdgeInsets padding;

  /// The style; it overrides [NeumorphicThemeData.menuStyle].
  final NeumorphicStyle? style;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it holds the rows of a menu. Only one of them is then marked: the one under the mouse or the one with the
  /// keyboard focus, whichever was used last.
  final bool menu;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    Widget panel = NeumorphicSurface(
      cast: NeumorphicSurfaceLevel.part,
      style: style,
      themeStyle: t.menuStyle,
      shape: _panelShape(t),
      radius: t.shapes.slab,
      outlined: true,
      padding: padding,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: width ?? 0,
          maxWidth: width ?? double.infinity,
          maxHeight: maxHeight ?? double.infinity,
        ),
        child: menu ? _MenuPlace(child: child) : child,
      ),
    );
    if (semanticLabel != null) {
      panel = Semantics(
        container: true,
        explicitChildNodes: true,
        label: semanticLabel,
        child: panel,
      );
    }
    final p = presence;
    if (p == null) return panel;
    final from = switch (side) {
      RawPopoverSide.below => const Offset(0, -6),
      RawPopoverSide.above => const Offset(0, 6),
      RawPopoverSide.start => const Offset(6, 0),
      RawPopoverSide.end => const Offset(-6, 0),
    };
    return AnimatedBuilder(
      animation: p,
      child: panel,
      builder: (context, child) {
        final v = p.value.clamp(0.0, 1.0);
        return Opacity(
          opacity: v,
          child: Transform.translate(offset: from * (1 - v), child: child),
        );
      },
    );
  }
}

/// A row of a menu or of a list in a [NeumorphicPanel]. The chosen row is pressed in with a tint of the accent colour,
/// and the one under the mouse or with the focus is pressed in a little.
class NeumorphicPanelRow extends StatelessWidget {
  /// A row called [label].
  const NeumorphicPanelRow({
    super.key,
    required this.label,
    required this.states,
    this.icon,
    this.iconRoom,
    this.checked = false,
    this.danger = false,
    this.trailing,
    this.note,
    this.submenu = false,
    this.highlighted = false,
    this.style,
    this.inset = 10,
    this.panelInset = neumorphicMenuInset,
    this.checkAtEnd = false,
    this.reserveIconSpace = true,
  });

  /// The space at the sides of the row's content.
  final double inset;

  /// The space between the panel and the row, so that the corners of the row fit those of the panel.
  final double panelInset;

  /// Whether its check mark is at the end, and not before the label.
  final bool checkAtEnd;

  /// Whether it keeps space for an icon, because another row has one.
  final bool reserveIconSpace;

  /// The label.
  final Widget label;

  /// The states to show.
  final Set<WidgetState> states;

  /// An icon before the label.
  final Widget? icon;

  /// The largest width of [icon], if it is larger than an icon; null uses the size of one.
  final double? iconRoom;

  /// Whether it has a check mark.
  final bool checked;

  /// Whether it destroys something. It is then red, with a warning mark if there is no [icon].
  final bool danger;

  /// A widget at the end, such as a shortcut.
  final Widget? trailing;

  /// A second text below the label.
  final Widget? note;

  /// Whether it opens a menu, shown by a chevron at its end.
  final bool submenu;

  /// Whether it is marked as the active row, whatever its states are.
  final bool highlighted;

  /// The style; it overrides [NeumorphicThemeData.menuStyle]. It is for the row, in each state.
  ///
  /// Doesn't use `sideColor`, `side`, `shape`, `borderRadius` and `corners`.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([style, t.menuStyle], states);
    // The row's own room and size are its own style's: the menu's part style sizes and pads the panel round the rows.
    final own = neumorphicStyleOf([style], states);

    final enabled = !states.contains(WidgetState.disabled);
    // One quiet sink for the active row, so a raised key never stands in the raised panel: the pointer's row, or one
    // whose menu is open, sinks a little in the row's concentric outline; the keyboard's place sinks the same, a little
    // deeper; a row held under a finger presses in deeper under a breath of the pigment; the chosen row is
    // pressed in under the pigment's wash. Only the chosen row is ever pressed in at rest.
    // In a menu's panel ([NeumorphicPanel.menu]) the last to move, the keys or the pointer, has the one lit row: the
    // keys' place lifts only while the keys moved last, the pointer's row stands up only while the pointer did.
    final place = context
        .dependOnInheritedWidgetOfExactType<_MenuPlaceScope>()
        ?.keys;
    final focus = place == null || !enabled ? null : Focus.maybeOf(context);
    final chosen = enabled && checked;
    final held = enabled && !chosen && states.contains(WidgetState.pressed);
    final keys =
        enabled && place != false && states.contains(WidgetState.focused);
    final raised =
        enabled &&
        !chosen &&
        !held &&
        !keys &&
        (highlighted ||
            (place != true && states.contains(WidgetState.hovered)) ||
            states.contains(WidgetState.selected));
    final border = _panelRowShape(context, inset: panelInset);
    final ink = !enabled
        ? c.textTertiary
        : danger
        ? c.danger
        : c.text;
    final words = t.textTheme.body
        .copyWith(
          color: ink,
          fontWeight: checked ? FontWeight.w700 : FontWeight.w500,
        )
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final iconSize = math.max(20.0, look.iconSize ?? 20);
    // A row that destroys says so in its glyph slot when it has no glyph of its own, as a menu's row does: parked at
    // the row's far end the triangle read as an error badge on it.
    final glyph =
        icon ?? (danger ? neumorphicGlyph(context, RawGlyph.warning) : null);
    final high = neumorphicRowRoomIn(t);
    final row = CustomPaint(
      painter: held
          ? NeumorphicPanelRowRelief(
              c,
              neumorphicElevation(t, look),
              look.backgroundColor ?? c.background,
              border,
            )
          : raised || (keys && !chosen)
          ? NeumorphicPanelRowRaise(
              c,
              neumorphicElevation(t, look),
              border,
              focus: keys,
            )
          : null,
      foregroundPainter: keys && chosen
          ? NeumorphicPanelRowRaise(
              c,
              neumorphicElevation(t, look),
              border,
              focus: true,
              shadingOnly: true,
            )
          : null,
      child: Container(
        constraints: neumorphicSizeConstraints(
          own,
          BoxConstraints(
            minHeight: NeumorphicChromeMetrics.targetOf(context).height,
          ),
        ),
        // A shortcut at the end keeps clear of the band's end as the words do of its start: at the row's 8 it sat
        // jammed against the band while the words, past an icon's room, started 38 in.
        padding:
            own.padding(Directionality.of(context)) ??
            EdgeInsetsDirectional.fromSTEB(
              inset,
              high,
              trailing != null ? inset + 8 : inset,
              high,
            ),
        child: Row(
          children: [
            if (glyph != null ||
                (!checkAtEnd && (reserveIconSpace || checked))) ...[
              ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: iconSize,
                  maxWidth: math.max(iconSize, iconRoom ?? 0),
                ),
                child: checked && !checkAtEnd
                    ? neumorphicGlyph(
                        context,
                        RawGlyph.check,
                        size: look.iconSize,
                        color: look.foregroundColor ?? c.pigmentTextOnTint,
                      )
                    : glyph == null
                    ? null
                    : neumorphicIconSlot(
                        glyph,
                        size: look.iconSize,
                        color: look.foregroundColor ?? ink,
                      ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  neumorphicLabel(neumorphicText(label, style: words)),
                  if (note != null)
                    neumorphicText(
                      note!,
                      style: t.textTheme.micro.copyWith(
                        color: enabled ? c.textTertiary : c.quiet,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 12),
              neumorphicLabel(
                neumorphicText(
                  trailing!,
                  // Keys read in the order they are held, at either end of a row: right to left, the modifier's sign
                  // (a neutral, as ⌘ is) went to the paragraph's side, "N ⌘".
                  textDirection: TextDirection.ltr,
                  style: t.textTheme.micro.tabular.copyWith(
                    color: enabled ? c.textTertiary : c.quiet,
                  ),
                ),
              ),
            ],
            if (submenu) ...[
              const SizedBox(width: 8),
              neumorphicGlyph(
                context,
                RawGlyph.chevronEnd,
                size: 16,
                color: ink,
              ),
            ],
            if (checkAtEnd && checked) ...[
              const SizedBox(width: 10),
              neumorphicGlyph(
                context,
                RawGlyph.check,
                size: iconSize,
                color: look.foregroundColor ?? c.pigmentTextOnTint,
              ),
            ],
          ],
        ),
      ),
    );
    // An app's own fill for the row's states keeps its say over the chosen row's face.
    final face = chosen && look.backgroundColor != null
        ? CustomPaint(
            painter: NeumorphicPanelRowRelief(
              c,
              neumorphicElevation(t, look),
              look.backgroundColor,
              border,
            ),
            child: row,
          )
        : NeumorphicChosenBand(chosen: chosen, border: border, child: row);
    if (focus == null) return face;
    // The pointer's moves take the keys' place, as in a native menu: the keys go on from the pointer's row. A move,
    // not a row scrolled under a resting pointer.
    return MouseRegion(
      // Not a finger's hover: the web sends one as a finger lifts, and no
      // exit follows it.
      onHover: (event) {
        if (event.kind == PointerDeviceKind.touch) return;
        if (!focus.hasFocus) focus.requestFocus();
      },
      child: face,
    );
  }
}

/// Remembers whether the keyboard or the mouse was used last in a menu.
class _MenuPlace extends StatefulWidget {
  const _MenuPlace({required this.child});

  final Widget child;

  @override
  State<_MenuPlace> createState() => _MenuPlaceState();
}

class _MenuPlaceState extends State<_MenuPlace> {
  late bool _keys;

  @override
  void initState() {
    super.initState();
    _keys = HardwareKeyboard.instance.logicalKeysPressed.any(
      (key) =>
          key == LogicalKeyboardKey.enter ||
          key == LogicalKeyboardKey.numpadEnter ||
          key == LogicalKeyboardKey.space ||
          key == LogicalKeyboardKey.arrowDown ||
          key == LogicalKeyboardKey.arrowUp ||
          key == LogicalKeyboardKey.arrowLeft ||
          key == LogicalKeyboardKey.arrowRight,
    );
    HardwareKeyboard.instance.addHandler(_key);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_key);
    super.dispose();
  }

  /// Notes that the keyboard was used.
  bool _key(KeyEvent event) {
    if (event is KeyDownEvent && !_keys && mounted) {
      setState(() => _keys = true);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => Listener(
    // Not a finger's hover: the web sends one as a finger lifts, and no
    // exit follows it.
    onPointerHover: (event) {
      if (event.kind == PointerDeviceKind.touch) return;
      if (_keys) setState(() => _keys = false);
    },
    child: _MenuPlaceScope(keys: _keys, child: widget.child),
  );
}

class _MenuPlaceScope extends InheritedWidget {
  const _MenuPlaceScope({required this.keys, required super.child});

  final bool keys;

  @override
  bool updateShouldNotify(_MenuPlaceScope old) => old.keys != keys;
}

/// The light edge of a row in dark mode, made [lift] times as strong.
Color _nightRowLip(NeumorphicColors c, double lift) =>
    Color.lerp(c.background, c.highlight, lift)!;

/// Draws the row under the mouse, or one whose menu is open, as pressed in a little, and with [focus] a little further.
/// With [shadingOnly] it draws only the shadow, for a row with a surface of its own.
class NeumorphicPanelRowRaise extends CustomPainter {
  /// A row with the outline [border].
  const NeumorphicPanelRowRaise(
    this.colors,
    this.elevation,
    this.border, {
    this.focus = false,
    this.shadingOnly = false,
  });

  /// The colours.
  final NeumorphicColors colors;

  /// How strong the relief is.
  final NeumorphicReliefDepth elevation;

  /// The outline of the row.
  final OutlinedBorder border;

  /// Whether the row has the keyboard focus.
  final bool focus;

  /// Whether only the shadow is drawn.
  final bool shadingOnly;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shape = border.neumorphicPath(box);
    // The keys' place sinks the same, a little deeper and darker.
    final deep = focus || shadingOnly;
    const clear = Color(0x00000000);
    // In dark mode the wall's light and shade sit close to the dark panel: the row's lip lifts and its shade deepens
    // further than in light mode, so the sink reads as light mode's does.
    final night = colors.dark;
    neumorphicPaintPressed(
      canvas,
      shape,
      colors,
      light: deep ? (const Offset(-3, -3), 8) : (const Offset(-2, -2), 6),
      lightColor: night ? _nightRowLip(colors, deep ? 3.4 : 2.8) : null,
      dark: deep ? (const Offset(3, 3), 8) : (const Offset(2, 2), 6),
      darkColor: deep || night
          ? colors.shadowInset.withValues(
              alpha: math.min(
                1,
                colors.shadowInset.a * (deep ? 1.6 : 1) * (night ? 1.6 : 1),
              ),
            )
          : null,
      surface: shadingOnly
          ? const RawLinearGradient(colors: [clear, clear]).createShader(box)
          : null,
      elevation: elevation,
    );
  }

  @override
  bool shouldRepaint(NeumorphicPanelRowRaise old) =>
      old.colors != colors ||
      old.elevation != elevation ||
      old.border != border ||
      old.focus != focus ||
      old.shadingOnly != shadingOnly;
}

/// Draws a row as pressed in a little, in [fill] or in a light tint of the accent colour.
class NeumorphicPanelRowRelief extends CustomPainter {
  /// A row with the outline [border].
  const NeumorphicPanelRowRelief(
    this.colors,
    this.elevation,
    this.fill,
    this.border,
  );

  /// The colours.
  final NeumorphicColors colors;

  /// How strong the relief is.
  final NeumorphicReliefDepth elevation;

  /// The colour from a style.
  final Color? fill;

  /// The outline of the row.
  final OutlinedBorder border;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final shape = border.neumorphicPath(box);
    final tint =
        fill ??
        Color.alphaBlend(
          colors.pigment.withValues(alpha: .08),
          colors.background,
        );
    // In dark mode a row held lifts its lip and deepens its shade further than in light mode (as the pointer's row
    // does).
    final night = colors.dark;
    neumorphicPaintPressed(
      canvas,
      shape,
      colors,
      light: night ? (const Offset(-2, -2), 4) : (const Offset(-1, -1), 3),
      lightColor: night ? _nightRowLip(colors, 3.4) : null,
      dark: night ? (const Offset(2, 2), 4) : (const Offset(1, 1), 3),
      darkColor: night
          ? colors.shadowInset.withValues(
              alpha: math.min(1, colors.shadowInset.a * 2),
            )
          : null,
      surface: RawLinearGradient(colors: [tint, tint]).createShader(box),
      tone: neumorphicIsColourSurface(fill, colors) ? fill : null,
      elevation: elevation,
    );
  }

  @override
  bool shouldRepaint(NeumorphicPanelRowRelief old) =>
      old.colors != colors ||
      old.elevation != elevation ||
      old.fill != fill ||
      old.border != border;
}
