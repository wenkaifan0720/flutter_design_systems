# Gauge

A gauge shows one reading between a lowest and a highest value, as on a dial.

**Use it** for a reading people check at a glance, such as the load of a server.

**Use instead:**

- [Meter](../meter/) for a small bar in a row or a card.
- [Dial picker](../dial-picker/) for a value people set.
- [Circular progress](../circular-progress/) for a task that is running.

## Check storage use

72 GB of 100 GB is in use. The dial is fine below 60 GB, a warning between 60 and 85 GB, and full above 85 GB. Free some space and the reading falls back into the fine zone.

## Shared behaviour

- **Keyboard and focus.** It takes no focus.
- **Screen readers.** It is read with its name and its value as your app writes it, such as "Storage, 72 GB".
- **Direction and type.** In right-to-left text the arc fills from the right. The value in the middle gets smaller where it doesn’t fit.
