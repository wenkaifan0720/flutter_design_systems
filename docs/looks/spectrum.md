# Adobe Spectrum

Flutter controls after Adobe's Spectrum 2: grey frames round white panels, black headings, pills that decide and boxes that work. Not affiliated with or endorsed by Adobe.

General: for apps that follow an established design language.

An independent Flutter look after Adobe's Spectrum, not affiliated with or endorsed by Adobe.

## The idea

The app steps back so that the work stands out. The frame is grey, the panels are white, and headings are black. Colour is for what people make in the app, and for the one button a page is for.

The shape says what a control does. A pill decides something, such as Save or Publish. A square box is a tool, such as Bold or Filter.

## When to use it

**Use it** for an app that people create or manage things in, such as an editor, a library of pictures or a place where a team reviews work.

**Use instead:**

- [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md) for dense pages of data with square corners and thin lines.
- [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md) for an app that should feel at home on Windows.
- [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md) for the same calm page with smaller controls and hairlines.

## Two sizes

Spectrum draws every part for a pointer, and a quarter larger for a finger. A phone and a tablet get the larger size, a desktop the smaller one. You can set it for the whole app:

```dart
SpectrumThemeData.light(scale: SpectrumScale.large)
```

Many parts also have a `size` from `SpectrumSize.xs` to `SpectrumSize.xl`. Use small ones in a panel and large ones where a page has little else.

## Choose the accent

The accent is blue at first. Take one of the eighteen hues, or a colour of your own:

```dart
SpectrumThemeData.light(accent: SpectrumHue.indigo)

SpectrumThemeData.light(accentColor: const Color(0xFF7A3FF2))
```

Checkboxes, switches and sliders are black when they are on, so that they don't compete with the work. Set `emphasized: true` on the ones that matter most, and they take the accent.

## Work with an agent

`SpectrumPromptField` is where people write to an agent. Soft colours lie in it, and they move while the agent works. They leave while someone writes.

```dart
SpectrumPromptField(
  hintText: 'Ask about the film',
  sendLabel: 'Send',
  onSubmitted: ask,
  isGenerating: working,
  stopLabel: 'Stop',
  onStop: stop,
)
```

`SpectrumPixelLoader` shows what an agent is doing with small pictures made of squares.

- Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui)
- Source: [packages/spectrum_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/packages/spectrum_ui)
- A whole app in it, a team planner: [site/study/spectrum_ui](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/site/study/spectrum_ui)

## Add the package

```sh
flutter pub add spectrum_ui
```

The package carries a skill for coding agents: with it an agent picks the right parts, writes their names as they are and keeps to the look.

```sh
dart run skills@ get --skill spectrum-ui-screens
```

In an app with no folder of your agent yet, add `--agent claude`, `cursor`, `codex` or another the command lists.

## First app

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

void main() => runApp(
  SpectrumApp(
    title: 'Hello',
    theme: SpectrumThemeData.light(),
    darkTheme: SpectrumThemeData.dark(),
    home: Builder(
      builder: (context) => Center(
        child: SpectrumButton(
          variant:
              SpectrumButtonVariant.accent,
          onPressed: () =>
              showSpectrumToast(
                context,
                const Text('Saved'),
                variant:
                    SpectrumToastVariant
                        .positive,
              ),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

## Palettes

Blue, Indigo, Purple, Magenta, Seafoam, Brown. Blue is Adobe Spectrum’s own. The others come with the package too.

Indigo, as an example:

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

void main() => runApp(
  SpectrumApp(
    theme: SpectrumThemeData.light(
      accent: SpectrumHue.indigo,
    ),
    darkTheme: SpectrumThemeData.dark(
      accent: SpectrumHue.indigo,
    ),
    home: const Center(
      child: Text('Hello'),
    ),
  ),
);
```

## Components

The text of each, with its code in Adobe Spectrum, is at `https://wenkaifan0720.github.io/flutter_design_systems/docs/<component>/spectrum.md`. In place of `<component>` stands one of: `button`, `icon-button`, `floating-action-button`, `button-group`, `toolbar`, `toggle-group`, `split-button`, `slide-to-confirm`, `link`, `keyboard-key`, `text-field`, `text-area`, `mentions`, `search-field`, `password-field`, `input-group`, `one-time-code`, `number-field`, `select`, `combobox`, `multi-select`, `checkbox`, `checkbox-group`, `radio-group`, `switch`, `slider`, `range-slider`, `segmented-control`, `chips`, `rating`, `file-upload`, `date-picker`, `date-range-picker`, `time-picker`, `date-time-picker`, `calendar`, `wheel-picker`, `ruler-picker`, `dial-picker`, `color-picker`, `form-field`, `app-bar`, `navigation-bar`, `navigation-rail`, `navigation-drawer`, `tabs`, `breadcrumbs`, `pagination`, `step-progress`, `page-dots`, `menu-bar`, `command-palette`, `app-shell`, `card`, `list-row`, `grouped-list`, `section-header`, `disclosure`, `accordion`, `table`, `data-table`, `divider`, `scroll-area`, `resizable-panels`, `carousel`, `reorderable-list`, `board`, `animated-rows`, `swipe-actions`, `pull-to-refresh`, `tree-view`, `timeline`, `chat-bubble`, `follow-end`, `arriving-text`, `code-block`, `sound-bars`, `avatar`, `avatar-group`, `badge`, `tag`, `media`, `empty-state`, `description-list`, `dialog`, `bottom-sheet`, `side-sheet`, `action-sheet`, `popover`, `hover-card`, `tooltip`, `tour`, `image-viewer`, `menu`, `toast`, `banner`, `linear-progress`, `circular-progress`, `skeleton`, `status-view`, `work-mark`, `swap`, `meter`, `line-chart`, `bar-chart`, `area-chart`, `scatter-chart`, `pie-chart`, `heatmap`, `gauge`, `sparkline`, `stat-tile`, `counter`.

## More in Adobe Spectrum

- [SpectrumActionBar](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumActionBar-class.html)
- [SpectrumContextualHelp](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumContextualHelp-class.html)
- [SpectrumIllustratedMessage](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumIllustratedMessage-class.html)
- [SpectrumPixelLoader](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumPixelLoader-class.html)
- [SpectrumPromptField](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumPromptField-class.html)
- [SpectrumSelectBoxes](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumSelectBoxes-class.html)
- [SpectrumSliverPage](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumSliverPage-class.html)
- [SpectrumStatusLight](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumStatusLight-class.html)
- [SpectrumStyle](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumStyle-class.html)
