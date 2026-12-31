// testClickHidesFocus on radio buttons and a button.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/click_focus.dart';

Widget _face(Set<WidgetState> states, String label) => DecoratedBox(
  decoration: BoxDecoration(
    border: Border.all(
      color: Color(
        states.contains(WidgetState.focused) ? 0xFF0000FF : 0xFFCCCCCC,
      ),
      width: 2,
    ),
  ),
  child: SizedBox(width: 160, height: 40, child: Text(label)),
);

void main() => testClickHidesFocus(
  app: (home) => WidgetsApp(
    color: const Color(0xFFFFFFFF),
    textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: home,
  ),
  controls: {
    'radio buttons': () => RadioGroup<String>(
      groupValue: 'Day',
      onChanged: (_) {},
      child: RawRadioGroupTraversal<String>(
        child: Builder(
          builder: (context) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final name in const ['Day', 'Week'])
                RawRadioButton<String>(
                  value: name,
                  groupRegistry: RadioGroup.maybeOf<String>(context),
                  builder: (context, radio, states) => _face(states, name),
                ),
            ],
          ),
        ),
      ),
    ),
    'a button': () => RawButton(
      onPressed: () {},
      builder: (context, states, _) => _face(states, 'Save'),
    ),
  },
);
