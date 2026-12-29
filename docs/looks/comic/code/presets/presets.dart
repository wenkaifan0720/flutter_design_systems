/// Comic's five style presets beside its own print: each a style with no colours of its own and its own colours in
/// light and dark mode ([ComicPreset]). Copy one into an app, or dress any of Comic's palettes in its style.
library;

import 'package:comic_ui/comic_ui.dart';

import 'daily_strip.dart';
import 'manga_screentone.dart';
import 'noir_pulp.dart';
import 'preset.dart';
import 'saturday_adventure.dart';
import 'studio_press.dart';

export 'daily_strip.dart';
export 'manga_screentone.dart';
export 'noir_pulp.dart';
export 'preset.dart';
export 'saturday_adventure.dart';
export 'studio_press.dart';

/// Comic's own print: its style as it is, in Offset.
const ComicPreset comicOwn = ComicPreset(
  name: "Comic's own",
  description: 'The Sunday edition in light mode, the night issue in dark mode: a technical pen, Ben-Day dots and square panels.',
  palette: ComicThemeData.defaultPalette,
  style: _own,
);

ComicThemeData _own(ComicThemeData base) => base;

/// Comic's own print and the five presets.
const List<ComicPreset> comicStylePresets = [
  comicOwn,
  dailyStrip,
  saturdayAdventure,
  studioPress,
  mangaScreentone,
  noirPulp,
];
