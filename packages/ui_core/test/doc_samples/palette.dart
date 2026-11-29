// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

const brand = Color(0xFF1B3A6B);
const page = Color(0xFFFFFFFF);
const panel = Color(0xFFF2F4F8);
final words = RawPalette.readableTone(brand, on: [page, panel]);
final button = RawPalette.accentFill(brand, brightness: Brightness.dark);
