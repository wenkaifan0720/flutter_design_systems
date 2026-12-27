# Chat bubble in Retro Desktop

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/retro_desktop.md) for a list of conversations.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/retro_desktop.md) for events that are not messages.
- [Arriving text](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/retro_desktop.md) for words that are still being written.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Read a conversation

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
        RetroDesktopMessageBubble(
          text: 'Are we still on for tonight?',
          position: RawChatRunPosition.first,
          sender: 'Ana',
          time: DateTime(2026, 11, 12, 18, 1),
        ),
        RetroDesktopMessageBubble(
          text: 'I booked the table for six.',
          position: RawChatRunPosition.last,
          sender: 'Ana',
          time: DateTime(2026, 11, 12, 18, 2),
        ),
        const SizedBox(height: 8),
        RetroDesktopMessageBubble(
          text: 'Yes, see you at six',
          outgoing: true,
          position: RawChatRunPosition.first,
          time: DateTime(2026, 11, 12, 18, 4),
          status: RawChatStatus.read,
        ),
        RetroDesktopMessageBubble(
          text: "I'll bring the tickets",
          outgoing: true,
          position: RawChatRunPosition.last,
          time: DateTime(2026, 11, 12, 18, 5),
          status: sent ? RawChatStatus.sent : RawChatStatus.failed,
          onRetry: () => setState(() => sent = true),
        ),
      ],
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ReadConversation()),
  ),
);
```

## Parameters

- `text`: The message.
- `outgoing`: Whether it is yours: at the end of the line, in your colour.
- `position`: Its place in a run from one sender (RawChatRunPosition): single, first, middle or last.
- `sender`: The sender's name, over the first incoming message of a run.
- `time`: When it was sent, under the last of a run.
- `status`: What became of yours (RawChatStatus): sending, sent, delivered, read or failed.
- `onRetry`: Adds Try again to a message that was not sent.

API: [RetroDesktopMessageBubble](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopMessageBubble-class.html)

## Shared behaviour

- **Keyboard and focus.** Each message opens its menu from the keyboard with Shift+F10 or the Menu key; Escape closes it.
- **Screen readers.** Each message is one sentence: who sent it, the words, the time, and for your own its status, such as "You, See you at six, 6:02 PM, Read". A message that was not sent offers Try again as an action.
- **Direction and type.** In right-to-left text your messages sit on the left and others' on the right. At 200% text the bubbles grow and wrap; none is wider than about four fifths of the thread.
