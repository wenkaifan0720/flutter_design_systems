import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => NothingApp(home: home),
  toolbar: (children) => NothingToolbar(children: children),
  button: (label, onPressed) =>
      NothingButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const NothingSearchField(hintText: 'Search'),
    'a slider': NothingSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': NothingSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        NothingSegment(value: 1, label: 'Day'),
        NothingSegment(value: 2, label: 'Week'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
