import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => MinimalApp(home: home),
  toolbar: (children) => MinimalToolbar(children: children),
  button: (label, onPressed) =>
      MinimalButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const MinimalSearchField(hintText: 'Search'),
    'a slider': MinimalSlider(
      value: 0.5,
      label: const Text('Size'),
      onChanged: (_) {},
    ),
    'segments': MinimalSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        MinimalButtonSegment(1, Text('Day')),
        MinimalButtonSegment(2, Text('Week')),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
