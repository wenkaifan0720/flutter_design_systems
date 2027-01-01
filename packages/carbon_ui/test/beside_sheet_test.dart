// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => CarbonApp(home: home),
    open: (context, builder) => showCarbonBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showCarbonActionSheet<String>(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) CarbonSheetAction(label: row, value: row),
      ],
    ),
  );
}
