# Chat bubble in Backlit

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/backlit.md) for a list of conversations.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/backlit.md) for events that are not messages.
- [Arriving text](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/backlit.md) for words that are still being written.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Read a conversation

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitChatBubble(
            side: BacklitChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: BacklitChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          BacklitChatBubble(
            side: BacklitChatSide.incoming,
            text: 'I booked the table for six.',
            position: BacklitChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          BacklitChatBubble(
            side: BacklitChatSide.outgoing,
            text: 'Yes, see you at six',
            position: BacklitChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: BacklitChatStatus.read,
          ),
          BacklitChatBubble(
            side: BacklitChatSide.outgoing,
            text: "I'll bring the tickets",
            position: BacklitChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? BacklitChatStatus.sent : BacklitChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: ReadConversation()),
  ),
);
```

## Parameters

- `side`: Whose message it is.
- `text`: The message.
- `position`: Where it falls in a run from one sender.
- `sender`: Who sent it, over the first of their run.
- `time`: When it was sent, under the last of a run.
- `status`: Where a message you sent stands.
- `onRetry`: Sends a failed message again.
- `alwaysUse24HourFormat`: Whether times read 24-hour; the platform's way when null.

API: [BacklitChatBubble](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitChatBubble-class.html)

## Shared behaviour

- **Keyboard and focus.** Each message opens its menu from the keyboard with Shift+F10 or the Menu key; Escape closes it.
- **Screen readers.** Each message is one sentence: who sent it, the words, the time, and for your own its status, such as "You, See you at six, 6:02 PM, Read". A message that was not sent offers Try again as an action.
- **Direction and type.** In right-to-left text your messages sit on the left and others' on the right. At 200% text the bubbles grow and wrap; none is wider than about four fifths of the thread.
