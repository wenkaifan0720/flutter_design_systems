import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => NeumorphicApp(home: home),
  toolbar: (children) => NeumorphicToolbar(children: children),
  button: (label, onPressed) =>
      NeumorphicButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const NeumorphicSearchField(hintText: 'Search'),
    'a slider': NeumorphicSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': NeumorphicSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        NeumorphicButtonSegment(1, label: Text('Day')),
        NeumorphicButtonSegment(2, label: Text('Week')),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
