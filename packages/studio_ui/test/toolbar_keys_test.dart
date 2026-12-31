import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => StudioApp(home: home),
  toolbar: (children) => StudioToolbar(children: children),
  button: (label, onPressed) => StudioButton(Text(label), onPressed: onPressed),
  controls: {
    'a search field': const StudioSearchField(hintText: 'Search'),
    'a slider': StudioFader(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': StudioSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        StudioSegment(value: 1, label: Text('Day')),
        StudioSegment(value: 2, label: Text('Week')),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
