// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => StreamlineApp(home: home),
    open: (context, builder) => showStreamlineBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showStreamlineActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) StreamlineSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
