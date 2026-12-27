# Chat bubble in Hologram

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row/hologram.md) for a list of conversations.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/hologram.md) for events that are not messages.
- [Arriving text](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text/hologram.md) for words that are still being written.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Read a conversation

A long press, a right click or the menu key opens a message's `HologramContextMenu`.

```dart
import 'package:flutter/services.dart';
import 'package:hologram_ui/hologram_ui.dart';

typedef _Message = ({
  int id,
  String? sender,
  String text,
  DateTime time,
  HologramChatStatus? status,
});

class ReadConversation extends StatefulWidget {
  const ReadConversation({super.key});

  @override
  State<ReadConversation> createState() => _ReadConversationState();
}

class _ReadConversationState extends State<ReadConversation> {
  var _thread = <_Message>[
    (
      id: 1,
      sender: 'Ana',
      text: 'Are we still on for tonight?',
      time: DateTime(2026, 12, 10, 17, 58),
      status: null,
    ),
    (
      id: 2,
      sender: 'Ana',
      text: 'I can bring the tent.',
      time: DateTime(2026, 12, 10, 17, 59),
      status: null,
    ),
    (
      id: 3,
      sender: null,
      text: 'Yes! See you at six.',
      time: DateTime(2026, 12, 10, 18, 2),
      status: HologramChatStatus.read,
    ),
    (
      id: 4,
      sender: null,
      text: "I'll bring the snacks.",
      time: DateTime(2026, 12, 10, 18, 3),
      status: HologramChatStatus.failed,
    ),
  ];

  void _retry(_Message message) => setState(
    () => _thread = [
      for (final m in _thread)
        m.id == message.id
            ? (
                id: m.id,
                sender: m.sender,
                text: m.text,
                time: m.time,
                status: HologramChatStatus.sent,
              )
            : m,
    ],
  );

  void _delete(_Message message) => setState(
    () => _thread = [
      for (final m in _thread)
        if (m.id != message.id) m,
    ],
  );

  @override
  Widget build(BuildContext context) {
    final positions = RawChatMessage.runPositionsOf(
      _thread,
      senderOf: (m) => m.sender,
      timeOf: (m) => m.time,
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, message) in _thread.indexed)
            HologramContextMenu(
              key: ValueKey(message.id),
              entries: [
                RawMenuEntry(
                  label: 'Copy',
                  onPressed: () =>
                      Clipboard.setData(ClipboardData(text: message.text)),
                ),
                RawMenuEntry(label: 'Reply', onPressed: () {}),
                if (message.status == HologramChatStatus.failed)
                  RawMenuEntry(
                    label: 'Try again',
                    onPressed: () => _retry(message),
                  ),
                RawMenuEntry(
                  label: 'Delete',
                  onPressed: () => _delete(message),
                  isDestructiveAction: true,
                ),
              ],
              child: HologramChatBubble(
                side: message.sender == null
                    ? HologramChatSide.outgoing
                    : HologramChatSide.incoming,
                text: message.text,
                position: positions[i],
                sender: message.sender,
                time: message.time,
                status: message.status,
                onRetry: message.status == HologramChatStatus.failed
                    ? () => _retry(message)
                    : null,
              ),
            ),
        ],
      ),
    );
  }
}

void main() => runApp(
  const HologramApp(
    home: Center(child: ReadConversation()),
  ),
);
```

## Parameters

- `side`: Whose it is: `HologramChatSide.incoming` or `outgoing`.
- `text`: Its words.
- `position`: Where it stands in its sender's run; `RawChatMessage.runPositionsOf` works them out.
- `sender`: Who sent it, over the first of their run.
- `time`: When it was sent, under the last of the run.
- `status`: How far it got: sent, delivered, read or failed.
- `onRetry`: Called by a failed message's try-again key.
- `style`: Overrides, over `HologramThemeData.chatBubbleStyle`.

API: [HologramChatBubble](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramChatBubble-class.html)

## Shared behaviour

- **Keyboard and focus.** Each message opens its menu from the keyboard with Shift+F10 or the Menu key; Escape closes it.
- **Screen readers.** Each message is one sentence: who sent it, the words, the time, and for your own its status, such as "You, See you at six, 6:02 PM, Read". A message that was not sent offers Try again as an action.
- **Direction and type.** In right-to-left text your messages sit on the left and others' on the right. At 200% text the bubbles grow and wrap; none is wider than about four fifths of the thread.
