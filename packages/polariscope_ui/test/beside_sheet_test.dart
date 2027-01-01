// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => PolariscopeApp(home: home),
    open: (context, builder) => showPolariscopeBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showPolariscopeActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) PolariscopeSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
