// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => KeycapApp(home: home),
    open: (context, builder) => showKeycapBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showKeycapActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) KeycapSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
