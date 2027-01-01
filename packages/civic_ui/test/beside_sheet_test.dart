// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => CivicApp(home: home),
    open: (context, builder) => showCivicBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showCivicActionSheet<String>(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) CivicActionSheetAction(label: row, value: row),
      ],
    ),
  );
}
