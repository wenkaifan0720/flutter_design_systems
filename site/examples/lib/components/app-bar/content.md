# App bar

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](../toolbar/) for the tools that work on the content.
- [Menu bar](../menu-bar/) for all the commands of a desktop app.
- [Section header](../section-header/) for the name of one part of a page.

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

## Rename from the title

Press the title to open its menu and choose Rename. Type a name and press Enter to keep it, or Escape to leave it as it was.

## Keep a search in sight

Scroll the list: the title goes small, the search stays under it, and the bar keeps the grey of the page. Type some letters to see the trees that have them.

## Draw a window's title bar

For an app on Windows that draws its own title bar. Drag the bar, double-click it or press its buttons: the line below says what the window is asked to do. In an app, a plugin such as `window_manager` does it. Put the bar over the app's pages, in the app's `builder`, so that the window can be closed while a dialog is open.

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions are at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
