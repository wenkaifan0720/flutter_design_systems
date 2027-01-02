# Colours, text styles, distances, icons

`theme` is `Win95Theme.of(context)`.

## `Win95TextTheme`: `theme.textTheme.body`

- `body`: Most text. 11 pixels high, and 15 with a finger.
- `title`: The title of a window or of a section, bold. 11 pixels high, and 15 with a finger.
- `heading`: The title of a page, bold. 11 pixels high, and 18 with a finger.
- `caption`: What is less important, such as a second line. 11 pixels high, and 13 with a finger.

## `Win95Colors`: `theme.colors.secondaryText`

- `isDark`: Whether these are colours for dark mode: light text on a dark `face`.
- `face`: The colour of windows, buttons and bars.
- `light`: The line on the side of the light.
- `innerLight`: The line inside `light`, on a raised surface.
- `shadow`: The line on the side of the shadow.
- `darkShadow`: The line outside `shadow`, and the frame of the default button.
- `text`: The text on `face`.
- `disabledText`: The text of something that is switched off.
- `field`: The surface of fields and lists.
- `fieldText`: The text on `field`.
- `selection`: The surface of what is chosen in a list, a menu or a text.
- `onSelection`: The text on `selection`.
- `focusOnSelection`: The dots round what has the focus on `selection`, with black ones between.
- `link`: A link, and the number behind an item of a tree.
- `progress`: The blocks of a progress bar.
- `title`: The title bar of the active window, at its start.
- `titleEnd`: The title bar of the active window, at its end.
- `onTitle`: The text on `title`.
- `inactiveTitle`: The title bar of any other window, at its start.
- `inactiveTitleEnd`: The title bar of any other window, at its end.
- `onInactiveTitle`: The text on `inactiveTitle`.
- `tooltip`: The surface of a tooltip.
- `onTooltip`: The text and the frame of a tooltip.
- `desktop`: What lies behind the windows.
- `secondaryText`: What is less important, such as a second line, on `face` and on `field`.
- `error`: A text that says what is wrong.
- `divider`: The line between two rows of a `Win95List`.

## `Win95Tone`: `Win95Tone.caution`

- `neutral`: Nothing in particular.
- `info`: Something to know.
- `positive`: Something went well.
- `caution`: Something to look after.
- `critical`: Something went wrong.

## `Win95Icons`: `Win95Icon(Win95Icons.add)`

- `add`: A plus, to make something new.
- `back`: An arrow to the start, to go back.
- `remove`: A minus, to take away or to make smaller.
- `close`: A cross.
- `check`: A tick.
- `more`: Three dots, for more commands.
- `previous`: A triangle to the start, for the one before.
- `next`: A triangle to the end, for the next one.
- `home`: A house, for the first page.
- `search`: A magnifying glass, to look for something.
- `folder`: A folder.
- `file`: A sheet with its corner folded, for a document.
- `inbox`: A tray, for what has come in.
- `mail`: An envelope.
- `calendar`: A sheet of a calendar.
- `person`: A head and shoulders, for a person.
- `edit`: A pencil, to change something.
- `trash`: A bin, to throw something away.
- `play`: A triangle, to play a sound or a film.
- `pause`: Two bars, to pause it.

## `Win95Pictures`: `Win95Picture(Win95Pictures.folder)`

- `folder`: A folder.
- `file`: A page with text on it.
- `inbox`: A tray with a page in it, for what has come in.
