// The open list Clay's select and menus share: a floating volume of clay
// holding rows, one current row at a time pressed into it as a soft well.

import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../fonts.dart';
import '../surface.dart';
import '../theme.dart';
import 'slot.dart';
import 'corners.dart';

/// The equal inset every row keeps from the panel's edges, all round: with
/// a row's own inset, its text starts where a field's do.
const double clayMenuInset = ClaySpacing.tight;

/// The panel's corner radius in [theme] (its large step); a row's is this
/// less [clayMenuInset], so the two curves run side by side.
double clayMenuRadius(ClayThemeData theme) => theme.shapeScheme.corners.large;

/// One row of a [ClayMenuList].
@immutable
class ClayMenuEntry<T> {
  /// A row for [value], reading [label].
  const ClayMenuEntry({
    required this.value,
    required this.label,
    this.leading,
    this.enabled = true,
    this.isDestructiveAction = false,
  });

  /// What choosing the row gives.
  final T value;

  /// Its text.
  final Widget label;

  /// A glyph before the text.
  final Widget? leading;

  /// Whether it can be chosen.
  final bool enabled;

  /// Whether it destroys something: its text in the danger text colour.
  final bool isDestructiveAction;
}

/// A floating panel of rows. [chosen] marks the current value (its text in
/// the accent's text colour, a check at its end) and is in view when the list opens.
/// One row is highlighted at a time: the pointer's while the pointer moves, the
/// focused one once a key is pressed; a list a pointer opened lights none.
class ClayMenuList<T> extends StatefulWidget {
  /// A panel of [entries].
  const ClayMenuList({
    super.key,
    required this.entries,
    required this.onChosen,
    required this.rowHeight,
    required this.maxHeight,
    this.chosen,
    this.hasChosen = false,
    this.style,
  });

  /// The rows.
  final List<ClayMenuEntry<T>> entries;

  /// Called with a row's value when it is chosen.
  final ValueChanged<T> onChosen;

  /// Each row's height.
  final double rowHeight;

  /// The space the panel may take; it scrolls past it.
  final double maxHeight;

  /// The value now chosen, with [hasChosen].
  final T? chosen;

  /// Whether the list marks a chosen value (a select); a menu of actions
  /// marks none.
  final bool hasChosen;

  /// The panel's own style, over [ClayThemeData.menuStyle]: `fill` the slab
  /// its rows float on.
  ///
  /// Reads only `fill`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`,
  /// `depth` and `shadows`.
  final ClayStyle? style;

  @override
  State<ClayMenuList<T>> createState() => _ClayMenuListState<T>();
}

class _ClayMenuListState<T> extends State<ClayMenuList<T>> {
  late List<FocusNode> _nodes = _make();
  final ScrollController _scroll = ScrollController();

  // The row under a moving pointer; a key clears it, so the pointer's row
  // and the keys' row are never both lit.
  int? _pointerRow;

  List<FocusNode> _make() => [
    for (final e in widget.entries)
      FocusNode(debugLabel: 'ClayMenu ${clayTextOf(e.label)}'),
  ];

