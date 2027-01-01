import 'package:civic_ui/civic_ui.dart' show civicLoadFonts;
import 'package:stint_civic/fonts.dart';

/// The typefaces of this app, those of its presets too.
Future<void> loadTestFonts() =>
    Future.wait([civicLoadFonts(), siteStyleFonts.loadAll()]);
