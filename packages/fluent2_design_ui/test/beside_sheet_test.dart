// Beside a sheet at the foot of a wide window is the page, not the sheet.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testBesideSheet(
    app: (home) => Fluent2App(home: home),
    open: (context, builder) => showFluent2BottomSheet<void>(
      context,
      builder: (context) => Fluent2BottomSheet(
        title: const Text('New task'),
        child: builder(context),
      ),
    ),
    openActions: (context, rows) => showFluent2ActionSheet<String>(
      context,
      dialogFrom: null,
      title: 'Move to',
      actions: [for (final row in rows) Fluent2ActionSheetAction(row, row)],
    ),
  );
}
