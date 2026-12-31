import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core/ui_core.dart' show RawToolbar;
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => GlossApp(home: home),
  toolbar: (children) => RawToolbar(
    child: Row(mainAxisSize: MainAxisSize.min, children: children),
  ),
  button: (label, onPressed) =>
      GlossButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const GlossSearchField(hintText: 'Search'),
    'a slider': GlossSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': GlossSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        GlossSegment(value: 1, label: Text('Day')),
        GlossSegment(value: 2, label: Text('Week')),
      ],
      selected: 1,
      onChanged: (_) {},
    ),
  },
);
