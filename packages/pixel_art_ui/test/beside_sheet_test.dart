// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => PixelApp(home: home),
    open: (context, builder) => showPixelBottomSheet<void>(
      dialogFrom: null,
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showPixelActionSheet(
      dialogFrom: null,
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) PixelSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
