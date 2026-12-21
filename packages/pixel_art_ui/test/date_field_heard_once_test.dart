// A date field is heard once: its name, then its date in full. The shorter
// date drawn in the field isn't said again before it.
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

// Each button's name and value, as a screen reader hears them: a node
// merged into its parent is heard there.
Set<String> _heard(WidgetTester tester) {
  final heard = <String>{};
  void walk(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (!node.isMergedIntoParent && data.flagsCollection.isButton) {
      heard.add('${data.label}|${data.value}');
    }
    node.visitChildren((child) {
      walk(child);
      return true;
    });
  }

  walk(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return heard;
}

void main() {
  testWidgets('a date field says its name and its date once', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      PixelApp(
        home: Column(
          children: [
            PixelDateRangePicker(
              labelText: 'Dates',
              value: PixelDateRange(
                start: DateTime(2026, 9, 7),
                end: DateTime(2026, 12, 18),
              ),
              firstDate: DateTime(2026),
              lastDate: DateTime(2027, 12, 31),
              onChanged: (_) {},
            ),
            PixelDatePicker(
              labelText: 'Due',
              value: DateTime(2026, 11, 20),
              firstDate: DateTime(2026),
              lastDate: DateTime(2027, 12, 31),
              onChanged: (_) {},
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(_heard(tester), {
      'Dates|Monday, September 7, 2026 – Friday, December 18, 2026',
      'Due|Friday, November 20, 2026',
    });
    handle.dispose();
  });
}
