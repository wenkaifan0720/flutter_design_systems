# Data grid in Northern Lights

A data grid is a table of thousands of rows whose cells people can select, copy and change.

**Use it** for records people work through, such as the time entries of a year.

**Use instead:**

- [Data table](https://wenkaifan0720.github.io/flutter_design_systems/docs/data-table/northern_lights.md) for some dozens of rows, or for rows that open under themselves. In a grid, show the details of a row beside it or in a sheet.
- [Table](https://wenkaifan0720.github.io/flutter_design_systems/docs/table/northern_lights.md) for figures people only read.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/northern_lights.md) for things that only have a name, such as folders.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Copy hours into a spreadsheet

Not in Northern Lights: only Ant Design, Carbon, Fluent, Material Expressive, Minimal and Spectrum have one so far. A data table sorts and selects some dozens of rows.

## Shared behaviour

- **Keyboard and focus.** The grid is one Tab stop. The arrows go from cell to cell, Home and End to the ends of the row, and Page Up and Page Down go a screen; with Ctrl (Command on a Mac) they go as far as the grid does. Up from the first row goes to the headings, where Enter sorts. Shift with any of these selects several cells, Shift+Space the whole row, Ctrl+Space the column and Ctrl+A everything.
- **Changing.** A letter writes over the cell, and Enter opens it with what is in it. Then Enter puts the value there and goes down, Tab goes to the next cell that can be changed, Escape leaves it as it was, and Ctrl+Enter puts the value into all selected cells. Alt+Enter begins a new line. Delete empties the selected cells, and Space turns a yes or no over. A value that can't be read stays in the cell with the reason under it. A row that is changed keeps its place, also in a sorted grid, until people go to another one.
- **Groups and totals.** Enter or Space closes a group and opens it again. While people search, all groups that are left are open. Nothing can be typed or pasted into a name or a total, and a paste goes on in the next row. A copy takes them along. Groups keep their places when people change a cell, and the changed row goes to its group once they go to another row.
- **Rows on their way.** The arrows, Page Down and Ctrl+End go through them, and a screen reader says "Loading", then the cell once it is there. Copying loads the rows that are missing first, up to 10,000, and says so; a copy never has fewer rows than were selected. Groups from a server are closed at first.
- **What a server refuses.** The cell is marked until people change it again. A message counts what wasn't saved, and has a button to go there, or to try again after the connection was lost.
- **Columns.** Drag the end of a heading to make its column wider, or a heading to move its column. A right click on a heading, or a finger that holds it, opens a menu to hide columns and show them. Pinned columns stay in view. In a narrow window they scroll with the others, so that there is room for these.
- **Screen readers.** Where you go is read: along a row the heading and the value, down a column the name of the row and the value. While an arrow key is held nothing is said until it stops. A group says how many rows it has and whether it is open, and a row that is in another how deep it stands. Edit, Copy and Paste are actions of each cell.
- **Language.** Numbers, money and dates are written, read, sorted and copied as in the language of the app.
- **Direction and type.** The first column is at the reading start, on the right in right-to-left text. All rows are equally high and grow with larger text; a word too long for its column ends in an ellipsis.
- **Motion.** Columns glide to their new places when one is moved, and the arrow turns as a group opens. With Reduce Motion they are there at once.
