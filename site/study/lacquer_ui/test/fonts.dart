import 'package:lacquer_ui/lacquer_ui.dart' show lacquerLoadFonts;
import 'package:stint_lacquer/fonts.dart';

/// The typefaces of this app, those of its presets too.
Future<void> loadTestFonts() =>
    Future.wait([lacquerLoadFonts(), siteStyleFonts.loadAll()]);
