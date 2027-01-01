# Time range picker

A time range picker takes a start and an end within a day.

**Use it** for opening hours, a shift or the hours when notifications are silent.

**Use instead:**

- [Time picker](../time-picker/) for a single time.
- [Date-time picker](../date-time-picker/) for a start and an end on certain days: two of them.
- [Schedule](../schedule/) to put events beside each other.

## Set opening hours

Choose when a shop opens and closes. The field shows how long that is. Then choose an end before the start, as for a bar that closes at 2:00: the end is on the next day.

## Shared behaviour

- **Keyboard and focus.** The hours and the minutes of both times are four Tab stops. Up and Down step them.
- **Screen readers.** The field is read with both times, the length and whether the end is on the next day.
- **The same time twice** is no range. The picker says so, and your app doesn’t get it.
- **Clock changes.** The length is that of an ordinary day, as the picker knows no date.
