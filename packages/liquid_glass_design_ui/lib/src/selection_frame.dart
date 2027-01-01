import 'package:flutter/widgets.dart';

import 'tones.dart';

// As macOS draws it over a grid of cards; the same with more contrast.
const _fill = Tones(
      Color(0x19000000),
      Color(0x19FFFFFF),
      Color(0x19000000),
      Color(0x19FFFFFF),
    ),
    _line = Tones(
      Color(0x43000000),
      Color(0x3FFFFFFF),
      Color(0x43000000),
      Color(0x3FFFFFFF),
    );

/// The frame that a mouse draws round cards to choose them, as on a Mac: a light shade of grey with a thin line round it and square corners.
///
/// Give it to a `RawListSelection` of `ui_core`, which draws it behind the cards, tells which ones it touches and scrolls the page on.
///
/// ```dart
/// RawListSelection<Photo>(
///   values: photos,
///   selected: chosen,
///   multiple: true,
///   grid: true,
///   frameBuilder: (context) => const GlassSelectionFrame(),
///   onChanged: (now) => setState(() => chosen = now),
///   child: GridView.extent(maxCrossAxisExtent: 200, children: cards),
/// )
/// ```
class GlassSelectionFrame extends StatelessWidget {
  /// Creates a frame as large as its place.
  const GlassSelectionFrame({super.key, this.brightness});

  /// Light or dark; null follows the platform.
  final Brightness? brightness;

  @override
  Widget build(BuildContext context) => TonesChange(
    brightness: brightness,
    builder: (context, dark, strong) => DecoratedBox(
      decoration: BoxDecoration(
        color: _fill.at(dark, strong),
        border: Border.all(color: _line.at(dark, strong)),
      ),
    ),
  );
}
