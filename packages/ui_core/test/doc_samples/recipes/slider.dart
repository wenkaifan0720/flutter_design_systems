// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class NotesSlider extends StatelessWidget {
  const NotesSlider({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    return RawSlider(
      value: value,
      onChanged: onChanged,
      semanticLabel: label,
      // The thumb's box: 20 along the track, 40 across (the slider's
      // height, and the target a finger hits).
      thumbSize: const Size(20, 40),
      // The rail runs between the thumb's two ends of travel, filled from
      // its start (its right in right to left) up to the value.
      trackBuilder: (context, details) => Center(
        child: Container(
          height: 4,
          margin: EdgeInsets.symmetric(horizontal: details.inset),
          color: const Color(0xFFCBD5E1),
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: details.fraction,
            heightFactor: 1,
            child: ColoredBox(
              color: details.enabled
                  ? const Color(0xFF2563EB)
                  : const Color(0xFF94A3B8),
            ),
          ),
        ),
      ),
      thumbBuilder: (context, details) {
        final states = details.thumbStates;
        return Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: states.contains(WidgetState.disabled)
                ? const Color(0xFF94A3B8)
                : const Color(0xFF2563EB),
            border: states.contains(WidgetState.focused)
                ? Border.all(color: const Color(0xFF0F172A), width: 2)
                : null,
          ),
        );
      },
    );
  }
}
