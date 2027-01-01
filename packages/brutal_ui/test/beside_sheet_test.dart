// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => BrutalApp(home: home),
    open: (context, builder) => showBrutalSheet<void>(
      context: context,
      dialogFrom: null,
      builder: (context) => BrutalSheet(
        title: const Text('Delivery note'),
        onClose: () => Navigator.pop(context),
        child: builder(context),
      ),
    ),
    openActions: (context, rows) => showBrutalActionSheet<String>(
      context: context,
      title: 'Move to',
      dialogFrom: null,
      actions: [
        for (final row in rows) BrutalSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
