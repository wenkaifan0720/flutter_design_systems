import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/relief.dart';
import '../theme/theme.dart';

/// The colour below a component: that of the component it is on, or that of the
/// page.
Color groundOf(BuildContext context) =>
    Relief.maybeOf(context) ?? PolariscopeTheme.of(context).colors.stage;

/// [child] in [style], with clear plastic around its letters when it is a plain
/// [Text].
Widget relieved(
  Widget child,
  TextStyle style, {
  int? maxLines,
  TextAlign? textAlign,
}) {
  if (child is Text && child.data != null && child.textSpan == null) {
    return ReliefText(
      child.data!,
      style: style.merge(child.style),
      maxLines: child.maxLines ?? maxLines,
      textAlign: child.textAlign ?? textAlign,
      overflow:
          child.overflow ?? (maxLines != null ? TextOverflow.ellipsis : null),
      softWrap: child.softWrap,
      semanticsLabel: child.semanticsLabel,
    );
  }
  return DefaultTextStyle.merge(
    style: style,
    maxLines: maxLines,
    textAlign: textAlign,
    child: child,
  );
}

/// The height of a component at the normal text size: its style's
/// `minimumSize`, else [base] at the theme's density.
double heightOf(BuildContext context, RawStyleOf look, double base) =>
    look.minimumSize?.height ??
    PolariscopeTheme.of(context).density.height(base, least: 24);

/// The space above and below the text of a field with one line.
double fieldRoom(PolariscopeDensity density) =>
    math.max(0, 12 - (46 - density.height(46, least: 24)) / 2);

/// The height of a field with one line. It grows with the user's text size.
double oneLineField(
  BuildContext context, [
  RawStyleOf look = const RawStyleOf([], {}),
]) {
  final theme = PolariscopeTheme.of(context);
  final body = theme.textTheme.body;
  return math.max(
    heightOf(context, look, 46),
    MediaQuery.textScalerOf(context).scale(body.fontSize ?? 15) *
            (body.height ?? 22 / 15) +
        2 * fieldRoom(theme.density),
  );
}

/// The mouse cursor from the style [layers]; null, for the platform's, when
/// none gives one.
WidgetStateMouseCursor? cursorOf(List<RawStyle?> layers) =>
    layers.every((layer) => layer?.mouseCursor == null)
    ? null
    : WidgetStateMouseCursor.resolveWith(
        (states) =>
            RawStyleOf(layers, states).mouseCursor ??
            WidgetStateMouseCursor.clickable.resolve(states),
      );

/// The arrow of a field that opens a list. It turns [up] while the list is
/// open.
class ListArrow extends StatelessWidget {
  /// An arrow with the icon [glyph].
  const ListArrow(
    this.glyph, {
    super.key,
    required this.up,
    required this.enabled,
  });

  /// The icon.
  final RawGlyph glyph;

  /// Whether the list is open.
  final bool up;

  /// Whether it can be used.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return IconTheme.merge(
      data: IconThemeData(
        color: enabled ? theme.colors.inkSoft : theme.colors.annealedInk,
        size: 20,
      ),
      child: AnimatedRotation(
        turns: up ? .5 : 0,
        duration: rawReduceMotionOf(context)
            ? Duration.zero
            : theme.motion.release,
        curve: Curves.easeOutCubic,
        child: theme.glyphs.build(context, glyph),
      ),
    );
  }
}

/// A space between two widgets.
class Gap extends StatelessWidget {
  /// A space of [size].
  const Gap(this.size, {super.key});

  /// The size of the space, in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size);
}

/// Whether [states] has the keyboard focus.
bool focusedIn(Set<WidgetState> states) => states.contains(WidgetState.focused);

/// Whether [states] is hovered.
bool hoveredIn(Set<WidgetState> states) => states.contains(WidgetState.hovered);

/// Whether [states] is pressed.
bool pressedIn(Set<WidgetState> states) => states.contains(WidgetState.pressed);

/// Whether [states] is disabled.
bool disabledIn(Set<WidgetState> states) =>
    states.contains(WidgetState.disabled);

/// Tells a group, such as a tab bar, whether one of its items has the keyboard
/// focus.
class FocusWithin extends StatefulWidget {
  /// Builds [builder].
  const FocusWithin({super.key, required this.builder, this.typing = false});

  /// Builds the group. `focused` is true while one of its items has the focus
  /// of the keyboard, or any focus with [typing].
  final Widget Function(BuildContext context, bool focused) builder;

  /// Whether text is typed into it. Its focus then always shows.
  final bool typing;

  @override
  State<FocusWithin> createState() => _FocusWithinState();
}

class _FocusWithinState extends State<FocusWithin> {
  bool _has = false;
  bool _keys =
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_mode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_mode);
    super.dispose();
  }

  void _mode(FocusHighlightMode mode) {
    final keys = mode == FocusHighlightMode.traditional;
    if (keys != _keys) setState(() => _keys = keys);
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (has) => setState(() => _has = has),
    child: widget.builder(context, _has && (_keys || widget.typing)),
  );
}

/// The width that the longest of [labels] needs in [style], and [extra].
double widestLabel(
  BuildContext context,
  Iterable<String> labels,
  TextStyle style,
  double extra,
) {
  final scaler = MediaQuery.textScalerOf(context);
  var w = 0.0;
  for (final l in labels) {
    final p = TextPainter(
      text: TextSpan(text: l, style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    w = math.max(w, p.width);
    p.dispose();
  }
  return w + extra;
}

/// Calls [then] after this frame if [state] is still there and [changed] is
/// true.
void afterFrame(State state, bool Function() changed, VoidCallback then) {
  SchedulerBinding.instance.addPostFrameCallback((_) {
    if (state.mounted && changed()) then();
  });
}
