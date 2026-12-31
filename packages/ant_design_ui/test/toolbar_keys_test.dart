import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => AntApp(home: home),
  toolbar: (children) => AntToolbar(children: children),
  button: (label, onPressed) =>
      AntButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const AntSearch(hintText: 'Search'),
    'a slider': AntSlider(value: 0.5, semanticLabel: 'Size', onChanged: (_) {}),
    'segments': AntSegmented<int>(
      semanticLabel: 'View',
      segments: const [
        AntSegment(value: 1, label: 'Day'),
        AntSegment(value: 2, label: 'Week'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
