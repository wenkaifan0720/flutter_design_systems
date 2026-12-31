# Date picker

A date picker takes one day, chosen from a calendar or typed.

**Use it** for a due date, a birthday or another single day.

**Use instead:**

- [Date range picker](../date-range-picker/) for a first and a last day.
- [Date-time picker](../date-time-picker/) for a day and a time together.
- [Inline calendar](../calendar/) for a month that stays in view.

## Set a due date

Set a due date in November. Some design systems open a calendar from a field, others display it in place, and {civic} takes the date as three numbers.

## Shared behaviour

- **Keyboard and focus.** In most design systems the days of a calendar are one Tab stop: the arrow keys go by a day or a week, Page Up and Page Down by a month, and Enter chooses. In a field with parts each part is a stop: type its digits, or in most design systems step it with Up and Down.
- **Screen readers.** A day is read as its whole date. In a field each part is read with its name and value, and a date outside `firstDate` and `lastDate` as not valid.
- **Direction and type.** The parts of a date stand in the order of the reader’s language. In right-to-left text the calendar runs from the right.
