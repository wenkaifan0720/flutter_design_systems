// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

Widget paletteRow(RawNamedPalette palette, Brightness brightness) => Row(
  children: [
    for (final colour in palette.swatchesFor(brightness))
      Padding(
        padding: const EdgeInsetsDirectional.only(end: 4),
        child: SizedBox.square(dimension: 16, child: ColoredBox(color: colour)),
      ),
    const SizedBox(width: 8),
    Text(palette.label),
  ],
);
