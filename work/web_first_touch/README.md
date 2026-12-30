This folder is for this branch alone and is never merged: it hands over the work on the first touch in WebKit.

# Liquid Glass in WebKit: the first touch

> **State of d032012855, seen after it was pushed (29 December, 21:25).** As the package's own version the layer does not work yet:
>
> - It loads and takes over the engine's graphics context, but only as the docs' app ends its first frame, an empty one that comes before the page with the glass. The package has asked by then
>   whether the layer is there, was told no, skipped the first page's pass, and later went on with the warm-up of 1.0.1. Seen with `ft.mjs` on case d: the first page stands still as long as
>   without the layer (998 and 1,297 ms against 1,002, at a load of 40), `programsAhead.on` is true, `programsAhead.through` never comes.
> - Three tests are red, all in `test/warm_up_test.dart`: "nothing shows of what is drawn on the page", "on the page one takes the place of the last", "and goes when somebody comes". It is not the layer:
>   since cf8e4c2088 the warm-up's switch gives `ui.Gradient.linear` seven colours without stops where the app is no web build, and dart:ui refuses that. Users don't meet it: only a test has the
>   browser's drawings outside a browser.
>
> The numbers in `results/` are from trial builds in which the test put the layer in before the page, and they hold for those.

## 1. What is slow, and why

A browser compiles a program for the graphics card when something is first drawn with it, and WebKit, which every browser on an iPhone is, keeps the page
still until it is done. Liquid Glass takes about 90 programs in a walk through Stint, a tenth of a second or two for the large ones, and a page has 20 before
it shows anything. So the first page keeps still for .85 s, and a first touch on the tab bar 2.5 s later for .96 s (the median of a Mac's WebKit; a phone is
slower). Liquid Glass 1.0.1 already draws ahead what a first touch needs, one drawing at a time while nobody does anything, but that takes 30 s and each
of its drawings keeps the page still as well. Chromium compiles beside the page and is far less affected.

## 2. What is decided

- A lasting solution, in the package, so that every app has it without doing anything.
- No list of shader texts that has to be recorded, and nothing that has to be made anew for each version of Flutter.
- The glass looks the same, and no effect is turned off on iPhones.
- Apps for phones and desktops don't get larger.

## 3. The layer

`packages/liquid_glass_design_ui/assets/programs_ahead.js` stands between the engine's WebGL calls and the browser. Its head says how it works and what always
holds (a to g). In short: a frame that needs programs asks for all of them before it waits for the first, and an app can have programs made in a *dry
pass*, a drawing nobody sees, of which the layer leaves out every draw whose program isn't there yet. `lib/src/ahead.dart` feeds it:

1. While the first frame waits for the glass shaders, as it does today, the first page's programs are asked for together.
2. After it all others, four at a time, by need; and each is then drawn with once, one a frame, while nobody touches the page: the graphics card makes
   something of a program at its first drawing (12 ms, 50 to 94 for the glass), and that can't be done beside the page.

The package loads the file itself, as an asset that only web builds have (`platforms: [web]` in the pubspec: tried with Flutter 3.47.0 and 3.50.3, a build for
Android, iOS or macOS has neither the file nor its name, and pub takes it without a warning). A page turns it off with `programsAhead = false` before the app starts.

What it relies on. In Flutter's engine: it draws on an OffscreenCanvas with WebGL 2, ends a frame with `transferToImageBitmap`, and gives that canvas a
picture's size to read the picture back. In Skia: it says neither a uniform nor a state twice, and asks whether a program is linked before it uses it. No
name inside either is used, and no version is asked for. It acts in WebKit alone.

It steps aside by itself, for good and with a line in the console, when a frame ends in another way, when a frame has the size of a dry pass, and when a program isn't
done after five seconds. The first and the last were tried by forcing them: the page then looks and works as without the layer. The second was not. What it can't see is whether
the engine keeps something of what a dry pass left out. It does so with soft shadows, which it remembers by their size: no dry pass draws one. A new version
of Flutter could remember more, and only comparing pictures shows that; a job on GitHub that runs `cmp.mjs` with the newest Flutter would tell before users do.

## 4. The four cases

A: 1.0.1. B: the layer alone. C: fewer programs alone. D: both. Trial builds, first visits, WebKit as a phone on a Mac, load 6 to 11, 34 or 35 visits a case, five for each touch:

| ms, median / worst | A | B | C | D |
| --- | --- | --- | --- | --- |
| visits | 35 | 35 | 34 | 34 |
| first picture | 446 / 489 | 471 / 521 | 414 / 486 | 464 / 525 |
| first page | 1337 / 1568 | 1113 / 2676 | 1312 / 1447 | 1109 / 1162 |
| longest standstill before a touch | 854 / 1062 | 350 / 409 | 861 / 984 | 354 / 376 |
| tab bar, touched 0.5 s after the first picture | 1043 / 1094 | 446 / 469 | 1024 / 1064 | 423 / 444 |
| tab bar, touched 2.5 s after the first picture | 1001 / 1090 | 172 / 191 | 1024 / 1050 | 171 / 172 |
| tab bar, touched 5 s after the first picture | 792 / 839 | 74 / 214 | 806 / 833 | 44 / 243 |
| menu, touched 0.5 s after the first picture | 878 / 938 | 354 / 368 | 894 / 1064 | 355 / 378 |
| menu, touched 2.5 s after the first picture | 668 / 671 | 138 / 157 | 478 / 505 | 126 / 127 |
| menu, touched 5 s after the first picture | 361 / 371 | 208 / 228 | 391 / 488 | 75 / 211 |
| all programs there | - | 9541 / 9765 | - | 9624 / 9880 |
| graphics context lost | 0 | 0 | 0 | 0 |

