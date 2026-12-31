import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => KeycapApp(home: home),
  toolbar: (children) =>
      KeycapToolbar(semanticLabel: 'Tools', children: children),
  button: (label, onPressed) =>
      KeycapButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const KeycapSearchField(hintText: 'Search'),
    'a slider': KeycapSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': KeycapSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        KeycapSegment(value: 1, label: Text('Day')),
        KeycapSegment(value: 2, label: Text('Week')),
      ],
      selected: const {1},
      onSelectionChanged: (_) {},
    ),
  },
);
