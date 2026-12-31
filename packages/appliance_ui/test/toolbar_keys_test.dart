import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => ApplianceApp(home: home),
  toolbar: (children) => ApplianceToolbar(children: children),
  button: (label, onPressed) =>
      ApplianceButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const ApplianceSearchField(hintText: 'Search'),
    'a slider': ApplianceSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': ApplianceSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        ApplianceSegment(value: 1, label: Text('Day')),
        ApplianceSegment(value: 2, label: Text('Week')),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
