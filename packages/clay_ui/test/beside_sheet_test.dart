// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => ClayApp(home: home),
    open: (context, builder) => showClayBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: 'New task',
      builder: builder,
    ),
    openActions: (context, rows) => showClayActionSheet<String>(
      dialogFrom: null,
      context: context,
      title: 'Move to',
      actions: [
        for (final row in rows) ClaySheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
