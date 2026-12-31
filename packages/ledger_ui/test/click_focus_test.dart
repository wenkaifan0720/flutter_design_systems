import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/click_focus.dart';

import 'support/plain_page.dart';

void main() => testClickHidesFocus(
  app: (home) => WidgetsApp(
    color: const Color(0xFF000000),
    pageRouteBuilder: ledgerPages,
    builder: (context, page) => LedgerHost(currency: 'USD', child: page!),
    home: home,
  ),
  controls: {
    'radios': () => RadioGroup<String>(
      groupValue: 'Pickup',
      onChanged: (_) {},
      child: LedgerFieldset(
        labelText: 'Delivery method',
        children: [
          for (final name in const ['Pickup', 'Courier'])
            LedgerRadio<String>(value: name, label: Text(name)),
        ],
      ),
    ),
    'segments': () => LedgerSegmentedControl<String>(
      options: const ['Week', 'Month'],
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
