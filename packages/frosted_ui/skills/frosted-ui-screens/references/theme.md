# Colours, text styles, distances, icons

`theme` is `context.frostedTheme`.

## `FrostedTextTheme`: `theme.textTheme.bodyMedium`

- `displayLarge`: The hero money at desktop width (500 96 on an 83 line): a page's one figure.
- `displayMedium`: The hero money on a phone (500 64/55): a net worth, a month's spend.
- `displaySmall`: A figure in a tile (500 40/34): a category's spend, the amount being typed.
- `headlineLarge`: A smaller figure (500 28/24): a rent band's, a transaction's, a goal's saved.
- `headlineMedium`: The desktop page title and a lead's words (500 28/31).
- `headlineSmall`: A phone page's title and a sheet's (600 20/22).
- `titleLarge`: A tile's title (600 16/20).
- `titleMedium`: The working line (500 16/20): a row's title, an option, a setting, a fact's value.
- `titleSmall`: A small title in the display style (600 14/14): a band's figure, the month switch, a frozen card's word.
- `bodyLarge`: Running copy (400 16/22).
- `bodyMedium`: A quiet line in the secondary text colour (400 14/19): a row's second line, a fact's label, "of $2,700".
- `bodySmall`: A note in the caption text colour (400 12/17): a field's help, a setting's second line.
- `labelLarge`: A button's word (600 14/14).
- `labelMedium`: A cap in the caption text colour (500 12/16): a tile's eyebrow, a field's label.
- `labelSmall`: A chip's, a tab's and a legend's word (500 12/12).
- `overline`: A tracked cap (500 12/16, tracked 0.04em) in the caption text colour: a frozen card's word, a card's kind.
- `stat`: A stat (500 20/22, tabular): a pane's amount, a percent, a tile's summary figure.
- `amount`: An amount in a row (500 16/20, display style, tabular).
- `amountSmall`: A smaller amount (500 14/16, display style, tabular): a part's, a menu's.
- `link`: A link and a nav item's word (500 14/14) in the secondary text colour.
- `tab`: A tab's word under its glyph (500 12/12) in the caption text colour.
- `mono`: Figures of one width, tracked (500 14, tabular): a card number.
- `monoSmall`: Small tracked figures (500 12, tabular): a card's last four.
- `monogram`: A monogram's or an avatar's letters (600 14/14, display style).
- `wordmark`: The app's wordmark in the sidebar (600 24/24).

## `FrostedColorScheme`: `theme.colorScheme.textSecondary`

- `background`: The canvas the page stands on, under the glows of light.
- `surface`: A glass tile's surface as it reads over the canvas, made opaque: the stand-in for a card, a list or a field where glass cannot be drawn.
- `surfaceAlt`: The quieter surface inside a tile: the tint over the surface.
- `surfaceInverse`: The text colour as a surface: the act's pill, the toast's slab.
- `border`: The rule between rows, settings and facts, and down the sidebar's edge.
- `borderStrong`: A firmer edge: the sheet's grabber, a statement's due mark.
- `textPrimary`: The page's words: a row's title, a figure.
- `textSecondary`: Quieter words: a row's second line, a label, a link.
- `textTertiary`: The caption text colour: a cap, a tab at rest, a note, an axis label.
- `textInverse`: Words on `surfaceInverse`: a button's, a toast's.
- `accent`: The one accent: the text colour.
- `onAccent`: The text colour on an `accent` surface.
- `accentSubtle`: The accent's tint: the tint itself.
- `accentText`: An accent-coloured WORD: the text colour.
- `success`: The good tone: money in, a goal on track, a kept budget.
- `onSuccess`: The text colour on a `success` surface.
- `successSubtle`: The good tint.
- `warning`: The warning tone: a budget nearly spent, a nudge.
- `warningSubtle`: The warning tint.
- `danger`: The bad tone: over budget, a destructive act.
- `onDanger`: The text colour on a `danger` surface.
- `dangerSubtle`: The bad tint.
- `overlay`: The scrim under a sheet, a dialog or a menu.
- `buttonTop`: The act's pill at its top; it falls to `buttonBottom`.
- `buttonBottom`: The act's pill at its foot.
- `buttonSheen`: The light along the act's top inside edge.
- `onButton`: The text colour on the act.
- `ringInner`: The inner white of the focus ring round a highlighted act.
- `ringOuter`: The outer text colour of the focus ring round a highlighted act.
- `moneyIn`: Money in: an amount that came in, a positive change.
- `moneyInTint`: Money in's tint.
- `over`: Over budget: the spill of a meter, an amount past its budget.
- `overTint`: Over budget's tint.
- `cold`: The text colour of a frozen card's cold.
- `coldTint`: The tint of a frozen card's cold.
- `coldEdge`: The edge of a frozen card's cold.
- `unreadDot`: The unread dot on the bell and the ring round it.
- `meterTrack`: The track of a meter on a pane's minimum.
- `paceTick`: The pace tick across a bar.
- `paceTickRing`: The ring round the pace tick across a bar.
- `toggleTrack`: A toggle's track when it is off.
- `toggleKnob`: A toggle's knob.
- `controlEdge`: The ring a control wears at rest where nothing else says it is there or what state it is in: an empty check, a radio, a menu's check, an empty star, an off switch, a field's edge in dark mode.
- `onChosen`: The text on the plate under a chosen tab or link.
- `onUnreadDot`: A count's words on the unread dot (a badge); null takes whichever of `onDanger`, white and the page's dark text colour reads best on `unreadDot`.
- `buttonFill`: The act's fill: `buttonTop` falling to `buttonBottom`.

