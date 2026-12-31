# Toast or snackbar

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [Banner](../banner/) for a message that stays.
- [Dialog](../dialog/) for a question that has to be answered.
- [Swap](../swap/) for an answer of a word or two, where it was made.

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

## Shared behaviour

- **Keyboard and focus.** A toast doesn’t take the focus. In most design systems F6 goes to the newest one, and Escape there closes it and goes back. A toast waits while the pointer or the focus is on it.
- **Screen readers.** Its words are read out as it appears. What it offers, such as Undo, has to be possible elsewhere too.
- **Direction and type.** Its words follow the reading direction and wrap.
