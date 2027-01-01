// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => ComicApp(home: home),
    open: (context, builder) => showComicBottomSheet<void>(
      context,
      dialogFrom: null,
      builder: (context) => ComicBottomSheet(
        title: const Text('New task'),
        child: builder(context),
      ),
    ),
    openActions: (context, rows) => showComicActionSheet<String>(
      context,
      dialogFrom: null,
      title: const Text('Move to'),
      actions: [for (final row in rows) ComicSheetAction(row, value: row)],
    ),
  );
}