## `FrostedHues`: `theme.hues.mint`

- `periwinkle`: Periwinkle, the spectrum's first hue.
- `orchid`: Orchid, the spectrum's second hue.
- `coral`: Coral, the spectrum's third hue.
- `apricot`: Apricot, the spectrum's fourth hue.
- `lemon`: Lemon, the spectrum's fifth hue.
- `mint`: Mint, the spectrum's sixth hue.
- `teal`: Teal, the spectrum's seventh hue.
- `sky`: Sky, the spectrum's eighth hue.
- `cyan`: Cyan into cornflower, the first iridescent hue.
- `seafoam`: Seafoam into aqua, the second iridescent hue.
- `sunset`: Amber into rose, the third iridescent hue.
- `lagoon`: Teal into lavender, the fourth iridescent hue.
- `azure`: Azure, the fifth iridescent hue: cyan into cornflower as `cyan` is in the look's own presets; a theme made from an accent turns it further round the wheel.
- `lime`: Lime into mint, the sixth iridescent hue.
- `emerald`: Emerald, green into jade: something coming in or gained.
- `slate`: Slate, a quiet grey-violet: something that is neither in nor out.
- `turquoise`: Turquoise into sky.
- `lavender`: Lavender into lilac.
- `iris`: Iris, lavender into rose: the look's own hue, the credit card's surface unless a brand is given.
- `silver`: Silver, a pale grey.
- `categories`: The spectrum's eight hues, violet round to blue, for categories: periwinkle, orchid, coral, apricot, lemon, mint, teal and sky.
- `objects`: The six iridescent hues, for things kept apart (accounts, goals, projects): cyan, seafoam, sunset, lagoon, azure and lime.

## `FrostedSpacing`: `FrostedSpacing.s16`

- `s2`: A step of 2.
- `s4`: A step of 4.
- `s6`: A step of 6.
- `s8`: A step of 8.
- `s10`: A step of 10.
- `s12`: A step of 12.
- `s14`: A step of 14.
- `s16`: A step of 16.
- `s20`: A step of 20.
- `s24`: A step of 24.
- `s28`: A step of 28.
- `s32`: A step of 32.
- `s40`: A step of 40.
- `s48`: A step of 48.
- `s56`: A step of 56.
- `s64`: A step of 64.

## `FrostedBreakpoints`: `FrostedBreakpoints.gap(context)`

- `wide`: The width from which the app is the desktop one at 1024: the sidebar replaces the tab bar, the gutter grows to 32, the tiles to 20 corners and 20 padding on a 16 gap, the main a 12-column grid, the hero money to 96, a sheet becomes a centred dialog and a detail's bar a crumb over a large title.
- `medium`: The width from which the window is no longer a phone's: a tablet's, where Material's medium window class starts.
- `sidebar`: The sidebar's width on the desktop.
- `columns`: The desktop main grid's columns.
- `hitTargetOf(context)`: The base a target answers on `context`'s platform, from the minimums in force there (an app's own `RawTapTargetScope`, else the theme's `FrostedThemeData.tapTargets`): the finger's on Android, iOS and Fuchsia, the pointer's on the desktop.
- `touchTargetOf(context)`: The finger's minimum in force at `context` on every platform: what an entry (a composer, a search pill) keeps under a pointer too, so it has one size wherever it is used.
- `isWide(context)`: Whether the window is the desktop one.
- `isCompact(context)`: Whether the window is a phone's: narrower than `medium`.
- `gutter(context)`: The page gutter at `context`: 16 on a phone, 32 on the desktop.
- `gap(context)`: The gap between tiles: 10 on a phone, 16 on the desktop.
- `pad(context)`: A tile's padding: 16 on a phone, 20 on the desktop.
- `tileRadius(context)`: A tile's corner: 18 on a phone, 20 on the desktop, as the theme's large step moves them (`FrostedThemeData.corner`).
- `innerRadius(context)`: An inner pane's corner: 10 on a phone, 12 on the desktop, as the theme's small step moves them (`FrostedThemeData.corner`).

## `FrostedTone`: `FrostedTone.success`

- `quiet`: Nothing to say beyond the text: the tint and the secondary text colour.
- `info`: Information: the cool blue.
- `success`: Something done or gained: the green.
- `warning`: Something to watch: the amber.
- `danger`: Something wrong or lost: the red.

## `FrostedGlyphs`: `Icon(FrostedGlyphs.add)`

`roles`, `back`, `close`, `forward`, `more`, `external`, `show`, `hide`, `search`, `clear`, `info`, `success`, `warning`, `danger`, `check`, `pending`, `add`, `remove`, `delete`, `upload`, `share`, `refresh`, `signOut`, `email`, `phone`, `lock`, `key`, `person`, `devices`, `verified`, `location`, `notifications`, `time`, `camera`, `microphone`, `contacts`, `calendar`, `photos`, `arrowDown`, `arrowLeftRight`, `arrowRight`, `send`, `undo`, `redo`, `arrowRightLeft`, `arrowUp`, `arrowUpRight`, `bell`, `bike`, `chartPie`, `chevronDown`, `chevronUp`, `sort`, `grip`, `gripHorizontal`, `play`, `pause`, `command`, `shift`, `option`, `control`, `chevronLeft`, `clock`, `creditCard`, `house`, `landmark`, `piggyBank`, `plane`, `receipt`, `file`, `rotateCw`, `snowflake`, `sparkles`, `split`, `square`, `trendingUp`, `triangle`, `utensils`, `wallet`, `zap`, `book`, `settings`, `heart`, `star`, `edit`
