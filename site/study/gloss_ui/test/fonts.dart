import 'package:gloss_ui/gloss_ui.dart' show glossLoadFonts;
import 'package:stint_gloss/fonts.dart';

/// The typefaces of this app, those of its presets too.
Future<void> loadTestFonts() =>
    Future.wait([glossLoadFonts(), siteStyleFonts.loadAll()]);
