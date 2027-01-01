import 'package:minimal_ui/minimal_ui.dart' show minimalLoadFonts;
import 'package:stint_minimal/fonts.dart';

/// The typefaces of this app, those of its presets too.
Future<void> loadTestFonts() =>
    Future.wait([minimalLoadFonts(), siteStyleFonts.loadAll()]);
