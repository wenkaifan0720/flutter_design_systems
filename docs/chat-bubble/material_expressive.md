# Chat bubble in Material 3 Expressive

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/material_expressive.md) for a list of conversations.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/material_expressive.md) for events that are not messages.
- [Arriving text](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/material_expressive.md) for words that are still being written.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Read a conversation

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ReadConversation extends StatefulWidget {
  const ReadConversation({super.key});

  @override
  State<ReadConversation> createState() => _ReadConversationState();
}

class _ReadConversationState extends State<ReadConversation> {
  // Whether the message that was not sent went on a second try.
  var sent = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        ExpressiveMessageBubble(
          text: Text('Are we still on for tonight?'),
          semanticText: 'Are we still on for tonight?',
          side: ExpressiveMessageSide.incoming,
          position: ExpressiveMessagePosition.first,
          author: const Text('Ana'),
          time: DateTime(2026, 11, 12, 18, 1),
        ),
        ExpressiveMessageBubble(
          text: Text('I booked the table for six.'),
          semanticText: 'I booked the table for six.',
          side: ExpressiveMessageSide.incoming,
          position: ExpressiveMessagePosition.last,
          author: const Text('Ana'),
          time: DateTime(2026, 11, 12, 18, 2),
        ),
        const SizedBox(height: 8),
        ExpressiveMessageBubble(
          text: Text('Yes, see you at six'),
          semanticText: 'Yes, see you at six',
          side: ExpressiveMessageSide.outgoing,
          position: ExpressiveMessagePosition.first,
          time: DateTime(2026, 11, 12, 18, 4),
          status: ExpressiveMessageStatus.read,
        ),
        ExpressiveMessageBubble(
          text: Text("I'll bring the tickets"),
          semanticText: "I'll bring the tickets",
          side: ExpressiveMessageSide.outgoing,
          position: ExpressiveMessagePosition.last,
          time: DateTime(2026, 11, 12, 18, 5),
          status: sent
              ? ExpressiveMessageStatus.sent
              : ExpressiveMessageStatus.failed,
          onRetry: () => setState(() => sent = true),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ReadConversation()),
  ),
);
```

## Parameters

- `text`: The message, as a widget; semanticText is what a screen reader hears.
- `side`: Incoming (at the start) or outgoing (at the end).
- `position`: Its place in a run from one sender: single, first, middle or last.
- `author`: The sender's name, over the first incoming message of a run.
- `time`: When it was sent, under the last of a run.
- `status`: What became of an outgoing message: sending, sent, read or failed.
- `onRetry`: Adds Try again to a message that was not sent.

API: [ExpressiveMessageBubble](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveMessageBubble-class.html)

## Shared behaviour

- **Keyboard and focus.** Each message opens its menu from the keyboard with Shift+F10 or the Menu key; Escape closes it.
- **Screen readers.** Each message is one sentence: who sent it, the words, the time, and for your own its status, such as "You, See you at six, 6:02 PM, Read". A message that was not sent offers Try again as an action.
- **Direction and type.** In right-to-left text your messages sit on the left and others' on the right. At 200% text the bubbles grow and wrap; none is wider than about four fifths of the thread.
