import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => SpectrumApp(home: home),
  toolbar: (children) => SpectrumToolbar(children: children),
  button: (label, onPressed) =>
      SpectrumButton(onPressed: onPressed, child: Text(label)),
  controls: {
    'a search field': const SpectrumSearchField(hintText: 'Search'),
    'a slider': SpectrumSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': SpectrumSegmentedControl<int>(
      semanticLabel: 'View',
      segments: const [
        SpectrumSegment(value: 1, label: 'Day'),
        SpectrumSegment(value: 2, label: 'Week'),
      ],
      value: 1,
      onChanged: (_) {},
    ),
  },
);
