// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => SpectrumApp(home: home),
    open: (context, builder) => showSpectrumBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      dialogFrom: null,
      builder: builder,
    ),
    openActions: (context, rows) => showSpectrumActionSheet(
      context: context,
      title: const Text('Move to'),
      dialogFrom: null,
      actions: [
        for (final row in rows) SpectrumSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
