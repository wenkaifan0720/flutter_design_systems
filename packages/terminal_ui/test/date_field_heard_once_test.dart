// A date field is heard once: its name, then its date. The date drawn in
// the field isn't said again before it, on one line or folded onto two.
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support/plain_page.dart';

// An app in [locale], with ui_core's words and Flutter's for it.
Widget _host(Widget child, {Locale locale = const Locale('en')}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: termPages,
  locale: locale,
  supportedLocales: const [Locale('en'), Locale('ar')],
  localizationsDelegates: const [...RawWidgetsLocalizations.delegates],
  home: TermTheme(
    data: TermThemeData.dark(),
    child: Directionality(
      textDirection: locale.languageCode == 'ar'
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Center(child: SizedBox(width: 360, child: child)),
    ),
  ),
);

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
  for (final width in [800.0, 200.0]) {
    testWidgets('a date field says its name and its date once at $width', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          Center(
            child: SizedBox(
              width: width,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TermDateRangePicker(
                    labelText: 'Dates',
                    value: RawDateRange(
                      DateTime(2026, 9, 7),
                      DateTime(2026, 12, 18),
                    ),
                    firstDate: DateTime(2026),
                    lastDate: DateTime(2027, 12, 31),
                    onChanged: (_) {},
                  ),
                  TermDatePicker(
                    labelText: 'Due',
                    value: DateTime(2026, 11, 20),
                    firstDate: DateTime(2026),
                    lastDate: DateTime(2027, 12, 31),
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_heard(tester), {
        'Dates|2026-09-07 → 2026-12-18',
        'Due|2026-11-20',
      });
      handle.dispose();
    });
  }
}
