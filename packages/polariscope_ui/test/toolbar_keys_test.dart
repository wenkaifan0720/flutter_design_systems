import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => PolariscopeApp(home: home),
  toolbar: (children) => PolariscopeToolbar(children: children),
  button: (label, onPressed) =>
      PolariscopeButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const PolariscopeSearchField(hintText: 'Search'),
    'a slider': PolariscopeSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': PolariscopeSegmentedButton<int>(
      semanticLabel: 'View',
      options: const [
        PolariscopeToggleOption(value: 1, label: 'Day'),
        PolariscopeToggleOption(value: 2, label: 'Week'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
