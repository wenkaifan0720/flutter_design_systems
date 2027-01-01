# Toolbar

A toolbar gathers the tools that work on one thing in a single strip.

**Use it** for commands people need again and again, such as formatting a note.

**Use instead:**

- [Button group](../button-group/) for two to four buttons.
- [Menu bar](../menu-bar/) for all the commands of a desktop app.
- [App bar](../app-bar/) for the title and the actions of a page.

## Format a note

Turn on Bold and Italic: the note below changes as you go. Clear formatting turns every style off.

## The commands of an app

Add a note under New, then remove it with the bin. The order of the list is under More, where the commands that people need less always are.

## Let people arrange the tools

Press Customize toolbar, then drag a tool into the bar, along it or out of it, or press it. Show as List does the same with the keyboard. The order is your app's to keep: save the list that `onOrderChanged` gives, and pass it back as `order` at the next start.

## Shared behaviour

- **Keyboard and focus.** The toolbar is one Tab stop, on the first tool or the one used last. Left and Right go from tool to tool and round the ends, Home and End to the first and the last. Enter or Space uses one.
- **Screen readers.** The toolbar is read with the name you give it, and each tool with its own. One that stays on is read with whether it is on.
- **Direction and type.** In right-to-left text the first tool is at the right, and Left goes to the next one.
