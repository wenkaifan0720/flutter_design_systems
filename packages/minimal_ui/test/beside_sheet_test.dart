// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => MinimalApp(home: home),
    open: (context, builder) => showMinimalBottomSheet<void>(
      context,
      dialogFrom: null,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showMinimalActionSheet(
      context,
      dialogFrom: null,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          MinimalActionSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
