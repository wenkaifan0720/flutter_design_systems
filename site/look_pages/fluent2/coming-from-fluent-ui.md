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
| `NavigationView`, `NavigationPane` | [`Fluent2AppShell`](../../../app-shell/fluent2/), or [`Fluent2NavigationDrawer`](../../../navigation-drawer/fluent2/) for the pane alone | The shell goes by the width: a pane at the side, a rail, or a bar at the bottom of a phone. There is no pane at the top. |
| `PaneItem`, `PaneItemHeader`, `PaneItemExpander` | `Fluent2NavDestination` | One class: `heading` is the text above it, `children` are the items in it, and `badge` shows a count. |
| `TitleBar` | [`Fluent2TitleBar`](../../../app-bar/fluent2/#window-title-bar) | It draws the window's buttons too and calls back; a plugin moves the window. |
| `TabView`, `Tab` | [`Fluent2TabView`](../../../tabs/fluent2/#document-tabs), `Fluent2TabViewItem` | No controller. `selected` is the value of the open tab, such as the id of a document, and not its index. |
| `ScaffoldPage`, `PageHeader` | `Fluent2Scaffold`, [`Fluent2AppBar`](../../../app-bar/fluent2/) | |
| `BreadcrumbBar` | [`Fluent2Breadcrumb`](../../../breadcrumbs/fluent2/) | |
| `FluentPageRoute` | `Fluent2PageRoute` | One page transition, not several to choose from. |

## Buttons and commands

| fluent_ui | Here | What differs |
| --- | --- | --- |
| `Button`, `FilledButton`, `OutlinedButton` | [`Fluent2Button`](../../../button/fluent2/) | One class. `appearance` is `secondary`, `primary` or `outline`. |
| `IconButton`, `SmallIconButton` | [`Fluent2IconButton`](../../../icon-button/fluent2/) | `size` makes it small. It needs a `semanticLabel`. |
| `HyperlinkButton` | [`Fluent2Link`](../../../link/fluent2/) | |
| `ToggleButton` | `Fluent2ToggleButton` | |
| `SplitButton`, `SplitButton.toggle` | [`Fluent2SplitButton`](../../../split-button/fluent2/) | With `selected` it is on or off. |
| `DropDownButton` | [`Fluent2MenuButton`](../../../menu/fluent2/) | Its `onPressed` opens the menu, with `showFluent2Menu`. |
| `MenuFlyout` and its items | [`Fluent2Menu`](../../../menu/fluent2/), `Fluent2MenuItem` | One class for the items: `checked`, `isRadio`, and `children` for a submenu. `Fluent2ContextMenu` opens on a right click. |
| `MenuBar`, `MenuBarItem` | [`Fluent2MenuBar`](../../../menu-bar/fluent2/) | |
| `CommandBar`, `CommandBarButton` | [`Fluent2Toolbar`](../../../toolbar/fluent2/), `Fluent2ToolbarItem` | What doesn't fit goes into the menu of its More button; `moreEntries` are always there. |

## Fields and choices

| fluent_ui | Here | What differs |
| --- | --- | --- |
| `TextBox`, `TextFormBox` | [`Fluent2TextField`](../../../text-field/fluent2/), `Fluent2TextFormField` | Several lines are a [`Fluent2TextArea`](../../../text-area/fluent2/). |
| `PasswordBox` | [`Fluent2PasswordField`](../../../password-field/fluent2/) | With `Fluent2Device.windows` the password shows while the button is held, otherwise until the next press. |
| `NumberBox` | [`Fluent2SpinButton`](../../../number-field/fluent2/) | It takes numbers only, no sums such as 2*8. |
| `AutoSuggestBox` | [`Fluent2SearchBox`](../../../search-field/fluent2/) | Give it `suggestions`. |
| `ComboBox` | [`Fluent2Select`](../../../select/fluent2/) | |
| `EditableComboBox` | [`Fluent2Combobox`](../../../combobox/fluent2/) | With `onCreate` it takes text that is no option. |
| `Checkbox`, `ToggleSwitch` | [`Fluent2Checkbox`](../../../checkbox/fluent2/), [`Fluent2Switch`](../../../switch/fluent2/) | |
| `RadioButton` in a `RadioGroup` | [`Fluent2RadioGroup`](../../../radio-group/fluent2/), `Fluent2Radio` | The group takes the buttons as a list, its `options`. |
| `Slider` | [`Fluent2Slider`](../../../slider/fluent2/) | `axis` makes it vertical. |
| `RatingControl` | [`Fluent2Rating`](../../../rating/fluent2/) | |
| `ColorPicker` | [`Fluent2ColorPicker`](../../../color-picker/fluent2/) | With `showRgb` it has fields for red, green and blue. What it lacks is at the end of this page. |
| `CalendarDatePicker` | [`Fluent2DatePicker`](../../../date-picker/fluent2/) | |
| `DatePicker`, `TimePicker` | [`Fluent2DatePicker`](../../../date-picker/fluent2/), [`Fluent2TimePicker`](../../../time-picker/fluent2/) | They open a calendar and a list of times, not columns that turn. Those are a [`Fluent2WheelPicker`](../../../wheel-picker/fluent2/). |
| `CalendarView` | [`Fluent2Calendar`](../../../calendar/fluent2/) | `Fluent2Calendar.multiple` takes several days. |
| `InfoLabel`, `FormRow` | [`Fluent2FormField`](../../../form-field/fluent2/) | Our `Fluent2InfoLabel` is something else: a label with an information button. |

## Lists, surfaces and messages

| fluent_ui | Here | What differs |
| --- | --- | --- |
| `ListTile`, `ListTile.selectable` | [`Fluent2ListItem`](../../../list-row/fluent2/) | `selected` marks the row; `checked` puts a check box before it. |
| `TreeView`, `TreeViewItem` | [`Fluent2Tree`](../../../tree-view/fluent2/), `Fluent2TreeItem` | `selected` and `expanded` belong to the tree, not to each item. `onLoad` loads a folder when it opens. |
| `Expander` | [`Fluent2Accordion`](../../../disclosure/fluent2/) | It opens downwards only. |
| `Card`, `Divider`, `Acrylic` | [`Fluent2Card`](../../../card/fluent2/), [`Fluent2Divider`](../../../divider/fluent2/), `Fluent2Acrylic` | |
| `InfoBadge` | [`Fluent2Badge`](../../../badge/fluent2/) | |
| `ProgressBar`, `ProgressRing` | [`Fluent2ProgressBar`](../../../linear-progress/fluent2/), [`Fluent2Spinner`](../../../circular-progress/fluent2/) | `value` goes from 0 to 1, not to 100. For a bar `max` can be another number. |
| `ContentDialog` | [`Fluent2Dialog`](../../../dialog/fluent2/) | `showFluent2Dialog` opens it. |
| `InfoBar`, `displayInfoBar` | [`Fluent2MessageBar`](../../../banner/fluent2/), [`showFluent2Toast`](../../../toast/fluent2/) | |
| `FlyoutTarget`, `FlyoutContent` | [`Fluent2Popover`](../../../popover/fluent2/) | It has its own button, the `trigger`, and needs no controller. |
| `TeachingTip` | `Fluent2TeachingPopover`, [`Fluent2Tour`](../../../tour/fluent2/) | |
| `Tooltip` | [`Fluent2Tooltip`](../../../tooltip/fluent2/) | |
| `HoverButton` | `Fluent2Pressable` | |
| `FluentIcons`, `WindowsIcons` | `Fluent2Icons` | The icons have other names. |

## What we don't have

- In the colour picker, the ring of colours, fields for hue, saturation and value, and the button that shows more or less.
- Sums in a number field.
- Navigation across the top of a window. [`Fluent2TabList`](../../../tabs/fluent2/) is a row of tabs for a few pages.
- An expander that opens upwards.
- A choice of page transitions.
- Texts in Amharic, Belarusian, Burmese, Catalan, Croatian, Hungarian, Kurdish, Nepali, Slovak, Tamil, Uyghur and Uzbek. A class that extends `Fluent2LocalizationsEn` can add a language.

## What takes a plugin

Flutter doesn't move, close or size a window. [`window_manager`](https://pub.dev/packages/window_manager) does, for example, and the buttons of a `Fluent2TitleBar` call it.

Mica comes from the window too. Turn it on with a plugin and make the `background` of the `Fluent2ThemeData` transparent.
