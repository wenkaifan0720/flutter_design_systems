import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => CyberdeckApp(home: home),
  toolbar: (children) => CyberdeckButtonGroup(children: children),
  button: (label, onPressed) =>
      CyberdeckButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const CyberdeckSearchField(hintText: 'Search'),
    'a slider': CyberdeckSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': CyberdeckSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        CyberdeckSegment(value: 1, label: Text('Day')),
        CyberdeckSegment(value: 2, label: Text('Week')),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
