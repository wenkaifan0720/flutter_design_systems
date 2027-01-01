// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => SketchApp(home: home),
    open: (context, builder) => showSketchBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showSketchActionSheet<String>(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) SketchSheetAction(label: row, value: row),
      ],
    ),
  );
}
