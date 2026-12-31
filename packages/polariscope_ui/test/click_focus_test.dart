// A click never leaves the focus on a segment. The radio buttons are in focus_tint_test.dart: a shader draws their focus,
// and a test's picture has nothing of it.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => PolariscopeApp(home: home),
  controls: {
    'segments': () => PolariscopeSegmentedButton<String>(
      options: const [
        PolariscopeToggleOption(value: 'Week', label: 'Week'),
        PolariscopeToggleOption(value: 'Month', label: 'Month'),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
