// Every gallery page right to left: it lays out with no overflow and no other error. What mirrors is held by the parts'
// own right-to-left tests (rtl_mirror_test.dart); this holds the pages whole, previews and overlays included. A failure
// names the widget that overflowed and where it is built. gallery_text_scale_test.dart has the pages at twice the text.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'gallery_support.dart';
import 'support/tiers.dart';
import 'palette_fixtures.dart';

/// Runs [pump] and expects no error reported while it runs, each error
/// given whole (an overflow's widget and its source line) on failure.
Future<void> _expectClean(Future<void> Function() pump) async {
  final errors = <String>[];
  final previous = FlutterError.onError;
  FlutterError.onError = (details) => errors.add(details.toString());
  try {
    await pump();
  } finally {
    FlutterError.onError = previous;
  }
  expect(errors, isEmpty, reason: errors.join('\n'));
}

void main() {
  setUpAll(loadExpressiveFonts);

  final preset = testThemeIds.first;
  // By day and by night in turn, as a mode changes no layout; the everyday
  // tier reads one page in each (support/tiers).
  for (final (row, page) in galleryPages.indexed) {
    final b = Brightness.values[row % 2];
    testWidgets(
      '${page.id} right to left, ${b.name}',
      tags: sweepUnless(everydayOnce(row, b.index, galleryPages.length, 4)),
      (tester) async {
        await _expectClean(
          () => pumpGalleryPage(
            tester,
            page,
            preset,
            b,
            direction: TextDirection.rtl,
          ),
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
