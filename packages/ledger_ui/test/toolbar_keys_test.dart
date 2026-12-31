import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/toolbar_keys.dart';

void main() => testToolbarKeys(
  app: (home) => LedgerApp(currency: 'USD', home: home),
  toolbar: (children) => LedgerToolbar(children: children),
  button: (label, onPressed) => LedgerButton(Text(label), onPressed: onPressed),
  controls: {
    'a search field': const LedgerSearchField(hintText: 'Search'),
    'a slider': LedgerSlider(
      value: 0.5,
      label: const Text('Size'),
      onChanged: (_) {},
    ),
    'segments': LedgerSegmentedControl<String>(
      options: const ['Day', 'Week'],
      value: 'Day',
      onChanged: (_) {},
    ),
  },
);
