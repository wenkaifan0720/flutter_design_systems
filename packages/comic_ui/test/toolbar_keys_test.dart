import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core/ui_core.dart' show RawToolbar;
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => ComicApp(home: home),
  toolbar: (children) => RawToolbar(
    child: Row(mainAxisSize: MainAxisSize.min, children: children),
  ),
  button: (label, onPressed) =>
      ComicButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const ComicSearchField(hintText: 'Search'),
    'a slider': ComicSlider(value: 0.5, label: 'Size', onChanged: (_) {}),
    'segments': ComicSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        ComicButtonSegment(1, 'Day'),
        ComicButtonSegment(2, 'Week'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
