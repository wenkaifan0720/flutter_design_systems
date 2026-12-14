import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../material/relief.dart';
import '../theme/theme.dart';

/// The ground under a part: the body of the part it rests on, or the stage.
Color groundOf(BuildContext context) =>
    Relief.maybeOf(context) ?? PolariscopeTheme.of(context).colors.stage;

/// [child] as a label on relieved plastic: a [Text] with plain words gets
/// the halo; any other widget is shown in [style].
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
    );
  }
  return DefaultTextStyle.merge(
    style: style,
    maxLines: maxLines,
    textAlign: textAlign,
    child: child,
  );
}

/// A horizontal gap.
class Gap extends StatelessWidget {
  /// A gap [size] wide (or tall in a column).
  const Gap(this.size, {super.key});

  /// The gap.
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size);
}

/// Whether [states] shows keyboard focus.
bool focusedIn(Set<WidgetState> states) => states.contains(WidgetState.focused);

/// Whether a mouse rests on the control, as [states] report it.
bool hoveredIn(Set<WidgetState> states) => states.contains(WidgetState.hovered);

/// Whether [states] is pressed.
bool pressedIn(Set<WidgetState> states) => states.contains(WidgetState.pressed);

/// Whether [states] is disabled.
bool disabledIn(Set<WidgetState> states) =>
    states.contains(WidgetState.disabled);

/// Whether keyboard focus is inside a group (a segmented control, a tab
/// bar): the group shows focus as a whole while one of its items has it.
class FocusWithin extends StatefulWidget {
  /// Tells [builder] whether keyboard focus is inside what it builds.
  const FocusWithin({super.key, required this.builder, this.typing = false});

  /// Builds the child; `focused` is true while keyboard focus is
  /// inside it and the keyboard is in use, or while any focus is inside a
  /// field typed into ([typing]).
  final Widget Function(BuildContext context, bool focused) builder;

  /// Whether it holds a field typed into: its focus shows however it came.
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

/// The width a row of [labels] needs, each in [style], plus [extra] a label.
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

/// Calls [then] after this frame, when [state] is still mounted and
/// [changed] says something moved on (a part tracking which item has focus).
void afterFrame(State state, bool Function() changed, VoidCallback then) {
  SchedulerBinding.instance.addPostFrameCallback((_) {
    if (state.mounted && changed()) then();
  });
}
