// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => LacquerApp(home: home),
    open: (context, builder) => showLacquerBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showLacquerActionSheet<String>(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          LacquerSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
