# Chat bubble in One UI

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/one_ui.md) for a list of conversations.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/one_ui.md) for events that are not messages.
- [Arriving text](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/one_ui.md) for words that are still being written.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Read a conversation

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
          OneChatBubble(
            side: OneChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: OneChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          OneChatBubble(
            side: OneChatSide.incoming,
            text: 'I booked the table for six.',
            position: OneChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          OneChatBubble(
            side: OneChatSide.outgoing,
            text: 'Yes, see you at six',
            position: OneChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: OneChatStatus.read,
          ),
          OneChatBubble(
            side: OneChatSide.outgoing,
            text: "I'll bring the tickets",
            position: OneChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? OneChatStatus.sent : OneChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const OneApp(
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

API: [OneChatBubble](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneChatBubble-class.html)

## Shared behaviour

- **Keyboard and focus.** Each message opens its menu from the keyboard with Shift+F10 or the Menu key; Escape closes it.
- **Screen readers.** Each message is one sentence: who sent it, the words, the time, and for your own its status, such as "You, See you at six, 6:02 PM, Read". A message that was not sent offers Try again as an action.
- **Direction and type.** In right-to-left text your messages sit on the left and others' on the right. At 200% text the bubbles grow and wrap; none is wider than about four fifths of the thread.
