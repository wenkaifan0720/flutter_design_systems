// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => GlossApp(home: home),
    open: (context, builder) => showGlossSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showGlossActionSheet<String>(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) GlossSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
