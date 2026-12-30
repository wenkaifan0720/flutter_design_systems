# Which choices make the programs

Counted over 178 programs that Stint (112) or one of the 116 example pages use. "Fewer" is how many would go if that one choice made no difference: an estimate from what each
program's text declares, which tells 127 of the 178 apart, so the true figures are rather higher. They can't be added up.

| Choice | Fewer of 178 | Fewer of Stint's 112 | First touches it slows in Stint | Drawn one way instead: how it would look |
|---|---|---|---|---|
| Cuts: 70 programs draw something cut (small outline, large outline, round, circle, unequal corners, rectangle) | 31 | 15 | menu, date, scroll, projects, project, timer | One kind for all means round corners for superellipse ones. Measured on a black box: corner of 20 px 298 px differ, 103 of them by over a tenth; 52 px: 856 / 571; 104 px: 1,745 / 1,390. To be seen where something fills the corner; not where nothing reaches it |
| of these: small against large outlines (Skia takes another way from about 256 px on) | 11 | 9 | menu, date, time scrolled, tasks | Same as above: only a round cut goes the same way at each size |
| Reading what lies under (a step darker by difference: tone.dart, fields.dart) | 18 | 14 | date, a sheet closing, task, timer, status | A plain colour where the ground is one opaque colour (tone.dart does that already where it is told the ground). On glass and pictures it would look different: not measured |
| Gradients with 2, 3, up to 8, 16, 32 stops | 12 | 6 | project, switch, filters | All with nine stops, the new ones on the line between the old: 1 of 255 at most. Not to be seen |
| Length of the blur (Skia has 4 lengths) | 11 | 9 | menu (8 of 9) | A blur that comes and goes by one length only, and ends a little earlier: not measured |
| Boxes between two pixels, and hairlines | 9 | 7 | menu, filters, project, time | On whole pixels: edges move by half a pixel at most: not measured |
| Colour filters | 6 | 4 | a sheet closing, status, task | The colour in the drawing's own paint where it is one picture: not measured |
| Circle and unequal corners | 4 | 1 | scroll | - |

## Done

- **Gradients** have thirteen stops in a browser (`lib/src/stops.dart`), as the light of a touch has had all along. Before and after, on all 116 example pages, light and dark: at most 1 of 255
  different. A colour picker's hues keep more. Stint still asks for five programs with two stops and two with three, and none of the package's own gradients is left that has so few: found
  by nobody yet.
- **The menu's blur** goes through the package's own blur, one program for every length. While a menu opens at most 5 of 255 different, at rest the same; on the example pages at most 2 of 255. On one
  button of Stint three pixels of its edge change by 63 of 255, where nothing of this was touched: the engine cuts that edge anew.

Together 91 programs instead of 94 in Stint's walk on a phone, light.

## Not done, in this order

1. The short gradients that are left (above).
2. Boxes between two pixels set onto whole ones, where nothing one sees moves.
3. A plain colour instead of a difference, wherever the ground is known.
4. Cuts last, and only where nothing reaches the corner. Round cuts for all are out: they can be seen.

A program that is no longer needed is worth more than one that is made ahead.
