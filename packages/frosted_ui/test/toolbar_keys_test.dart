import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core/ui_core.dart' show RawToolbar;
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => FrostedApp(home: home),
  toolbar: (children) => RawToolbar(
    child: Row(mainAxisSize: MainAxisSize.min, children: children),
  ),
  button: (label, onPressed) =>
      FrostedButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const FrostedSearchField(hintText: 'Search'),
    'a slider': FrostedSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': FrostedSegmentedButton<int>(
      label: 'View',
      segments: const [
        FrostedButtonSegment(1, Text('Day')),
        FrostedButtonSegment(2, Text('Week')),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
