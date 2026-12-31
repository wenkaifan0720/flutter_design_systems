import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => HyperApp(home: home),
  toolbar: (children) => HyperToolbar(children: children),
  button: (label, onPressed) =>
      HyperButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const HyperSearchField(hintText: 'Search'),
    'a slider': HyperSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': HyperSegmentedButton<int>(
      semanticLabel: 'View',
      segments: const [
        HyperSegment(value: 1, label: 'Day'),
        HyperSegment(value: 2, label: 'Week'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