  @override
  void didUpdateWidget(ClayMenuList<T> old) {
    super.didUpdateWidget(old);
    if (old.entries.length != widget.entries.length) {
      for (final n in _nodes) {
        n.dispose();
      }
      _nodes = _make();
    }
  }

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  void _point(int i) {
    if (_pointerRow == i) return;
    setState(() => _pointerRow = i);
    if (widget.entries[i].enabled) _nodes[i].requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    // The menu floats a shade lighter than the clay at night, so it stands
    // off the page it covers without a glow ([clayMenuFace]); an app's fill
    // tints it as a context menu's.
    final layered = RawStyleOf([widget.style, theme.menuStyle], const {});
    final fill = layered.backgroundColor;
    final panel = clayStyledDecoration(
      fill == null
          ? clayMenuDecoration(theme)
          : clayMenuDecoration(theme).tinted(c, fill),
      theme,
      layered,
      RawCorner.large,
    );
    final pad =
        layered.padding(Directionality.of(context)) ??
        const EdgeInsets.all(clayMenuInset);
    // A row's well keeps to the panel's corners less its inset (family rule
    // 8).
    final row = clayNestedIn(ClaySurfaceDecoration.well(c), panel, pad);
    final rows = widget.entries.length;
    final fullHeight = rows * widget.rowHeight + pad.vertical;
    final cap = math.max(
      widget.rowHeight + pad.vertical,
      math.min(widget.maxHeight, widget.rowHeight * 7.5 + pad.vertical),
    );
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent && _pointerRow != null) {
          setState(() => _pointerRow = null);
        }
        return KeyEventResult.ignored;
      },
      child: layered.constrain(
        ClaySurface(
          decoration: panel,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: math.min(fullHeight, cap)),
            child: MouseRegion(
              onExit: (_) => setState(() => _pointerRow = null),
              child: SingleChildScrollView(
                controller: _scroll,
                padding: pad,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, e) in widget.entries.indexed)
                      _row(theme, c, i, e, row, layered),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(
    ClayThemeData theme,
    ClayColors c,
    int i,
    ClayMenuEntry<T> e,
    ClaySurfaceDecoration row,
    RawStyleOf layered,
  ) {
    final isChosen = widget.hasChosen && e.value == widget.chosen;
    return MouseRegion(
      onEnter: (_) => _point(i),
      // Not a finger's hover: the web sends one as a finger lifts, and no
      // exit follows it.
      onHover: (e) {
        if (e.kind != PointerDeviceKind.touch) _point(i);
      },
      child: RawButton(
        focusNode: _nodes[i],
        onPressed: e.enabled ? () => widget.onChosen(e.value) : null,
        autofocus: isChosen,
        selected: isChosen,
        semanticSelected: widget.hasChosen ? isChosen : null,
        semanticLabel: clayTextOf(e.label),
        excludeSemantics: clayTextOf(e.label) != null,
        builder: (context, states, _) {
          final focused = states.contains(WidgetState.focused);
          final lit =
              focused ||
              (states.contains(WidgetState.hovered) && _pointerRow == i);
          final pressed = states.contains(WidgetState.pressed);
          final well = row;
          final show = lit || pressed;
          // The chosen row's accent words, on the well that comes up under
          // the pointer or the keys ([ClayColors.wellAccentInk]).
          final words = !e.enabled
              ? c.textDisabled
              : e.isDestructiveAction
              ? c.dangerText
              : isChosen
              ? (show ? c.wellAccentText : c.accentText)
              : c.text;
          final weight = isChosen ? FontWeight.w600 : FontWeight.w400;
          return SizedBox(
            height: widget.rowHeight,
            child: AnimatedClaySurface(
              decoration: well.copyWith(
                color: show ? null : well.color.withValues(alpha: 0),
                lightOpacity: show ? null : 0,
                shadeOpacity: show
                    ? well.shadeOpacity * (pressed ? 1.4 : 1)
                    : 0,
                focus: focused ? 1 : 0,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: ClaySpacing.medium,
                ),
                child: Row(
                  children: [
                    if (e.leading != null) ...[
                      IconTheme.merge(
                        data: IconThemeData(
                          size: layered.iconSize ?? 20,
                          color: words,
                        ),
                        child: e.leading!,
                      ),
                      const SizedBox(width: ClaySpacing.medium),
                    ],
                    Expanded(
                      child: claySlot(
                        e.label,
                        theme.textTheme.body
                            .copyWith(
                              color: words,
                              fontWeight: weight,
                              fontVariations: clayWeight(weight),
                            )
                            .merge(layered.textStyle),
                        (w, s) => RawCapCenter(
                          capHeightFactor: ClayTheme.of(context)
                              .capHeightFactor,
                          child: Text(
                            w,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: s,
                          ),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isChosen) ...[
                      const SizedBox(width: ClaySpacing.small),
                      SizedBox.square(
                        dimension: 18,
                        child: CustomPaint(painter: ClayCheckPainter(words)),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A rounded check mark, drawn to fit its box.
class ClayCheckPainter extends CustomPainter {
  /// A check of [color], drawn [progress] of its way, [stroke] wide.
  ClayCheckPainter(this.color, {this.progress = 1, this.stroke = 2.4});

  /// Its colour.
  final Color color;

  /// How much of it is drawn, 0 to 1.
  final double progress;

  /// Its line's width.
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final path = Path()
      ..moveTo(size.width * 0.18, size.height * 0.53)
      ..lineTo(size.width * 0.42, size.height * 0.76)
      ..lineTo(size.width * 0.84, size.height * 0.28);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    if (progress >= 1) {
      canvas.drawPath(path, paint);
      return;
    }
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(ClayCheckPainter old) =>
      old.color != color || old.progress != progress || old.stroke != stroke;
}

/// A soft chevron that turns from down to up as [open] goes 0 to 1.
class ClayChevronPainter extends CustomPainter {
  /// A chevron of [color], turned [open] of the way up.
  ClayChevronPainter(this.color, this.open);

  /// Its colour.
  final Color color;

  /// How far it has turned, 0 (down) to 1 (up).
  final double open;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas
      ..save()
      ..translate(w / 2, h / 2)
      ..rotate(math.pi * open)
      ..translate(-w / 2, -h / 2);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.22, h * 0.38)
        ..lineTo(w * 0.5, h * 0.64)
        ..lineTo(w * 0.78, h * 0.38),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(ClayChevronPainter old) =>
      old.color != color || old.open != open;
}

/// One row of a menu driven by ui_core (a split key's, a menu button's, a
/// context menu's, a menu bar's): words, an optional glyph and trailing
/// words, pressed into the panel as a soft well while it is highlighted.
class ClayMenuRow extends StatelessWidget {
  /// A row reading [label] in [states].
  const ClayMenuRow({
    super.key,
    required this.label,
    required this.states,
    this.leading,
    this.trailing,
    this.isDestructiveAction = false,
    this.chosen = false,
    this.height,
    this.style,
    this.well,
  });

  /// Its text.
  final Widget label;

  /// The row's states (highlighted when focused or hovered, pressed, disabled).
  final Set<WidgetState> states;

  /// A glyph before the text.
  final Widget? leading;

  /// Something at its end: a shortcut, a chevron.
  final Widget? trailing;

  /// Whether it destroys something.
  final bool isDestructiveAction;

  /// Whether it is the chosen one (words in the accent's text colour, a check).
  final bool chosen;

  /// Its height; the theme's row height when null.
  final double? height;

  /// The menu's style layers: the row keeps to the panel's corners less its
  /// inset, its text takes their `textStyle` and its glyphs their
  /// `iconSize`. Null: Clay's own.
  final RawStyleOf? style;

  /// The well it comes up on, where its panel is no menu's (a palette's);
  /// null, the menu's ([clayMenuRowWell]).
  final ClaySurfaceDecoration? well;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final focused = states.contains(WidgetState.focused);
    final pressed = states.contains(WidgetState.pressed);
    final disabled = states.contains(WidgetState.disabled);
    final show =
        focused ||
        pressed ||
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.selected) && !chosen;
    final layered = style;
    final well =
        this.well ??
        clayMenuRowWell(theme, layered, Directionality.of(context));
    // Chosen words on the well that comes up under the pointer or the keys
    // ([ClayColors.wellAccentInk]).
    final words = disabled
        ? c.textDisabled
        : isDestructiveAction
        ? c.dangerText
        : chosen
        ? (show ? c.wellAccentText : c.accentText)
        : c.text;
    final weight = chosen ? FontWeight.w600 : FontWeight.w400;
    return SizedBox(
      height:
          height ??
          theme.density.height(ClayMetrics.controlHeight - 4, least: 16),
      child: AnimatedClaySurface(
        decoration: well.copyWith(
          color: show ? null : well.color.withValues(alpha: 0),
          lightOpacity: show ? null : 0,
          shadeOpacity: show ? well.shadeOpacity * (pressed ? 1.4 : 1) : 0,
          focus: focused ? 1 : 0,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: ClaySpacing.medium),
          child: Row(
            children: [
              if (leading != null) ...[
                IconTheme.merge(
                  data: IconThemeData(
                    size: layered?.iconSize ?? 20,
                    color: words,
                  ),
                  child: leading!,
                ),
                const SizedBox(width: ClaySpacing.medium),
              ],
              Expanded(
                child: claySlot(
                  label,
                  theme.textTheme.body
                      .copyWith(
                        color: words,
                        fontWeight: weight,
                        fontVariations: clayWeight(weight),
                      )
                      .merge(layered?.textStyle),
                  (w, s) => RawCapCenter(
                    capHeightFactor: ClayTheme.of(context).capHeightFactor,
                    child: Text(
                      w,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: s,
                    ),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: ClaySpacing.medium),
                DefaultTextStyle.merge(
                  style: theme.textTheme.secondary,
                  child: IconTheme.merge(
                    data: IconThemeData(size: 18, color: c.textSecondary),
                    child: trailing!,
                  ),
                ),
              ],
              if (chosen) ...[
                const SizedBox(width: ClaySpacing.small),
                SizedBox.square(
                  dimension: 18,
                  child: CustomPaint(painter: ClayCheckPainter(words)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The clay a menu or a field's options float in: in dark mode a shade
/// lighter than the cards, so it stands off what it covers.
ClaySurfaceDecoration clayMenuDecoration(ClayThemeData theme) {
  final c = theme.colors;
  final night = c.brightness == Brightness.dark;
  return ClaySurfaceDecoration.floating(
    c,
    color: night ? Color.lerp(c.clay, c.light, 0.06)! : c.clay,
    radius: clayMenuRadius(theme),
  );
}

/// The well a menu's row comes up on: the panel's corners, in the outline
/// [layered] gives it, less the panel's inset (family rule 8).
ClaySurfaceDecoration clayMenuRowWell(
  ClayThemeData theme,
  RawStyleOf? layered,
  TextDirection direction,
) {
  final c = theme.colors;
  if (layered == null) {
    return ClaySurfaceDecoration.well(
      c,
      radius: clayMenuRadius(theme) - clayMenuInset,
    );
  }
  final panel = clayStyledDecoration(
    clayMenuDecoration(theme),
    theme,
    layered,
    RawCorner.large,
  );
  final pad = layered.padding(direction) ?? const EdgeInsets.all(clayMenuInset);
  return clayNestedIn(ClaySurfaceDecoration.well(c), panel, pad);
}

/// The floating panel a menu's [rows] stand in, inset equally all round.
Widget clayMenuPanel(
  BuildContext context,
  List<Widget> rows, {
  double? width,
  double? maxHeight,
  Color? fill,
  RawStyleOf? style,
}) {
  final theme = ClayTheme.of(context);
  final c = theme.colors;
  final layered = style;
  Widget body = Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: rows,
  );
  body = width == null
      ? IntrinsicWidth(stepWidth: 8, child: body)
      : SizedBox(width: width, child: body);
  final own = clayMenuDecoration(theme);
  final face = fill == null ? own : own.tinted(c, fill);
  final box = BoxConstraints(
    minWidth: 180,
    maxHeight: maxHeight ?? double.infinity,
  );
  return ClaySurface(
    decoration: layered == null
        ? face
        : clayStyledDecoration(face, theme, layered, RawCorner.large),
    child: ConstrainedBox(
      constraints: layered == null ? box : layered.boxOf(box),
      child: SingleChildScrollView(
        padding:
            layered?.padding(Directionality.of(context)) ??
            const EdgeInsets.all(clayMenuInset),
        child: body,
      ),
    ),
  );
}
