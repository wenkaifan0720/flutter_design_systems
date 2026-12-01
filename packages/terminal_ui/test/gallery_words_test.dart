// The gallery's pages are the example's, read from its lib.
// ignore_for_file: avoid_relative_lib_imports

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/kit_gallery/demos/actions.dart' show kitActionsDemo;
import '../example/lib/kit_gallery/demos/buttons.dart' show kitButtonsDemo;
import '../example/lib/kit_gallery/demos/charts.dart' show kitChartsDemo;
import '../example/lib/kit_gallery/demos/containers.dart'
    show kitContainersDemo;
import '../example/lib/kit_gallery/demos/deploy.dart' show kitDeployDemo;
import '../example/lib/kit_gallery/demos/fields.dart' show kitFieldsDemo;
import '../example/lib/kit_gallery/demos/foundations.dart'
    show kitFoundationsDemo;
import '../example/lib/kit_gallery/demos/home.dart' show kitHomeDemo;
import '../example/lib/kit_gallery/demos/inputs.dart' show kitInputsDemo;
import '../example/lib/kit_gallery/demos/inventory.dart' show kitInventoryDemo;
import '../example/lib/kit_gallery/demos/lists.dart' show kitListsDemo;
import '../example/lib/kit_gallery/demos/navigation.dart'
    show kitNavigationDemo;
import '../example/lib/kit_gallery/demos/overlays.dart' show kitOverlaysDemo;
import '../example/lib/kit_gallery/demos/overview.dart' show kitOverviewDemo;
import '../example/lib/kit_gallery/demos/pickers.dart' show kitPickersDemo;
import '../example/lib/kit_gallery/demos/primitives.dart'
    show kitPrimitivesDemo;
import '../example/lib/kit_gallery/demos/ranges.dart' show kitRangesDemo;
import '../example/lib/kit_gallery/demos/run_detail.dart' show kitRunDetailDemo;
import '../example/lib/kit_gallery/demos/runs.dart' show kitRunsDemo;
import '../example/lib/kit_gallery/demos/selection.dart' show kitSelectionDemo;
import '../example/lib/kit_gallery/demos/settings.dart' show kitSettingsDemo;
import '../example/lib/kit_gallery/demos/surfaces.dart' show kitSurfacesDemo;
import '../example/lib/kit_gallery/demos/wayfinding.dart'
    show kitWayfindingDemo;
import 'faces.dart';

// Every gallery page's words are words: a widget passed where a string is
// built (`'${destination.label}'` with a `Text` label) shows as
// `Text("runs")` here and as "Widget" in a release build.
final _leak = RegExp(r'\b(Text|RichText|Icon)\(|Instance of ');

const _pages = <String, Widget Function(Brightness)>{
  'actions': kitActionsDemo,
  'buttons': kitButtonsDemo,
  'charts': kitChartsDemo,
  'containers': kitContainersDemo,
  'deploy': kitDeployDemo,
  'fields': kitFieldsDemo,
  'foundations': kitFoundationsDemo,
  'home': kitHomeDemo,
  'inputs': kitInputsDemo,
  'inventory': kitInventoryDemo,
  'lists': kitListsDemo,
  'navigation': kitNavigationDemo,
  'overlays': kitOverlaysDemo,
  'overview': kitOverviewDemo,
  'pickers': kitPickersDemo,
  'primitives': kitPrimitivesDemo,
  'ranges': kitRangesDemo,
  'run_detail': kitRunDetailDemo,
  'runs': kitRunsDemo,
  'selection': kitSelectionDemo,
  'settings': kitSettingsDemo,
  'surfaces': kitSurfacesDemo,
  'wayfinding': kitWayfindingDemo,
};

void main() {
  setUpAll(loadFaces);

  for (final MapEntry(key: name, value: page) in _pages.entries) {
    for (final width in [390.0, 1440.0]) {
      testWidgets('$name at $width shows words, not a widget', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, width < 600 ? 844 : 900);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(page(Brightness.light));
        await tester.pump(const Duration(seconds: 1));
        final shown = [
          for (final p in tester.renderObjectList<RenderParagraph>(
            find.byType(RichText),
          ))
            p.text.toPlainText(),
        ];
        expect(shown, isNotEmpty);
        expect(shown.where(_leak.hasMatch), isEmpty);
      });
    }
  }
}
