// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => ApplianceApp(home: home),
    open: (context, builder) => showApplianceBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showApplianceActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          ApplianceSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
