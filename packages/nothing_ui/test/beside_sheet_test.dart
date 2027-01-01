// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => NothingApp(home: home),
    open: (context, builder) => showNothingBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showNothingActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) NothingSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
