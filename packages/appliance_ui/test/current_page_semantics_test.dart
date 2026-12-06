// A pagination's current page and page dots' shown page tell a screen
// reader they are the one chosen and the other pages that they are not, as a
// navigation key's destinations do; the keys back and on say nothing of it.
import 'dart:ui' show Tristate;

import 'package:appliance_ui/appliance_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

Widget _host(TextDirection direction, Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, app) => ApplianceHost(child: app!),
  home: Directionality(
    textDirection: direction,
    child: Center(child: child),
  ),
);

// Whether a key says it is chosen (isTrue), says it is not (isFalse) or says
// nothing of it (none).
Tristate _selected(WidgetTester t, String label) => t
    .getSemantics(find.bySemanticsLabel(label))
    .getSemanticsData()
    .flagsCollection
    .isSelected;

Tristate _chosen(bool chosen) => chosen ? Tristate.isTrue : Tristate.isFalse;

void main() {
  for (final direction in TextDirection.values) {
    for (final page in const [2, 4]) {
      testWidgets('AppliancePagination (${direction.name}): page $page of 5 '
          'reads selected, the other pages not, the steps neither', (t) async {
        t.view.physicalSize = const Size(1440, 900) * 2;
        t.view.devicePixelRatio = 2;
        addTearDown(t.view.reset);
        final semantics = t.ensureSemantics();
        await t.pumpWidget(
          _host(
            direction,
            AppliancePagination(page: page, pageCount: 5, onChanged: (_) {}),
          ),
        );
        final words = RawWidgetsLocalizations.of(
          t.element(find.byType(AppliancePagination)),
        );
        for (var p = 1; p <= 5; p++) {
          expect(
            _selected(t, words.positionLabel(p, 5)),
            _chosen(p == page),
            reason: 'page $p',
          );
        }
        expect(_selected(t, words.previousPageTooltip), Tristate.none);
        expect(_selected(t, words.nextPageTooltip), Tristate.none);
        semantics.dispose();
      });
    }
    for (final index in const [0, 2]) {
      testWidgets('AppliancePageDots (${direction.name}): dot ${index + 1} of '
          '4 reads selected, the others not', (t) async {
        final semantics = t.ensureSemantics();
        await t.pumpWidget(
          _host(
            direction,
            AppliancePageDots(count: 4, index: index, onChanged: (_) {}),
          ),
        );
        final words = RawWidgetsLocalizations.of(
          t.element(find.byType(AppliancePageDots)),
        );
        for (var i = 0; i < 4; i++) {
          expect(
            _selected(t, words.positionLabel(i + 1, 4)),
            _chosen(i == index),
            reason: 'dot ${i + 1}',
          );
        }
        semantics.dispose();
      });
    }
  }
}
