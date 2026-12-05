// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A settings row with a switch: the whole row is the switch, as Material's
/// SwitchListTile is, so a tap anywhere on it flips the value.
class NotesSwitchRow extends StatelessWidget {
  const NotesSwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    return RawButton(
      onPressed: change == null ? null : () => change(!value),
      // A switch, not a button: a screen reader hears "Sync, switch, on".
      role: RawButtonRole.toggleSwitch,
      checked: value,
      builder: (context, states, child) {
        final disabled = states.contains(WidgetState.disabled);
        return DecoratedBox(
          decoration: BoxDecoration(
            color: states.contains(WidgetState.hovered)
                ? const Color(0x0A0F172A)
                : null,
            border: states.contains(WidgetState.focused)
                ? Border.all(color: const Color(0xFF2563EB), width: 2)
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: RawControlBox(
              minHeight: 48,
              alignment: AlignmentDirectional.centerStart,
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: disabled
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  _Track(on: value, disabled: disabled),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The switch's visible box: paint only, the row takes the taps.
class _Track extends StatelessWidget {
  const _Track({required this.on, required this.disabled});

  final bool on;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    // The app's motion setting (RawMotionScope) and the reader's: off lands
    // at once, reduced keeps the short slide.
    final off = RawMotionScope.of(context) == RawMotionMode.off;
    return AnimatedContainer(
      duration: off ? Duration.zero : const Duration(milliseconds: 150),
      width: 40,
      height: 24,
      padding: const EdgeInsets.all(2),
      alignment: on
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: disabled
            ? const Color(0xFFE2E8F0)
            : on
            ? const Color(0xFF2563EB)
            : const Color(0xFF94A3B8),
      ),
      child: const SizedBox.square(
        dimension: 20,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFFFFFFF),
          ),
        ),
      ),
    );
  }
}
