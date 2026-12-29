// Civic's five style presets beside its own: each a style with no colours of its own and its own colours in light and
// dark mode (CivicPreset). They keep to Civic's laws; between them every option within those laws shows. Copy one into
// an app, or dress any palette in its style.
import 'package:civic_ui/civic_ui.dart';

import 'archive.dart';
import 'kiosk.dart';
import 'portal.dart';
import 'preset.dart';
import 'quayside.dart';
import 'wayfinding.dart';

export 'archive.dart';
export 'kiosk.dart';
export 'portal.dart';
export 'preset.dart';
export 'quayside.dart';
export 'wayfinding.dart';

/// Civic's own: its style as it is, in its blue.
const CivicPreset civicOwn = CivicPreset(
  name: "Civic's own",
  description: 'Plain public-service pages: a yellow focus plate, buttons on a solid edge, underlined links and square fields.',
  palette: CivicThemeData.defaultPalette,
  style: _own,
);

CivicThemeData _own(CivicThemeData base) => base;

/// Civic's own and the five presets.
const List<CivicPreset> civicStylePresets = [
  civicOwn,
  quayside,
  archive,
  wayfinding,
  portal,
  kiosk,
];
