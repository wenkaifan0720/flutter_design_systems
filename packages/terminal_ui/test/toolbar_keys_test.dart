import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => TermApp(home: home),
  toolbar: (children) => TermToolbar(children: children),
  button: (label, onPressed) =>
      TermButton(label: Text(label), onPressed: onPressed),
  controls: {
    'a search field': const TermTextField(hintText: 'Search'),
    'a slider': TermSlider(
      value: 0.5,
      semanticLabel: 'Size',
      onChanged: (_) {},
    ),
    'segments': TermToggleGroup<String>(
      semanticLabel: 'View',
      options: const ['Day', 'Week'],
      selected: const {'Day'},
      onSelectionChanged: (_) {},
      labelOf: (one) => one,
    ),
  },
);