So the layer more than halves the longest standstill and the first picture comes as early as today. Fewer programs alone gain next to nothing on these two touches, and on top of the layer little.
In one visit of B the longest standstill, 409 ms, came at 2.3 s, in the warm-up; the table takes its end for the first page (2,676), which was there after 1,101.

What was found on the way:

- **Each program was waited for again**: one call of the engine's (`bindAttribLocation`) emptied the layer's queue, and nothing was gained on the first page. A test should
  count the queues of the first page: 6 or 7 in Stint, not 36.
- **The first page's programs during its own wait**: asked for with the page's first frame, they made it stand still .5 s. Asked for while it waits for the shaders,
  .35 s. Asked for early but not waited for, it was no better than .5 s.
- **The lost graphics context**: WebKit takes a page's graphics away when a phone has too much to do. Pictures are the same after a loss that is forced on a Mac.
  Whether a phone does it by itself with 4 programs at a time isn't known.
- **How many at a time**: one, two, four and eight were tried. Four gave most of the gain, on a machine under load; to be
  measured again together with the phone's answer.
- **Fewer programs** save little so far: Stint's walk has 91 instead of 94. Gradients of two and three stops are still drawn somewhere, though none of the package's own is
  left; whoever finds where saves about 6 more.

## 5. Build, measure, compare

```bash
cd work/web_first_touch/tools
npm install && PLAYWRIGHT_SKIP_BROWSER_GC=1 npx playwright-core install webkit
./build_case.sh a; ./build_case.sh b; ./build_case.sh d            # Flutter 3.47 on the PATH; c is d with the layer turned off
python3 ../../../site/tool/serve.py --port 9011 --directory "$PWD/served" &
node measure.mjs out.jsonl 5 && node table.mjs out.jsonl           # five rounds, about 13 minutes
URL='http://127.0.0.1:9011/a/?stint=liquid_glass&theme=day' WAIT=2500 STEPS=tasks node ft.mjs   # one visit
```

Every number is a first visit: the scripts change each shader's text, because the browser and the system remember compiled ones, and a second visit is fast in
every case. The load of the machine stands beside each number. One number without it is worth little: at a load of 25 the same build is up to a
third slower, and single visits differ by 100 ms. Compare cases that ran by turns, five visits a point or more, by the median and the worst.

Pictures, with a clock that both sides share:

```bash
URL='http://127.0.0.1:9011/d/?stint=liquid_glass&theme=day' OFF=a OUT=out/walk node cmp.mjs && python3 diff.py out/walk     # Stint, the layer off and on
node every.mjs http://127.0.0.1:9011/a/ http://127.0.0.1:9011/d/ out/pages                                               # all 116 examples of the docs
```

`LATE=3` makes programs come late and paints pink whatever a dry pass left out, so that a pixel of it on the page can't be missed. Two pages whose clocks are a
frame apart differ in a spinner or a line of the timer: compare a build with itself first. `harness_build.sh` and `harness.mjs` tell which programs each drawing of the warm-up takes.

## 6. What is not proven

- **A real iPhone, and a Pixel.** Everything here was measured in the WebKit that Playwright brings, on a Mac. `phone/` has a page for an iPhone; its README says what it
  asks and how to read it. It hasn't run on one yet.
- The package's own version of all this (`ahead.dart`, `ahead_web.dart`) is written after the build that was measured: that one had the layer put in by the test, before the
  page. New in it: loading the file, and taking over a graphics context that is there already.
- Safari in the iOS simulator, two apps on a page, an app in an article (there the warm-up of 1.0.1 runs, as before).

## 7. When it may go out

The longest standstill at least halved; the first picture not later than today; no picture changed, light and dark, phone and desktop; a lost context harmless; and
two reviewers who haven't seen it, with the rules a to g in hand.

## 8. What comes next, in order

1. Measure the package's own version against case A, then compare pictures (`cmp.mjs` light and dark, `every.mjs`, `CASE=lost`, `CASE=resize`, `FAIL=9`).
2. The page on an iPhone, then the example app on one and on a Pixel.
3. The lists in `ahead.dart`. They are numbers of drawings that Stint's walk needed: a stopgap. Let each part name what it draws with, and add a test that
   opens every part and fails when one asks for a program that no drawing makes. Then `warm_extra.dart` goes.
4. Fewer programs: the short gradients (above), then boxes that lie between two pixels, cuts last and only where two ways of cutting draw the same. See `VARIANTS.md`.
5. Two threads: the engine has a build with a drawing thread, which needs two headers from the server. Measure it with and without the layer; `coi.mjs` sends the headers.

What we would not try again: a script in the page (every app would have to add it), a list of the engine's versions (whoever updates Flutter would lose the
gain), a dry pass in a page's own frame (it showed unfinished pages), a round cut for the glass's own corners (of a large box up to 856 pixels differ, most of them by more than a tenth).

## 9. Beside this

Liquid Glass 1.1.0 is being written at the same time: lists, sheets, menus and fields. Keep to `around_*.dart`, `ahead*.dart`, `programs.dart`, `warm_up.dart`,
`lull.dart` and the shaders where you can.
