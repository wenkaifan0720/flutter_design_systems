# Results

- `rounds.jsonl`: every visit of the measured rounds, raw; `table.md`: the median and the worst (made by `tools/table.mjs`).
- Machine: a Mac with an M-series chip, macOS 27.3, Playwright 1.62.1's WebKit as a phone of 402 by 780 points, the server on the same machine; 29 December 2026, 21:02 to 21:16. The load
  stands in the `text` of every visit.
- The builds of these rounds are trials: the layer was put into the page by the test, not by the package, and the package took its lists from the test. So `ft.mjs` on this
  branch can't repeat them to the letter. Repeat them with `measure.mjs` and the four cases of `build_case.sh`.

## Pictures

All against today's build, frame for frame on one clock, WebKit unless it says otherwise:

| What | Compared | The same |
|---|---|---|
| Stint as a phone, light and dark | 191 pictures each | all |
| Stint as a desktop, light and dark | 161 each | all, once both pages had the same clock |
| Resized; a lost graphics context; a program that can't be linked | 14, 17, 16 | all |
| A program that is never done; a frame that ends in another way | 3 each | all, after the layer had stepped aside |
| All 116 example pages, light and dark, programs said to be late | 833 each | all but 10 and 8, by 1 of 255 in up to 14 pixels; two of those four pages differ from themselves in the same way, the calendar and the wheel picker were not compared with themselves |
| Chromium, layer on | 191 | all but 8 to 10, by one pixel, as today against itself; the layer is off there now |

These were made before the first page's own pass was added and before the layer moved into the package: they have to be made once more. In that run 24,809 draws were left
out in dry passes and none on a page.
