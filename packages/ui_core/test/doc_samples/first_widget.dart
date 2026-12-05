// The README's first widget: a button ui_core presses, focuses and
// announces, drawn by its builder.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class SaveButton extends StatelessWidget {
  const SaveButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return RawButton(
      onPressed: onPressed,
      semanticLabel: 'Save',
      builder: (context, states, child) {
        final pressed = states.contains(WidgetState.pressed);
        final focused = states.contains(WidgetState.focused);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: Color(pressed ? 0xFF1D4ED8 : 0xFF2563EB),
            borderRadius: BorderRadius.circular(8),
            border: focused
                ? Border.all(color: const Color(0xFF0F172A), width: 2)
                : null,
          ),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Text('Save', style: TextStyle(color: Color(0xFFFFFFFF))),
          ),
        );
      },
    );
  }
}
