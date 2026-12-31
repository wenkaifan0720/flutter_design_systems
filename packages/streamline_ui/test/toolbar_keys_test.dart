import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => StreamlineApp(home: home),
  toolbar: (children) => StreamlineToolbar(children: children),
  button: (label, onPressed) =>
      StreamlineButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const StreamlineSearchField(hintText: 'Search'),
    'a slider': StreamlineSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': StreamlineSegmentedButton<int>(
      semanticLabel: 'View',
      options: const [
        StreamlineToggleOption(value: 1, label: 'Day'),
        StreamlineToggleOption(value: 2, label: 'Week'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
