// testTooltip on Flutter's own RawTooltip with ui_core's parts round it: a
// design system that adds nothing passes.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/tooltip.dart';

Widget _tooltip(Widget words, Widget child, {String? message}) =>
    RawTooltipSemantics(
      // Clear of the mouse, as a design system's is: one that lies under it
      // comes again as it goes.
      child: RawTooltipPlacement(
        builder: (context, positionDelegate) => RawTooltip(
          semanticsTooltip: message,
          positionDelegate: positionDelegate,
          // With only its message it has nothing to press.
          ignorePointer: message != null,
          tooltipBuilder: (context, animation) =>
              ExcludeSemantics(child: words),
          child: RawTooltipFocusTrigger(child: child),
        ),
      ),
    );

// An icon button that shows its name by itself, unless a tooltip round it does.
class _IconButton extends StatelessWidget {
  const _IconButton(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    final button = RawButton(
      semanticLabel: name,
      onPressed: () {},
      builder: (context, states, _) => const SizedBox.square(dimension: 48),
    );
    return RawTooltipSemantics.isRound(context)
        ? button
        : _tooltip(Text(name), button, message: name);
  }
}

void main() {
  testTooltip(
    app: (home) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      pageRouteBuilder: <T>(settings, builder) =>
          PageRouteBuilder<T>(pageBuilder: (context, _, _) => builder(context)),
      home: home,
    ),
    tooltip: (message, child) =>
        _tooltip(Text(message), child, message: message),
    richTooltip: (words, child) => _tooltip(Text(words), child),
    iconButton: _IconButton.new,
    iconButtonShowsName: true,
  );
}
