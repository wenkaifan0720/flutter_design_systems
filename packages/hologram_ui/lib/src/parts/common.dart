import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/theme.dart';

/// The corner radius of a component: its style's `borderRadius` (the top left
/// corner), else [fallback]. Not exported.
double hologramRadiusOf(RawStyleOf look, double fallback) {
  final r = look.borderRadius;
  if (r == null) return fallback;
  return r.resolve(TextDirection.ltr).topLeft.x;
}

/// The radius of a round end: [half] the height, and at most
/// [HologramThemeData.fullMaxRadius].
double hologramRoundEnd(HologramThemeData theme, [double half = 999]) =>
    math.min(half, theme.fullMaxRadius ?? half);

/// The corner radius of something large, up to [more] larger than [radius].
/// When [radius] is smaller than Hologram's [own], less is added, so that
/// square corners stay square.
double hologramRounder(double radius, double more, {double own = 14}) =>
    radius + more * math.min(1, radius / own);

/// The corner radius of something small, which is [own] when
/// [HologramThemeData.controlRadius] is 10 and changes with it.
double hologramCorner(HologramThemeData theme, double own) =>
    own * theme.controlRadius / 10;

/// The light of something in the frame of another component, as a segment.
/// Where that frame is drawn as brackets ([HologramEffects.outline]) it has no
/// border of its own. Null where the frame is whole.
HologramLight? hologramSetIn(
  HologramThemeData theme,
  HologramSurfaceKind kind,
  Set<WidgetState> states, {
  Color? color,
  HologramEffects? effects,
  required double radius,
}) {
  final own = effects ?? theme.effects;
  final line = own.outline;
  if (line >= 1) return null;
  final light = HologramLight.of(
    kind,
    states,
    colors: theme.colors,
    effects: own,
    radius: radius,
  );
  return light.copyWith(
    light: color,
    edge: light.edge * line,
    bloom: light.bloom * line,
    outline: 1,
  );
}

/// For buttons over something that scrolls: they cover what is behind them
/// ([HologramSurface.raised]).
class RaisedKeys extends InheritedWidget {
  /// The buttons in [child] cover what is behind them.
  const RaisedKeys({super.key, required super.child});

  /// Whether a button at [context] covers what is behind it.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RaisedKeys>() != null;

  @override
  bool updateShouldNotify(RaisedKeys old) => false;
}

/// Builds a component again with its own effects, when its style's [layers]
/// have some that differ from the theme's; else null. Not exported.
Widget? hologramOwnEffects(
  HologramThemeData theme,
  List<RawStyle?> layers,
  WidgetBuilder build,
) {
  final own = RawStyleOf(layers, const {}).effects;
  if (own == null || own == theme.effects) return null;
  return HologramTheme(
    data: theme.copyWith(effects: own),
    child: Builder(builder: build),
  );
}

/// The colour of text: [rest], or fainter while disabled. Not exported.
Color hologramWords(
  HologramThemeData theme,
  Set<WidgetState> states,
  Color rest,
) => states.contains(WidgetState.disabled)
    ? theme.colors.inkFaint.withValues(alpha: theme.isDark ? 0.62 : 0.7)
    : rest;

/// Where a small control in [child] is in its tap target: at the end of a row,
/// or in the middle elsewhere. Not exported.
class HologramControlPlace extends InheritedWidget {
  /// Puts the controls in [child] at [alignment].
  const HologramControlPlace({
    super.key,
    required this.alignment,
    required super.child,
  });

  /// Where the control is in its tap target.
  final AlignmentDirectional alignment;

  /// The alignment above [context]; the middle when there is none.
  static AlignmentDirectional of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<HologramControlPlace>()
          ?.alignment ??
      AlignmentDirectional.center;

  @override
  bool updateShouldNotify(HologramControlPlace oldWidget) =>
      alignment != oldWidget.alignment;
}

/// The mouse cursor: the style's, else a hand while enabled. Not exported.
WidgetStateMouseCursor hologramCursor(List<RawStyle?> layers) =>
    WidgetStateMouseCursor.resolveWith(
      (states) =>
          RawStyle.first(layers, (s) => s.mouseCursor, states) ??
          (states.contains(WidgetState.disabled)
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click),
    );

/// A label with an icon before or after it on one line, centred by the height
/// of its capitals, as in a button, a chip or a menu item.
///
/// {@category Parts}
class HologramLabel extends StatelessWidget {
  /// A [label] after an [icon], in [color].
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

  /// The text.
  final Widget label;

  /// The icon before the text.
  final Widget? icon;

  /// The icon after the text, as the arrow of a select.
  final Widget? trailing;

  /// The colour of the text.
  final Color color;

  /// The colour of the icons; null uses [color].
  final Color? iconColor;

  /// The text style.
  final TextStyle style;

  /// The size of the icons. It grows with the text size of the user, up to
  /// twice.
  final double iconSize;

  /// The distance between the icons and the text.
  final double gap;

  /// The most lines the text can have.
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

/// [size] grown with the text size of the user, up to twice, for an icon beside
/// text. Not exported.
double hologramGlyphSize(BuildContext context, double size) =>
    size *
    (MediaQuery.textScalerOf(context).scale(size) / size).clamp(1.0, 2.0);

/// The line between the rows of a menu. Not exported.
class MenuRule extends StatelessWidget {
  /// A line.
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

/// The rows of a menu, which scroll when they are higher than [maxHeight]. Not
/// exported.
class MenuColumn extends StatelessWidget {
  /// [items], which scroll when they are higher than [maxHeight].
  const MenuColumn({super.key, required this.maxHeight, required this.items});

  /// The greatest height before it scrolls.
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

/// The track of a slider, [width] wide with its ends [inset] in: the unlit line
/// and over it the lit one from [litFrom] to [litTo], as fractions of the
/// length. Both leave a [gap] round the knobs at [knobs], which are [knob]
/// wide. [effects] are the component's own; null uses the theme's.
Widget hologramTrack({
  required double width,
  required double inset,
  required List<double> knobs,
  required double litFrom,
  required double litTo,
  required Set<WidgetState> states,
  required bool rtl,
  Color? color,
  HologramEffects? effects,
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
        effects: effects,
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

/// Tells [builder] whether the pointer is over it, without a change of the
/// cursor. For components whose raw widget doesn't say so. Not exported.
class HologramPointed extends StatefulWidget {
  /// Builds with whether the pointer is over it.
  const HologramPointed({super.key, required this.builder});

  /// Builds the component; `pointed` is true while the pointer is over it.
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

/// The height of a field with one line: the theme's, or more with a large text
/// size. Not exported.
double hologramFieldHeight(BuildContext context, RawStyleOf look) {
  final theme = HologramTheme.of(context);
  final words = theme.textTheme.body;
  return look.minimumSize?.height ??
      math.max(
        theme.density.height(theme.controlHeight),
        (MediaQuery.textScalerOf(context).scale(words.fontSize ?? 15) *
                    (words.height ?? 22 / 15))
                .roundToDouble() +
            18,
      );
}

/// For the contents of a page: [header] with the text of its [title].
Widget hologramHeading(Widget title, Widget header) {
  final name = switch (title) {
    final Text words => words.data ?? words.textSpan?.toPlainText(),
    _ => null,
  };
  return name == null
      ? header
      : RawContentsHeading(label: name, includeSemantics: false, child: header);
}
