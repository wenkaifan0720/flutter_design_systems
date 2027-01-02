# Coming from fluent_ui

[`fluent_ui`](https://pub.dev/packages/fluent_ui) is a package by other authors with the controls of Windows. If your app uses it and you move to `fluent2_design_ui`, or use both, this page says what takes the place of each component, what works differently and what we don't have. It was written for fluent_ui 4.18 and fluent2_design_ui 5.16.

## One page at a time

All our components begin with `Fluent2`, so one file can import both packages. Keep your `FluentApp` and put a `Fluent2Host` in its `builder`. Our components then work on every page, beside those you have:

```dart
FluentApp(
  localizationsDelegates: const [
    Fluent2Localizations.delegate,
    RawWidgetsLocalizations.delegate,
  ],
  builder: (context, child) => Fluent2Host(
    device: Fluent2Device.windows,
    brightness: FluentTheme.of(context).brightness,
    child: child!,
  ),
  home: const HomePage(),
)
```

The delegates give our components their texts in the app's language, and `brightness` makes them light or dark with the rest of the app.

Once nothing of `fluent_ui` is left, `Fluent2App` takes the place of `FluentApp`:

```dart
Fluent2App(
  device: Fluent2Device.windows,
  light: Fluent2ThemeData.from(
    brand: const Color(0xFF038387),
  ),
  dark: Fluent2ThemeData.from(
    brand: const Color(0xFF038387),
    brightness: Brightness.dark,
  ),
  home: const HomePage(),
)
```

`Fluent2Device.windows` gives the components the sizes and colours of Windows 11. Without it they have those of Fluent on the web. `brand` is the accent colour; its shades are made from it.

## App and navigation

| fluent_ui | Here | What differs |
| --- | --- | --- |
| `FluentApp`, `FluentTheme` | `Fluent2App`, `Fluent2Theme` | |
| `AccentColor` | `Fluent2ThemeData.from(brand: …)` | One colour, not one for each shade. |
| `NavigationView`, `NavigationPane` | [`Fluent2AppShell`](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/fluent2.md), or [`Fluent2NavigationDrawer`](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/fluent2.md) for the pane alone | The shell goes by the width: a pane at the side, a rail, or a bar at the bottom of a phone. There is no pane at the top. |
| `PaneItem`, `PaneItemHeader`, `PaneItemExpander` | `Fluent2NavDestination` | One class: `heading` is the text above it, `children` are the items in it, and `badge` shows a count. |
| `TitleBar` | [`Fluent2TitleBar`](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/fluent2.md) | It draws the window's buttons too and calls back; a plugin moves the window. |
| `TabView`, `Tab` | [`Fluent2TabView`](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/fluent2.md), `Fluent2TabViewItem` | No controller. `selected` is the value of the open tab, such as the id of a document, and not its index. |
| `ScaffoldPage`, `PageHeader` | `Fluent2Scaffold`, [`Fluent2AppBar`](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-bar/fluent2.md) | |
| `BreadcrumbBar` | [`Fluent2Breadcrumb`](https://wenkaifan0720.github.io/flutter_design_systems/docs/breadcrumbs/fluent2.md) | |
| `FluentPageRoute` | `Fluent2PageRoute` | One page transition, not several to choose from. |

## Buttons and commands

| fluent_ui | Here | What differs |
| --- | --- | --- |
| `Button`, `FilledButton`, `OutlinedButton` | [`Fluent2Button`](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/fluent2.md) | One class. `appearance` is `secondary`, `primary` or `outline`. |
| `IconButton`, `SmallIconButton` | [`Fluent2IconButton`](https://wenkaifan0720.github.io/flutter_design_systems/docs/icon-button/fluent2.md) | `size` makes it small. It needs a `semanticLabel`. |
| `HyperlinkButton` | [`Fluent2Link`](https://wenkaifan0720.github.io/flutter_design_systems/docs/link/fluent2.md) | |
| `ToggleButton` | `Fluent2ToggleButton` | |
| `SplitButton`, `SplitButton.toggle` | [`Fluent2SplitButton`](https://wenkaifan0720.github.io/flutter_design_systems/docs/split-button/fluent2.md) | With `selected` it is on or off. |
| `DropDownButton` | [`Fluent2MenuButton`](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/fluent2.md) | Its `onPressed` opens the menu, with `showFluent2Menu`. |
| `MenuFlyout` and its items | [`Fluent2Menu`](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/fluent2.md), `Fluent2MenuItem` | One class for the items: `checked`, `isRadio`, and `children` for a submenu. `Fluent2ContextMenu` opens on a right click. |
| `MenuBar`, `MenuBarItem` | [`Fluent2MenuBar`](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/fluent2.md) | |
| `CommandBar`, `CommandBarButton` | [`Fluent2Toolbar`](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/fluent2.md), `Fluent2ToolbarItem` | What doesn't fit goes into the menu of its More button; `moreEntries` are always there. |

## Fields and choices

| fluent_ui | Here | What differs |
| --- | --- | --- |
| `TextBox`, `TextFormBox` | [`Fluent2TextField`](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field/fluent2.md), `Fluent2TextFormField` | Several lines are a [`Fluent2TextArea`](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-area/fluent2.md). |
| `PasswordBox` | [`Fluent2PasswordField`](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/fluent2.md) | With `Fluent2Device.windows` the password shows while the button is held, otherwise until the next press. |
| `NumberBox` | [`Fluent2SpinButton`](https://wenkaifan0720.github.io/flutter_design_systems/docs/number-field/fluent2.md) | It takes numbers only, no sums such as 2*8. |
| `AutoSuggestBox` | [`Fluent2SearchBox`](https://wenkaifan0720.github.io/flutter_design_systems/docs/search-field/fluent2.md) | Give it `suggestions`. |
| `ComboBox` | [`Fluent2Select`](https://wenkaifan0720.github.io/flutter_design_systems/docs/select/fluent2.md) | |
| `EditableComboBox` | [`Fluent2Combobox`](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/fluent2.md) | With `onCreate` it takes text that is no option. |
| `Checkbox`, `ToggleSwitch` | [`Fluent2Checkbox`](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/fluent2.md), [`Fluent2Switch`](https://wenkaifan0720.github.io/flutter_design_systems/docs/switch/fluent2.md) | |
| `RadioButton` in a `RadioGroup` | [`Fluent2RadioGroup`](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/fluent2.md), `Fluent2Radio` | The group takes the buttons as a list, its `options`. |
| `Slider` | [`Fluent2Slider`](https://wenkaifan0720.github.io/flutter_design_systems/docs/slider/fluent2.md) | `axis` makes it vertical. |
| `RatingControl` | [`Fluent2Rating`](https://wenkaifan0720.github.io/flutter_design_systems/docs/rating/fluent2.md) | |
| `ColorPicker` | [`Fluent2ColorPicker`](https://wenkaifan0720.github.io/flutter_design_systems/docs/color-picker/fluent2.md) | With `showRgb` it has fields for red, green and blue. What it lacks is at the end of this page. |
| `CalendarDatePicker` | [`Fluent2DatePicker`](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/fluent2.md) | |
| `DatePicker`, `TimePicker` | [`Fluent2DatePicker`](https://wenkaifan0720.github.io/flutter_design_systems/docs/date-picker/fluent2.md), [`Fluent2TimePicker`](https://wenkaifan0720.github.io/flutter_design_systems/docs/time-picker/fluent2.md) | They open a calendar and a list of times, not columns that turn. Those are a [`Fluent2WheelPicker`](https://wenkaifan0720.github.io/flutter_design_systems/docs/wheel-picker/fluent2.md). |
| `CalendarView` | [`Fluent2Calendar`](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/fluent2.md) | `Fluent2Calendar.multiple` takes several days. |
| `InfoLabel`, `FormRow` | [`Fluent2FormField`](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/fluent2.md) | Our `Fluent2InfoLabel` is something else: a label with an information button. |

## Lists, surfaces and messages

| fluent_ui | Here | What differs |
| --- | --- | --- |
| `ListTile`, `ListTile.selectable` | [`Fluent2ListItem`](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/fluent2.md) | `selected` marks the row; `checked` puts a check box before it. |
| `TreeView`, `TreeViewItem` | [`Fluent2Tree`](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/fluent2.md), `Fluent2TreeItem` | `selected` and `expanded` belong to the tree, not to each item. `onLoad` loads a folder when it opens. |
| `Expander` | [`Fluent2Accordion`](https://wenkaifan0720.github.io/flutter_design_systems/docs/disclosure/fluent2.md) | It opens downwards only. |
| `Card`, `Divider`, `Acrylic` | [`Fluent2Card`](https://wenkaifan0720.github.io/flutter_design_systems/docs/card/fluent2.md), [`Fluent2Divider`](https://wenkaifan0720.github.io/flutter_design_systems/docs/divider/fluent2.md), `Fluent2Acrylic` | |
| `InfoBadge` | [`Fluent2Badge`](https://wenkaifan0720.github.io/flutter_design_systems/docs/badge/fluent2.md) | |
| `ProgressBar`, `ProgressRing` | [`Fluent2ProgressBar`](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/fluent2.md), [`Fluent2Spinner`](https://wenkaifan0720.github.io/flutter_design_systems/docs/circular-progress/fluent2.md) | `value` goes from 0 to 1, not to 100. For a bar `max` can be another number. |
| `ContentDialog` | [`Fluent2Dialog`](https://wenkaifan0720.github.io/flutter_design_systems/docs/dialog/fluent2.md) | `showFluent2Dialog` opens it. |
| `InfoBar`, `displayInfoBar` | [`Fluent2MessageBar`](https://wenkaifan0720.github.io/flutter_design_systems/docs/banner/fluent2.md), [`showFluent2Toast`](https://wenkaifan0720.github.io/flutter_design_systems/docs/toast/fluent2.md) | |
| `FlyoutTarget`, `FlyoutContent` | [`Fluent2Popover`](https://wenkaifan0720.github.io/flutter_design_systems/docs/popover/fluent2.md) | It has its own button, the `trigger`, and needs no controller. |
| `TeachingTip` | `Fluent2TeachingPopover`, [`Fluent2Tour`](https://wenkaifan0720.github.io/flutter_design_systems/docs/tour/fluent2.md) | |
| `Tooltip` | [`Fluent2Tooltip`](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/fluent2.md) | |
| `HoverButton` | `Fluent2Pressable` | |
| `FluentIcons`, `WindowsIcons` | `Fluent2Icons` | The icons have other names. |

## What we don't have

- In the colour picker, the ring of colours, fields for hue, saturation and value, and the button that shows more or less.
- Sums in a number field.
- Navigation across the top of a window. [`Fluent2TabList`](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/fluent2.md) is a row of tabs for a few pages.
- An expander that opens upwards.
- A choice of page transitions.
- Texts in Amharic, Belarusian, Burmese, Catalan, Croatian, Hungarian, Kurdish, Nepali, Slovak, Tamil, Uyghur and Uzbek. A class that extends `Fluent2LocalizationsEn` can add a language.

## What takes a plugin

Flutter doesn't move, close or size a window. [`window_manager`](https://pub.dev/packages/window_manager) does, for example, and the buttons of a `Fluent2TitleBar` call it.

Mica comes from the window too. Turn it on with a plugin and make the `background` of the `Fluent2ThemeData` transparent.
