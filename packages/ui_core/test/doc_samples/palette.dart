// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

const brand = Color(0xFF1B3A6B);
const page = Color(0xFFFFFFFF);
const panel = Color(0xFFF2F4F8);

// The ratio is the app's own choice: ui_core has no number of its own.
final words = RawPalette.readableTone(brand, on: [page, panel], ratio: 3);
final button = RawPalette.accentFill(
  brand,
  brightness: Brightness.dark,
  ratio: 3,
);
final foreground = RawPalette.mostReadable(
  [page, const Color(0xFF111111)],
  on: [brand],
);
