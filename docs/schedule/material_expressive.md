# Schedule in Material 3 Expressive

A schedule shows events by days and hours, as a calendar app does.

**Use it** for meetings, bookings or shifts, which have a start and an end.

**Use instead:**

- [Inline calendar](https://wenkaifan0720.github.io/flutter_design_systems/docs/calendar/material_expressive.md) for choosing a day.
- [Board](https://wenkaifan0720.github.io/flutter_design_systems/docs/board/material_expressive.md) for work that has no time.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/material_expressive.md) for what has happened, in order.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Plan a week

Not in Material 3 Expressive: only Minimal has one so far. Put a list under a calendar.

## Shared behaviour

- **Keyboard and focus.** Tab goes to one place in the schedule. Up and Down go through a day with its free time, Left and Right to the day beside it. Enter opens an event or books the hour. Page Up and Page Down turn. Space takes an event, the arrow keys move it, and Shift with them moves its end. Enter puts it down, Escape puts it back.
- **Touch.** A swipe turns, and two fingers make the hours larger. Hold an event to move it. After that it has a handle at each end. In a narrow month a day has dots, and its events are listed below. Scroll that list, and the month folds to one week. Pull it down at its top to open the month again.
- **Screen readers.** Each day is a heading with its date and how many events it has. Each event is read with its time, and with each step while it is moved.
- **Crowded hours.** Events at the same time stand beside each other. What has no room is behind a button such as "+12".
- **Direction and type.** In right-to-left text the first day is at the right. The language decides on 12 or 24 hours and the first day of a week. With larger text the hours grow, and a phone shows fewer days.
