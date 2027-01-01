| One of 2 to 5 short values that change what is shown (week, month, year) | {segmented-control} | {tabs}: each tab is a section of its own |
| Two or more sections of one page | {tabs} | {segmented-control} |
| The app's 2 to 5 main places | {app-shell} | {tabs}, or a {navigation-bar} and a {navigation-drawer} joined by hand |
| One of a few options in a form, each worth reading | {radio-group} | {select}: it hides them |
| One of about 5 to 15 fixed options in a form | {select} | {menu}: it runs commands and keeps no value |
| One of many options, or one that is looked up | {combobox} | {select}: too long to scan |
| Several options of a list | {checkbox-group}, or {multi-select} when there are many | a column of {switch} |
| A setting that takes effect at once | {switch} | {checkbox} |
| A yes or no that is sent with a form | {checkbox} | {switch} |
| A condition that narrows a list, on or off | {chips} | {tabs}, {button} |
| Conditions that people put together, each a field, a comparison and a value | {filter-editor} | a {dialog} with a field for every fact |
| Items of one kind, one under the other | {list-row} in a {grouped-list} | a {card} for each item |
| One subject with its own content and acts | {card} | cards inside cards |
| The facts of one record | {description-list} | {table} |
| The same facts of several records | {table}; {data-table} to sort, choose or page | rows spaced into columns by hand |
| A figure that changes while it is read | {counter} | a text that jumps |
| A headline figure | {stat-tile} | large text in a {card} |
| Commands on one thing | {menu} from its button; {action-sheet} on a phone | {select}, or a row of buttons on every item |
| An answer that is needed before going on (delete, discard) | {dialog} | {bottom-sheet}, {toast} |
| A short task or form that leaves the page in place | {bottom-sheet} | {dialog}: it is for one question |
| A list and the details of one item, on a desktop | two `Expanded` in a `Row`; the main button is in the details | {side-sheet}: it is for a short look at an item |
| A short look at an item, over the page | {side-sheet} | {dialog} |
| A few words or one small control beside what they explain | {popover} | {dialog} |
| The name of an icon | {tooltip} | {popover} |
| "Saved", "Deleted" with an Undo | {toast} | {dialog}; {banner} |
| An answer where the act was made (Copy to Copied) | {swap} in the button | {toast} |
| Something that stays true for now (offline, unpaid) | {banner} | {toast}: it is gone in seconds |
| What is wrong with a field | the field's own error text | {toast}, {dialog} |
| Rows that come and go while the list is open | {animated-rows} | rows that jump |
| A chat, a log or a feed that grows at its end | {follow-end} round the list | scrolling to the end by hand |
| Words that come in pieces | {arriving-text} | a new text at every piece |
| A list with nothing in it yet | {empty-state}, with the first act on it | a blank space |
| A search or a filter that finds nothing | {empty-state} that names what was looked for, with a button that clears the search | a blank space, a plain text |
| Something this person may not see or change | {empty-state} that says who can, with the next step on its button; a single setting stays in view, disabled, with the reason below it | {status-view} with an error: nothing is broken |
| A list that is loading | {skeleton} in rows as high as the real ones, so that the page doesn't jump | a {circular-progress} on an empty page |
| A region that is loading or has failed | {status-view}, or {skeleton} in the shape of what comes | {circular-progress} alone |
| How far a task has come | {linear-progress} | {meter} |
| How each of several pieces of work stands (a step, an upload) | {work-mark} in its row or its {timeline} | a {circular-progress} in every row |
| How much of a limit is used | {meter}, {gauge} | {linear-progress} |
| Values over time | {line-chart}; {area-chart} for a running total | {bar-chart} with 30 bars |
| Amounts side by side | {bar-chart} | {pie-chart} |
| Shares of a whole, up to 6 | {pie-chart} | more shares than that: {bar-chart} shows them |
| A trend inside a row or a tile | {sparkline} | {line-chart} |
