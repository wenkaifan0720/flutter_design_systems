// Beside an action sheet at the foot of a wide window is the page, not the sheet.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  void show(BuildContext context, Widget extra, List<String> rows) =>
      showAntActionSheet(
        context: context,
        extra: extra,
        dialogFrom: null,
        actions: [for (final row in rows) AntAction(row, onPressed: () {})],
      );

  testBesideSheet(
    app: (home) => AntApp(home: home),
    open: (context, builder) => show(context, builder(context), ['Shop signs']),
    openActions: (context, rows) => show(context, const Text('Move to'), rows),
  );
}
