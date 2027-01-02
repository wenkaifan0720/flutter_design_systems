import 'package:windows_95_ui/windows_95_ui.dart';

/// A bar at the bottom of the desktop with a button for each of the [windows].
class TaskBar extends StatelessWidget {
  /// A bar on which the button of the window [active] is down.
  const TaskBar({
    super.key,
    required this.windows,
    required this.active,
    required this.onSelected,
  });

  /// The names of the windows.
  final List<String> windows;

  /// The index of the window in front.
  final int active;

  /// Called with the index of a window when its button is pressed.
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Win95Theme.of(context).colors;
    final px = Win95Grid.of(context).size;
    return Win95Paint(
      painter: (canvas) => canvas
        ..rect(0, 0, canvas.width, canvas.height, colors.face)
        ..rect(0, 1, canvas.width, 1, colors.light),
      child: Padding(
        padding: EdgeInsets.fromLTRB(px(2), px(4), px(2), px(2)),
        child: Row(
          spacing: px(3),
          children: [
            for (final (i, name) in windows.indexed)
              TaskButton(
                name: name,
                isActive: i == active,
                onPressed: () => onSelected(i),
              ),
          ],
        ),
      ),
    );
  }
}

/// The button of a window in a [TaskBar].
class TaskButton extends StatelessWidget {
  /// A button that is down while its window [isActive].
  const TaskButton({
    super.key,
    required this.name,
    required this.isActive,
    required this.onPressed,
  });

  /// The name of the window.
  final String name;

  /// Whether the window is in front.
  final bool isActive;

  /// Called when it is pressed.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final Win95ThemeData(:colors, :textTheme) = Win95Theme.of(context);
    final px = Win95Grid.of(context).size;
    // A finger needs more room than a mouse.
    final (height, top) = Win95Theme.isTouched(context) ? (40, 10) : (22, 4);
    return RawButton(
      selected: isActive,
      onPressed: onPressed,
      builder: (context, states, _) {
        final isDown = isActive || states.contains(WidgetState.pressed);
        final edge = isDown ? Win95Edge.pressed : Win95Edge.button;
        final shift = isDown ? 1 : 0;
        return Win95Paint(
          minSize: (160, height),
          painter: (canvas) {
            final Win95Canvas(width: w, height: h) = canvas;
            if (isActive) canvas.chequer(0, 0, w, h, colors.face, colors.light);
            canvas.edge(edge, colors);
          },
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: px(4 + shift),
              top: px(top + shift),
              end: px(4),
              bottom: px(4),
            ),
            child: Text(
              name,
              style: isActive ? textTheme.title : textTheme.body,
            ),
          ),
        );
      },
    );
  }
}
