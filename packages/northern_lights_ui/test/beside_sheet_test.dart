// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => AuroraApp(home: home),
    open: (context, builder) => showAuroraBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showAuroraActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) AuroraSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
