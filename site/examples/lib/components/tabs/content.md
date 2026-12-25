# Tabs

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](../segmented-control/) for another view of the same content.
- [Bottom navigation bar](../navigation-bar/) for the main places of an app.
- [Accordion](../accordion/) for sections people read one below the other.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

## Shared behaviour

- **Keyboard and focus.** Tab reaches the bar. In looks that use `RawTabBar`, one tab stop serves the bar and the horizontal arrows move selection in reading order.
- **Screen readers.** Each tab exposes its label and selected state. Read past the bar to reach the current section’s content.
- **Direction and type.** RTL reverses the horizontal direction. Labels inherit the text scale, so both directions can be tried with larger type.
