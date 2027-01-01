// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => HyperApp(home: home),
    open: (context, builder) => showHyperBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showHyperActionSheet(
      context: context,
      dialogFrom: null,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) HyperSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
