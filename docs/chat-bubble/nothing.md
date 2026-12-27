# Chat bubble in Nothing OS

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/nothing.md) for a list of conversations.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/nothing.md) for events that are not messages.
- [Arriving text](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/nothing.md) for words that are still being written.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Read a conversation

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
          NothingChatBubble(
            side: NothingChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: NothingChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          NothingChatBubble(
            side: NothingChatSide.incoming,
            text: 'I booked the table for six.',
            position: NothingChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          NothingChatBubble(
            side: NothingChatSide.outgoing,
            text: 'Yes, see you at six',
            position: NothingChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: NothingChatStatus.read,
          ),
          NothingChatBubble(
            side: NothingChatSide.outgoing,
            text: "I'll bring the tickets",
            position: NothingChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? NothingChatStatus.sent : NothingChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: ReadConversation()),
  ),
);
```

## Parameters

- `side`: Whether the message was received or sent.
- `text`: The text of the message.
- `position`: The message's place among several from one sender: single, first, middle or last.
- `sender`: The sender's name, above their first message.
- `time`: When it was sent, under the last message.
- `status`: Whether your message is being sent, has arrived, was read or has failed.
- `onRetry`: Called when someone presses Try again on a failed message.
- `alwaysUse24HourFormat`: Whether to use the 24-hour format. Null follows the device.

API: [NothingChatBubble](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingChatBubble-class.html)

## Shared behaviour

- **Keyboard and focus.** Each message opens its menu from the keyboard with Shift+F10 or the Menu key; Escape closes it.
- **Screen readers.** Each message is one sentence: who sent it, the words, the time, and for your own its status, such as "You, See you at six, 6:02 PM, Read". A message that was not sent offers Try again as an action.
- **Direction and type.** In right-to-left text your messages sit on the left and others' on the right. At 200% text the bubbles grow and wrap; none is wider than about four fifths of the thread.
