// testSwitchDrag and testSwitchRowDrag on a switch and a row drawn here.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/switch_drag.dart';

void main() {
  testSwitchDrag(
    app: _app,
    control: (value, onChanged) => RawButton(
      role: RawButtonRole.toggleSwitch,
      checked: value,
      semanticLabel: 'Reminders',
      onPressed: onChanged == null ? null : () => onChanged(!value),
      builder: (context, _, _) => _Track(value: value, onChanged: onChanged),
    ),
  );
  testSwitchRowDrag(
    app: _app,
    row: (value, onChanged) => RawButton(
      role: RawButtonRole.toggleSwitch,
      checked: value,
      onPressed: onChanged == null ? null : () => onChanged(!value),
      builder: (context, _, _) => Row(
        children: [
          const Expanded(child: Text('Reminders')),
          _Track(value: value, onChanged: onChanged),
        ],
      ),
    ),
  );
}

Widget _app(Widget home) => WidgetsApp(
  color: const Color(0xFFFFFFFF),
  textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: home,
);

class _Track extends StatelessWidget {
  const _Track({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => RawSwitchDrag(
    value: value,
    onChanged: onChanged,
    builder: (context, thumb) => ColoredBox(
      color: const Color(0xFFD0D0D0),
      child: SizedBox(
        width: 44,
        height: 24,
        child: AnimatedAlign(
          duration: thumb.isHeld
              ? Duration.zero
              : const Duration(milliseconds: 150),
          alignment: AlignmentDirectional(2 * thumb.position - 1, 0),
          child: const ColoredBox(
            color: Color(0xFF202020),
            child: SizedBox.square(dimension: 24),
          ),
        ),
      ),
    ),
  );
}
