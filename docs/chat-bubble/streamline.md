# Chat bubble in Streamline

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/streamline.md) for a list of conversations.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/streamline.md) for events that are not messages.
- [Arriving text](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/streamline.md) for words that are still being written.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Read a conversation

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          StreamlineChatBubble(
            side: StreamlineChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: StreamlineChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          StreamlineChatBubble(
            side: StreamlineChatSide.incoming,
            text: 'I booked the table for six.',
            position: StreamlineChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          StreamlineChatBubble(
            side: StreamlineChatSide.outgoing,
            text: 'Yes, see you at six',
            position: StreamlineChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: StreamlineChatStatus.read,
          ),
          StreamlineChatBubble(
            side: StreamlineChatSide.outgoing,
            text: "I'll bring the tickets",
            position: StreamlineChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent
                ? StreamlineChatStatus.sent
                : StreamlineChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: ReadConversation()),
  ),
);
```

## Parameters

- `side`: Whose message it is.
- `text`: The message.
- `position`: Where it falls in a run from one sender: the first has the sender's name over it, the last the time under it.
- `sender`: Who sent an incoming message.
- `time`: When it was sent.
- `status`: Where a message you sent stands.
- `onRetry`: Sends a failed message again.
- `alwaysUse24HourFormat`: Whether times read 24-hour; the platform's setting when null.

API: [StreamlineChatBubble](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineChatBubble-class.html)

## Shared behaviour

- **Keyboard and focus.** Each message opens its menu from the keyboard with Shift+F10 or the Menu key; Escape closes it.
- **Screen readers.** Each message is one sentence: who sent it, the words, the time, and for your own its status, such as "You, See you at six, 6:02 PM, Read". A message that was not sent offers Try again as an action.
- **Direction and type.** In right-to-left text your messages sit on the left and others' on the right. At 200% text the bubbles grow and wrap; none is wider than about four fifths of the thread.
