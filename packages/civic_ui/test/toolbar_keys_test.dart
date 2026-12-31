import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => CivicApp(home: home),
  toolbar: (children) => CivicToolbar(children: children),
  button: (label, onPressed) =>
      CivicButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const CivicSearchField(labelText: 'Search'),
    'a slider': CivicSlider(value: 0.5, labelText: 'Size', onChanged: (_) {}),
    'segments': CivicSegmentedControl<int>(
      labelText: 'View',
      segments: const [
        CivicSegment(value: 1, label: 'Day'),
        CivicSegment(value: 2, label: 'Week'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
