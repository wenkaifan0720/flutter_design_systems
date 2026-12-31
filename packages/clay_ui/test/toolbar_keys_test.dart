import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core/ui_core.dart' show RawToolbar;
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => ClayApp(home: home),
  toolbar: (children) => RawToolbar(
    child: Row(mainAxisSize: MainAxisSize.min, children: children),
  ),
  button: (label, onPressed) =>
      ClayButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const ClaySearchField(hintText: 'Search'),
    'a slider': ClaySlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': ClaySegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        ClaySegment(value: 1, label: Text('Day')),
        ClaySegment(value: 2, label: Text('Week')),
      ],
      selected: 1,
      onChanged: (_) {},
    ),
  },
);
