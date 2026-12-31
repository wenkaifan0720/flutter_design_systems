import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core/ui_core.dart' show RawToolbar;
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => BrutalApp(home: home),
  toolbar: (children) => RawToolbar(
    child: Row(mainAxisSize: MainAxisSize.min, children: children),
  ),
  button: (label, onPressed) =>
      BrutalButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const BrutalSearchField(hintText: 'Search'),
    'a slider': BrutalSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': BrutalSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        BrutalSegment(value: 1, label: Text('Day')),
        BrutalSegment(value: 2, label: Text('Week')),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
