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

/// Whether [states] is pressed.
bool pressedIn(Set<WidgetState> states) => states.contains(WidgetState.pressed);

/// Whether [states] is disabled.
bool disabledIn(Set<WidgetState> states) =>
    states.contains(WidgetState.disabled);
