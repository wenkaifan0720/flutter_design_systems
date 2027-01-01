// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => StudioApp(home: home),
    open: (context, builder) => showStudioBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: 'New task',
      builder: builder,
    ),
    openActions: (context, rows) => showStudioActionSheet<String>(
      dialogFrom: null,
      context: context,
      title: 'Move to',
      actions: [
        for (final row in rows) StudioSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
