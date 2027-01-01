// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => HologramApp(home: home),
    open: (context, builder) => showHologramBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showHologramActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          HologramSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
