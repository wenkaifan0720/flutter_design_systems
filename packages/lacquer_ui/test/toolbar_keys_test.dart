import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => LacquerApp(home: home),
  toolbar: (children) => LacquerToolbar(children: children),
  button: (label, onPressed) =>
      LacquerButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const LacquerSearchField(hintText: 'Search'),
    'a slider': LacquerSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': LacquerSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        LacquerSegment(value: 1, label: Text('Day')),
        LacquerSegment(value: 2, label: Text('Week')),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
