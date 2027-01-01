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

/// The space between the edge of a menu and its rows.
const double clayMenuInset = ClaySpacing.tight;

/// The corner radius of a menu in [theme].
double clayMenuRadius(ClayThemeData theme) => clayPanelRadius(
  theme.shapeScheme.corners.large,
  height: clayMenuRowHeight(theme),
  inset: clayMenuInset,
);

/// The height of a row in a menu or a command palette in [theme].
double clayMenuRowHeight(ClayThemeData theme) =>
    theme.density.height(ClayMetrics.controlHeight - 4, least: 16);

/// A row of a [ClayMenuList].
@immutable
class ClayMenuEntry<T> {
  /// A row with [label] that stands for [value].
  const ClayMenuEntry({
    required this.value,
    required this.label,
    this.leading,
    this.enabled = true,
    this.checked,
    this.isDestructiveAction = false,
  });

  /// The value that choosing it gives.
  final T value;

  /// The label.
  final Widget label;

  /// An icon before the label.
  final Widget? leading;

  /// Whether it can be chosen.
  final bool enabled;

  /// Whether it is checked; null for a row that is no choice.
  final bool? checked;

  /// Whether it destroys something. Its label is then red.
  final bool isDestructiveAction;
}

/// The panel of an open menu, with its rows. When it opens, it scrolls to the
/// row of [chosen].
class ClayMenuList<T> extends StatefulWidget {
  /// A panel with [entries].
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

  /// Called with the value of the row the user chose.
  final ValueChanged<T> onChosen;

  /// The height of a row.
  final double rowHeight;

  /// The largest height; more rows than fit scroll.
  final double maxHeight;

  /// The chosen value, if [hasChosen] is true.
  final T? chosen;

  /// Whether there is a chosen value, such as in a select. A menu of actions
  /// has none.
  final bool hasChosen;

  /// The style; it overrides [ClayThemeData.menuStyle]. `backgroundColor` is
  /// for the panel.
  ///
  /// Doesn't use `foregroundColor`.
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
    // The menu floats a shade lighter than the clay in dark mode, so it stands
    // off the page it covers without a glow ([clayMenuDecoration]); an app's fill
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
    final isValue = widget.hasChosen && e.value == widget.chosen;
    final isChosen = e.checked ?? isValue;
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
        autofocus: isValue,
        selected: isValue,
        semanticSelected: widget.hasChosen ? isValue : null,
        checked: e.checked,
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
          // the pointer or the keys ([ClayColors.wellAccentText]).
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

/// Draws a check mark.
class ClayCheckPainter extends CustomPainter {
  /// A check mark in [color], drawn as far as [progress], with a line of the
  /// width [stroke].
  ClayCheckPainter(this.color, {this.progress = 1, this.stroke = 2.4});

  /// The colour.
  final Color color;

  /// How much of it is drawn, from 0 to 1.
  final double progress;

  /// The width of its line.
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

/// Draws an arrow that points down when something is closed, and up when it is
/// [open].
class ClayChevronPainter extends CustomPainter {
  /// An arrow in [color], turned as far as [open] says.
  ClayChevronPainter(this.color, this.open);

  /// The colour.
  final Color color;

  /// How far it is turned, from 0 (down) to 1 (up).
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

/// Draws a row of a menu. The menu handles the focus and the presses.
class ClayMenuRow extends StatelessWidget {
  /// A row with [label] in [states].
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

  /// The label.
  final Widget label;

  /// Its states, such as hovered or pressed.
  final Set<WidgetState> states;

  /// An icon before the label.
  final Widget? leading;

  /// A widget at the end, such as a shortcut.
  final Widget? trailing;

  /// Whether it destroys something. Its label is then red.
  final bool isDestructiveAction;

  /// Whether it is the chosen row.
  final bool chosen;

  /// The height; null uses that of the theme.
  final double? height;

  /// The styles of the menu; null uses the default.
  final RawStyleOf? style;

  /// The surface while it is highlighted; null uses that of a menu.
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
    // ([ClayColors.wellAccentText]).
    final words = disabled
        ? c.textDisabled
        : isDestructiveAction
        ? c.dangerText
        : chosen
        ? (show ? c.wellAccentText : c.accentText)
        : c.text;
    final weight = chosen ? FontWeight.w600 : FontWeight.w400;
    return SizedBox(
      height: height ?? clayMenuRowHeight(theme),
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

/// The surface of a menu, or of the list of a field.
ClaySurfaceDecoration clayMenuDecoration(ClayThemeData theme) {
  final c = theme.colors;
  final night = c.brightness == Brightness.dark;
  return ClaySurfaceDecoration.floating(
    c,
    color: night ? Color.lerp(c.clay, c.light, 0.06)! : c.clay,
    radius: clayMenuRadius(theme),
  );
}

/// The surface of a highlighted row in a menu. Its corners fit those of the
/// menu.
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

/// The panel of a menu with its [rows].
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

/// How a list, a menu or a popover closes: in half the time it opens in. As
/// clay isn't see-through it doesn't fade; once it has shrunk it has to go.
RawMotion clayListCloses(BuildContext context) => RawMotion.spring(
  dampingRatio: 1,
  stiffness: 4 * ClayTheme.of(context).motion.panelSpring.stiffness,
);

/// [list], which grows a little from its button or field, on its [side], as far
/// as it is open by [animation].
Widget clayGrownList(
  Animation<double> animation,
  RawPopoverSide side,
  Widget list,
) => AnimatedBuilder(
  animation: animation,
  child: list,
  builder: (context, child) => Transform.scale(
    scale: 0.96 + 0.04 * animation.value.clamp(0.0, 1.0),
    alignment: side == RawPopoverSide.above
        ? AlignmentDirectional.bottomStart
        : AlignmentDirectional.topStart,
    child: child,
  ),
);
