import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
void main() {
  GlassMenuItem it(String l, {bool? checked, bool closes = true}) => GlassMenuItem(label: l, checked: checked, closeOnActivate: closes, onPressed: () {});
  for (final (name, text, rows, checked) in [('Apple large text', 28 / 17, 0, true), ('large text, nothing checked', 28 / 17, 0, false), ('24 rows, the 9th checked', 1.0, 8, true), ('24 rows, the 4th checked', 1.0, 3, true)]) {
    testWidgets(name, (t) async {
      const size = Size(402, 874); t.view..devicePixelRatio = 1..physicalSize = size; addTearDown(t.view.reset);
      final items = rows == 0 ? [GlassMenuItem.icons([for (final l in ['Copy', 'Share', 'Print']) GlassMenuItem(label: l, icon: const SizedBox.square(dimension: 20), onPressed: () {})]), it('Rename'), it('Move'), const GlassMenuItem.heading('Show'), it('Hidden files', checked: checked, closes: false), it('Endings', checked: false, closes: false), const GlassMenuItem.divider(), it('Delete')] : [for (var i = 0; i < 24; i++) it('Row $i', checked: i == rows)];
      await t.pumpWidget(GlassApp(home: MediaQuery(data: MediaQueryData(size: size, textScaler: TextScaler.linear(text)), child: Align(alignment: Alignment.topCenter, child: Padding(padding: const EdgeInsets.only(top: 62), child: GlassMenu(semanticLabel: 'More', items: items, child: const SizedBox.square(dimension: 44)))))));
      await t.tap(find.byType(GlassMenu)); await t.pumpAndSettle();
      final s = Scrollable.of(find.byType(GlassRows).evaluate().first).position; final box = t.getRect(find.ancestor(of: find.byType(GlassRows), matching: find.byType(Scrollable)).first);
      String at(String l) => find.text(l).evaluate().isEmpty ? '-' : (t.getCenter(find.text(l)).dy - box.top).toStringAsFixed(0);
      debugPrintSynchronously('SAY $name | room ${s.viewportDimension.round()} of ${(s.viewportDimension + s.maxScrollExtent).round()} | opened ${s.pixels.round()} down | ${rows == 0 ? 'Copy ${at('Copy')}, Hidden files ${at('Hidden files')}' : 'Row 0 ${at('Row 0')}, chosen ${at('Row $rows')}'}');
    });
  }
}
