import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Scrolls [part] to the middle of the screen, for a press on it. `WidgetTester.ensureVisible` and `scrollUntilVisible` leave it at the top of
/// the page, under the gallery's bar, which takes the press there. Pump after it.
Future<void> bring(WidgetTester t, Finder part) =>
    Scrollable.ensureVisible(t.element(part), alignment: .5);
