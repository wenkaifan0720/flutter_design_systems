import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/theme.dart';

/// A part's corner radius from its style layers: the style's
/// `borderRadius` (its top start corner), else [fallback]. Not exported.
double hologramRadiusOf(RawStyleOf look, double fallback) {
  final r = look.borderRadius;
  if (r == null) return fallback;
  return r.resolve(TextDirection.ltr).topLeft.x;
}

/// The words' colour of a quiet part: dim while disabled. Not exported.
Color hologramWords(
  HologramThemeData theme,
  Set<WidgetState> states,
  Color rest,
) => states.contains(WidgetState.disabled)
    ? theme.colors.inkFaint.withValues(alpha: theme.isNight ? 0.62 : 0.7)
    : rest;

/// Where a control under [child] stands its box in its tap target: a row's
/// trailing slot stands it on the row's end edge, the target growing toward
/// the words, where alone it stands in the target's middle. Not exported.
class HologramControlPlace extends InheritedWidget {
  /// Stands the controls under [child] by [alignment].
  const HologramControlPlace({
    super.key,
    required this.alignment,
    required super.child,
  });

  /// Where a control's box stands in its target.
  final AlignmentDirectional alignment;

  /// The place set round [context]; the target's middle when none is.
  static AlignmentDirectional of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<HologramControlPlace>()
          ?.alignment ??
      AlignmentDirectional.center;

  @override
  bool updateShouldNotify(HologramControlPlace oldWidget) =>
      alignment != oldWidget.alignment;
}

/// A pointer over an enabled part shows the hand. Not exported.
WidgetStateMouseCursor hologramCursor(List<RawStyle?> layers) =>
    WidgetStateMouseCursor.resolveWith(
      (states) =>
          RawStyle.first(layers, (s) => s.mouseCursor, states) ??
          (states.contains(WidgetState.disabled)
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click),
    );

/// A control's words and glyph on one line, the words' capitals centred on
/// the box: what a button, a chip, a tab and a menu item hold.
///
/// {@category Parts}
class HologramLabel extends StatelessWidget {
  /// [label] after [icon], in [color].
  const HologramLabel({
    super.key,
    required this.label,
    this.icon,
    this.trailing,
    required this.color,
    this.iconColor,
    required this.style,
    this.iconSize = 18,
    this.gap = 8,
    this.maxLines = 1,
  });

  /// The words.
  final Widget label;

  /// A glyph before the words.
  final Widget? icon;

  /// A glyph after the words (a select's chevron, a menu's shortcut).
  final Widget? trailing;

  /// The words' colour.
  final Color color;

  /// The glyph's colour ([color] when null).
  final Color? iconColor;

  /// The words' style.
  final TextStyle style;

  /// The glyph's size.
  final double iconSize;

  /// The room between glyph and words.
  final double gap;

  /// The most lines the words take.
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final words = DefaultTextStyle(
      style: style.copyWith(color: color),
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      softWrap: maxLines > 1,
      child: RawCapCenter(child: label),
    );
    final lead = icon;
    final tail = trailing;
    if (lead == null && tail == null) return words;
    final scale = MediaQuery.textScalerOf(context).scale(iconSize) / iconSize;
    final size = iconSize * scale.clamp(1.0, 2.0);
    return IconTheme.merge(
      data: IconThemeData(color: iconColor ?? color, size: size),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?lead,
          if (lead != null) SizedBox(width: gap),
          Flexible(child: words),
          if (tail != null) SizedBox(width: gap),
          ?tail,
        ],
      ),
    );
  }
}

/// [size] grown with the reader's text, up to twice: a glyph beside words
/// keeps its proportion to them. Not exported.
double hologramGlyphSize(BuildContext context, double size) =>
    size *
    (MediaQuery.textScalerOf(context).scale(size) / size).clamp(1.0, 2.0);

/// A rule between a menu's rows. Not exported.
class MenuRule extends StatelessWidget {
  /// A rule.
  const MenuRule({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
    child: SizedBox(
      height: 1,
      child: ColoredBox(color: HologramTheme.of(context).colors.rule),
    ),
  );
}

/// A menu's rows in a column that scrolls past [maxHeight]. Not exported.
class MenuColumn extends StatelessWidget {
  /// [items], scrolling past [maxHeight].
  const MenuColumn({super.key, required this.maxHeight, required this.items});

  /// The most it grows before it scrolls.
  final double maxHeight;

  /// The rows.
  final List<Widget> items;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: 168,
      maxWidth: 300,
      maxHeight: maxHeight,
    ),
    child: IntrinsicWidth(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: items,
        ),
      ),
    ),
  );
}

/// A slider's track of light, [width] wide with its ends [inset] in: the
/// unlit line, and over it the lit run from [litFrom] to [litTo] (fractions
/// of the span between the insets). Both part round each knob at [knobs]
/// (fractions too), [gap] clear of its [knob] diameter, so a knob of light
/// never shows the track through it.
Widget hologramTrack({
  required double width,
  required double inset,
  required List<double> knobs,
  required double litFrom,
  required double litTo,
  required Set<WidgetState> states,
  required bool rtl,
  Color? color,
  double knob = 20,
  double gap = 3,
}) {
  const half = 3.0;
  final span = width - 2 * inset < 0 ? 0.0 : width - 2 * inset;
  double at(double f) => inset + span * f;
  final holes = [
    for (final k in knobs) (at(k) - knob / 2 - gap, at(k) + knob / 2 + gap),
  ];
  List<(double, double)> cut(double from, double to) {
    var pieces = [(from, to)];
    for (final (a, b) in holes) {
      pieces = [
        for (final (s, e) in pieces) ...[
          if (a > s) (s, a < e ? a : e),
          if (b < e) (b > s ? b : s, e),
        ],
      ];
    }
    return [
      for (final p in pieces)
        if (p.$2 - p.$1 > 1) p,
    ];
  }

  Widget piece((double, double) p, Set<WidgetState> on) {
    final (s, e) = p;
    return Positioned(
      left: rtl ? width - e : s,
      width: e - s,
      child: HologramSurface(
        kind: HologramSurfaceKind.track,
        states: on,
        color: color,
        radius: half,
        child: const SizedBox(height: 2 * half),
      ),
    );
  }

  return Stack(
    alignment: Alignment.center,
    // Its rounded ends stand past the knobs' ends of travel.
    clipBehavior: Clip.none,
    children: [
      for (final p in cut(inset - half, width - inset + half)) piece(p, states),
      if (span * (litTo - litFrom) > 0.5)
        for (final p in cut(at(litFrom) - half, at(litTo) + half))
          piece(p, {...states, WidgetState.selected}),
    ],
  );
}

/// Tells [builder] whether a pointer rests on what it builds; the parts
/// inside keep their own cursors and pointers. Not exported: for a part
/// whose raw widget has no hovered state of its own, or loses it (Flutter's
/// radio on the web with semantics on, after a click).
class HologramPointed extends StatefulWidget {
  /// Builds with whether a pointer rests on it.
  const HologramPointed({super.key, required this.builder});

  /// Builds the part, lit as hovered while [pointed].
  final Widget Function(BuildContext context, bool pointed) builder;

  @override
  State<HologramPointed> createState() => _HologramPointedState();
}

class _HologramPointedState extends State<HologramPointed> {
  bool _on = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    opaque: false,
    onEnter: (_) => setState(() => _on = true),
    onExit: (_) => setState(() => _on = false),
    child: widget.builder(context, _on),
  );
}
