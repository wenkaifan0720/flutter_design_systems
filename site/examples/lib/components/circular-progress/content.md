# Circular progress

Circular progress shows in a small space that a task is running.

**Use it** for a wait of unknown length, beside the thing that is busy.

**Use instead:**

- [Linear progress](../linear-progress/) when it is known how much is left.
- [Skeleton](../skeleton/) for a whole part of the page that is loading.
- [Gauge](../gauge/) for a reading that isn’t a task.

## Sync a folder

Start the folder sync. The example keeps it running until you choose Finish sync, so you can inspect the spinner at either text size.

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** Give it a name that says what is under way. With a value it is read as a percentage, without one as loading.
- **Motion.** With Reduce Motion it stands still.
- **Direction and type.** Where the wait is longer than a moment, put words beside it. They follow the reading direction and the text size.
