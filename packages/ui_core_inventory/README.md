# ui_core_inventory

The checklist of components an ordinary app expects from a design system, row by row, and a gallery that lists a design
system's answers to it: a live specimen for each row it covers, or the reason it leaves the row out. For design systems
built on [ui_core](https://pub.dev/packages/ui_core); it depends on Flutter alone.

```yaml
dependencies:
  ui_core_inventory: ^1.0.0
```

```dart
import 'package:ui_core_inventory/ui_core_inventory.dart';
```

An app built on a design system does not need it, except to show the system's gallery: a design system's packages
re-export it from their parts library.

## A design system's inventory

`RawInventoryRow` is the checklist: every row has an `id`, a `group` (`RawInventoryRow.groups`: Actions, Inputs,
Navigation, Containers, Overlays, Feedback, Charts), a `name`, the references it is drawn from (`refs`) and, for a
behaviour every system must answer, what it does (`behaviour`). `RawInventoryRow.all` lists them in order, and
`RawInventoryRow.byId` finds one.

A design system answers each row with a `RawInventoryEntry`:

```dart
final inventory = RawInventory(
  look: 'Mine',
  entries: [
    RawInventoryEntry.present(
      RawInventoryRow.button.id,
      (context) => MyButton(onPressed: () {}, child: const Text('Save')),
    ),
    RawInventoryEntry.absent(
      RawInventoryRow.floatingActionButton.id,
      'A floating action button is Material vocabulary',
    ),
    // ...every other row.
  ],
);
```

`inventory.problems` names each row left unanswered, answered twice, answered both ways, or put off with a to-do
instead of a reason; `inventory.verify()` throws a `RawInventoryError` listing them, so a design system's test keeps
its inventory whole:

```dart
test('every row is answered', () => inventory.verify());
```

## The gallery

`RawInventoryGallery` lists the answers group by group, each specimen live, each absent row with its reason. It paints
plain text by default; `groupBuilder` draws a group's heading (with how many of its rows are present) and
`rowBuilder` a row, in the design system's own look. `behaviourOnly` keeps the behaviour rows alone.

```dart
RawInventoryGallery(
  inventory: inventory,
  groupBuilder: (context, group, present, total) => MyHeading('$group $present/$total'),
)
```

## Versions

ui_core_inventory follows semantic versioning: from 1.0.0 a breaking change waits for the next major release, a minor release
adds (a new row is a minor release, and `verify` then names it until a design system answers it), and a patch never
changes the API. It needs Flutter 3.47 or later (Dart 3.13). Its names moved here from
`package:ui_core/inventory.dart` in ui_core 3.0.0, unchanged.
