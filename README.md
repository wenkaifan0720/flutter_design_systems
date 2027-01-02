# flutter_design_systems

**[Demo site](https://wenkaifan0720.github.io/flutter_design_systems/docs/)**: every component in every design system side by side, with Flutter's Material and Cupertino for comparison, and [Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/), one app built in each of them.

Design systems for Flutter, one package each, all built on one shared foundation, `ui_core`. Every one of them
works under a `MaterialApp`, a `CupertinoApp` or a `WidgetsApp`, at phone and desktop sizes, in light and dark mode.

## The design systems

### General

For apps that follow an established design language.

| Design system | Package | What it is |
| --- | --- | --- |
| Adobe Spectrum | [`spectrum_ui`](packages/spectrum_ui) | A design system for Flutter based on Adobe's Spectrum 2: a grey frame round white panels, black headings and rounded buttons. Not affiliated with or endorsed by Adobe. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum/) · [pub.dev](https://pub.dev/packages/spectrum_ui) |
| Ant Design | [`ant_design_ui`](packages/ant_design_ui) | A design system for Flutter based on Ant Design: white cards on pale grey, thin lines, small text and one blue. Not affiliated with or endorsed by Ant Group. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant/) · [pub.dev](https://pub.dev/packages/ant_design_ui) |
| Fluent | [`fluent2_design_ui`](packages/fluent2_design_ui) | A design system for Flutter based on Microsoft's Fluent 2: white cards on soft grey, small quiet controls and one blue. Not affiliated with or endorsed by Microsoft. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2/) · [pub.dev](https://pub.dev/packages/fluent2_design_ui) |
| Frosted Glass | [`frosted_ui`](packages/frosted_ui) | A glassmorphic design system for Flutter: panels of frosted glass with bright edges over a softly coloured background, and one solid button. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted/) · [pub.dev](https://pub.dev/packages/frosted_ui) |
| HyperOS | [`hyper_design_ui`](packages/hyper_design_ui) | A design system for Flutter based on HyperOS 4: white groups on pale grey, one blue, and large titles that shrink into the bar. Not affiliated with or endorsed by Xiaomi. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper/) · [pub.dev](https://pub.dev/packages/hyper_design_ui) |
| IBM Carbon | [`carbon_ui`](packages/carbon_ui) | A design system for Flutter based on IBM's Carbon: square grey surfaces, thin lines, IBM Plex, and blue buttons and links. Not affiliated with or endorsed by IBM. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon/) · [pub.dev](https://pub.dev/packages/carbon_ui) |
| Liquid Glass | [`liquid_glass_design_ui`](packages/liquid_glass_design_ui) | A design system for Flutter in the style of Apple's Liquid Glass: controls of glass that bend and blur the page under them. Not affiliated with or endorsed by Apple. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass/) · [pub.dev](https://pub.dev/packages/liquid_glass_design_ui) |
| Material 3 Expressive | [`material_expressive_ui`](packages/material_expressive_ui) | A design system for Flutter based on Google's Material 3 Expressive: large shapes, heavy text and buttons that change shape when pressed. Not affiliated with or endorsed by Google. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive/) · [pub.dev](https://pub.dev/packages/material_expressive_ui) |
| Minimal | [`minimal_ui`](packages/minimal_ui) | A quiet design system for Flutter in the style of shadcn/ui: neutral greys, thin lines in place of boxes, small text and one accent colour. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal/) · [pub.dev](https://pub.dev/packages/minimal_ui) |
| Nothing OS | [`nothing_ui`](packages/nothing_ui) | A design system for Flutter based on Nothing OS 5: black, white and grey, round buttons and numbers made of dots. Not affiliated with or endorsed by Nothing Technology. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing/) · [pub.dev](https://pub.dev/packages/nothing_ui) |
| One UI | [`one_design_ui`](packages/one_design_ui) | A design system for Flutter based on One UI 9, made for one hand: large titles above, white groups within reach of the thumb. Not affiliated with or endorsed by Samsung. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui/) · [pub.dev](https://pub.dev/packages/one_design_ui) |
| WeUI | [`we_design_ui`](packages/we_design_ui) | A design system for Flutter based on WeUI, that of WeChat's mini programs: white rows on pale grey and one green button. Not affiliated with or endorsed by Tencent. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui/) · [pub.dev](https://pub.dev/packages/we_design_ui) |

### Distinctive

For apps that want to stand out.

| Design system | Package | What it is |
| --- | --- | --- |
| Appliance | [`appliance_ui`](packages/appliance_ui) | A design system for Flutter that looks like a household appliance: warm plastic, buttons that go down, small lamps and displays behind glass. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance/) · [pub.dev](https://pub.dev/packages/appliance_ui) |
| Art Deco | [`lacquer_ui`](packages/lacquer_ui) | An Art Deco design system for Flutter: black lacquer, thin brass lines, stepped corners and letters like those over a grand hotel. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer/) · [pub.dev](https://pub.dev/packages/lacquer_ui) |
| Brutalism | [`brutal_ui`](packages/brutal_ui) | A neo-brutalist design system for Flutter: heavy black lines, square corners, large bold text and a hard shadow under what can be pressed. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/brutal/) · [pub.dev](https://pub.dev/packages/brutal_ui) |
| Civic | [`civic_ui`](packages/civic_ui) | A design system for Flutter in the style of public services: one thing on a page, large text, a yellow focus and errors in full words. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/) · [pub.dev](https://pub.dev/packages/civic_ui) |
| Claymorphism | [`clay_ui`](packages/clay_ui) | A claymorphic design system for Flutter: soft, round controls that look like clay on a pale background, with one accent colour. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay/) · [pub.dev](https://pub.dev/packages/clay_ui) |
| Gloss | [`gloss_ui`](packages/gloss_ui) | A skeuomorphic design system for Flutter: glossy buttons, recessed panels, and bars that look like glass tubes filled with colour. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss/) · [pub.dev](https://pub.dev/packages/gloss_ui) |
| Ledger | [`ledger_ui`](packages/ledger_ui) | A design system for Flutter that looks like an account book: warm paper, thin lines in place of boxes, serif headings and amounts in columns. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger/) · [pub.dev](https://pub.dev/packages/ledger_ui) |
| Neumorphism | [`neumorphism_ui`](packages/neumorphism_ui) | A soft design system for Flutter: every component has the colour of the page and stands out by light and shadow alone, with one accent colour. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism/) · [pub.dev](https://pub.dev/packages/neumorphism_ui) |
| Northern Lights | [`northern_lights_ui`](packages/northern_lights_ui) | A design system for Flutter in neutral greys with coloured light at the edges, which follows the pointer and shows what is chosen or running. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights/) · [pub.dev](https://pub.dev/packages/northern_lights_ui) |

### Themed

For apps with a creative or fun theme.

| Design system | Package | What it is |
| --- | --- | --- |
| Comic | [`comic_ui`](packages/comic_ui) | A design system for Flutter drawn as a printed comic: panels in black outlines, hand lettering, speech balloons and dots for shade. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/comic/) · [pub.dev](https://pub.dev/packages/comic_ui) |
| Cyberpunk | [`cyberdeck_ui`](packages/cyberdeck_ui) | A cyberpunk design system for Flutter: flat boxes with their corners cut off, thin cyan lines, narrow capitals and one block of yellow. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck/) · [pub.dev](https://pub.dev/packages/cyberdeck_ui) |
| Hologram | [`hologram_ui`](packages/hologram_ui) | A design system for Flutter drawn as light in a dark room: glowing panes with bright edges, fine scan lines and sharp text, all in one colour. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram/) · [pub.dev](https://pub.dev/packages/hologram_ui) |
| Keycap | [`keycap_ui`](packages/keycap_ui) | A design system for Flutter that looks like a mechanical keyboard: keys that go down when pressed, in a case with recesses for lists and fields. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap/) · [pub.dev](https://pub.dev/packages/keycap_ui) |
| Mac OS 9 | [`mac_os_9_ui`](packages/mac_os_9_ui) | A design system for Flutter in the style of Mac OS 8 and 9: warm grey windows, rounded buttons and letters made of pixels. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9/) · [pub.dev](https://pub.dev/packages/mac_os_9_ui) |
| Mac OS X | [`mac_os_x_ui`](packages/mac_os_x_ui) | A design system for Flutter in the style of early Mac OS X: blue gel, fine stripes and soft shadows, sharp on every screen. [pub.dev](https://pub.dev/packages/mac_os_x_ui) |
| Pixel | [`pixel_art_ui`](packages/pixel_art_ui) | A pixel art design system for Flutter: every line, corner, letter and icon on one coarse grid, with hard edges and no blur on any screen. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art/) · [pub.dev](https://pub.dev/packages/pixel_art_ui) |
| Polariscope | [`polariscope_ui`](packages/polariscope_ui) | A design system for Flutter that looks like clear plastic with bands of rainbow colour in it, which bend and grow when it is pressed. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope/) · [pub.dev](https://pub.dev/packages/polariscope_ui) |
| Retro Desktop | [`retro_desktop_ui`](packages/retro_desktop_ui) | A design system for Flutter that looks like a desktop of the late 1990s: grey windows, striped title bars, thin bevels and a pixel typeface. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop/) · [pub.dev](https://pub.dev/packages/retro_desktop_ui) |
| Sketch | [`sketch_ui`](packages/sketch_ui) | A hand-drawn design system for Flutter: every line, circle and icon in pencil on calm paper, with hand lettering for titles and buttons. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch/) · [pub.dev](https://pub.dev/packages/sketch_ui) |
| Streamline | [`streamline_ui`](packages/streamline_ui) | A design system for Flutter like a machine of the 1930s: cream enamel, polished chrome, heavy buttons that go down and one warm lamp. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline/) · [pub.dev](https://pub.dev/packages/streamline_ui) |
| Studio | [`studio_ui`](packages/studio_ui) | A design system for Flutter that looks like recording gear: brushed metal, lit buttons, faders, knobs, level meters and numbers behind glass. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio/) · [pub.dev](https://pub.dev/packages/studio_ui) |
| Terminal | [`terminal_ui`](packages/terminal_ui) | A design system for Flutter that looks like a program in a terminal: one typeface on a grid, frames drawn with lines and buttons in brackets. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/) · [pub.dev](https://pub.dev/packages/terminal_ui) |
| Windows 95 | [`windows_95_ui`](packages/windows_95_ui) | A design system for Flutter in the style of Windows 95 and 98: grey windows, edges one pixel wide and letters made of pixels. Not made by or connected with Microsoft. [Docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95/) · [pub.dev](https://pub.dev/packages/windows_95_ui) |
| Windows XP | [`windows_xp_ui`](packages/windows_xp_ui) | A design system for Flutter in the style of Windows XP: blue and green, soft light on every button and small pixel letters. [pub.dev](https://pub.dev/packages/windows_xp_ui) |

36 design systems are built on `ui_core`. The [demo site](https://wenkaifan0720.github.io/flutter_design_systems/docs/) shows each one's components side by side, with the Dart code
behind them, and runs [Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/), a team planner, in every one. Windows XP and Mac OS X
are first versions: their pages and skills follow.

Every design system carries a skill that tells a coding agent which component to use and what makes a screen look right:
`dart run skills@ get --skill frosted-ui-screens` puts Frosted Glass's in your app, and each package's README names its
own.

Ant Design, Fluent, IBM Carbon, Liquid Glass, Material 3 Expressive and WeUI are independent Flutter implementations,
not affiliated with or endorsed by Ant Group, Microsoft, IBM, Apple, Google or Tencent. Adobe Spectrum, HyperOS,
Nothing OS and One UI are independent designs based on Spectrum 2, HyperOS 4, Nothing OS 5 and One UI 9, not affiliated
with or endorsed by Adobe, Xiaomi, Nothing Technology or Samsung.

## For design-system authors

Most apps add one of the packages above, which brings `ui_core` with it. To build a design system of your own:

| Package | What it is |
| --- | --- |
| [`ui_core`](packages/ui_core) | Headless behaviours for Flutter design systems: the state, keyboard, focus and semantics of controls, routes and overlays, with every pixel left to the design system. [pub.dev](https://pub.dev/packages/ui_core) |
| [`ui_core_test`](packages/ui_core_test) | Checks for Flutter design systems on ui_core of what is wrong in any design: roles, radio groups, field names, tap targets, cursors, labels, contrast, clipped text, cut shadows. [pub.dev](https://pub.dev/packages/ui_core_test) |

```yaml
dependencies:
  ui_core: ^3.29.0
```

`ui_core`'s README shows a button of your own, the behaviours, and who disposes what. The
[ui_core_design_system skill](skills/ui_core_design_system) builds an app's own design on `ui_core` with an AI coding
agent.

## Feedback

A name stays until the next whole number of its package's version: most packages are at version 5, the newest at 1.
If a component is missing, a name reads wrong or a control looks off at some size, open an issue and say which package,
which component and the screen size.

## How the packages are made

Every package is written and released here. A pull request is reviewed and merged in this repository
([CONTRIBUTING.md](CONTRIBUTING.md)), and goes out in its package's next release.

Release policy: a public API is deprecated before it is removed (with its replacement and fix data for `dart fix`),
removals are batched into planned major versions, a large change goes out first as a `-dev` pre-release, and a patch
only fixes. [RELEASING.md](RELEASING.md) has the details.

## Working here

The repository is one pub workspace: `flutter pub get` at the root resolves every package and example. It needs
Flutter 3.47.0 or later. The documentation site in `site/` is a workspace of its own (see below).

```sh
flutter pub get
dart analyze --fatal-infos packages/ui_core
(cd packages/ui_core && flutter test)
```

`tool/` holds the repository's own tools, which are not published; [CONTRIBUTING.md](CONTRIBUTING.md) says what each is
for.

## Run the documentation site

The [demo site](https://wenkaifan0720.github.io/flutter_design_systems/docs/) is built from `site/`, on the packages
released on pub.dev. To build it and serve it at `http://127.0.0.1:8000/docs/`:

```sh
bash site/tool/build.sh
python3 site/tool/serve.py
```

[site/README.md](site/README.md) says what is where, and [site/CONTRIBUTING.md](site/CONTRIBUTING.md) how to add a
component. The site's shells use `ui_core_host` and `ui_core_inventory`, which live in `site/packages/` for it and
are no longer published.

## License

BSD-3-Clause; see [LICENSE](LICENSE). The fonts and icons a package bundles keep their own licences, which are listed
in that package's THIRD_PARTY_NOTICES.
