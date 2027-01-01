// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => OneApp(home: home),
    open: (context, builder) => showOneBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showOneActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [for (final row in rows) OneSheetAction(row, onPressed: () {})],
    ),
  );
}
