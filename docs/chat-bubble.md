# Chat bubble

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other.

**Use instead:**

- [List row](https://wenkaifan0720.github.io/flutter_design_systems/docs/list-row.md) for a list of conversations.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline.md) for events that are not messages.
- [Arriving text](https://wenkaifan0720.github.io/flutter_design_systems/docs/arriving-text.md) for words that are still being written.

The code and the parameters below are those of [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md), package [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. The same page in another look: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/one_ui.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/chat-bubble/cupertino.md).

## Read a conversation

```dart
import 'package:flutter/services.dart';
import 'package:appliance_ui/appliance_ui.dart';

typedef _Message = ({
  int id,
  String? sender,
  String text,
  DateTime time,
  RawChatStatus? status,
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
      status: RawChatStatus.read,
    ),
    (
      id: 4,
      sender: null,
      text: "I'll bring the snacks.",
      time: DateTime(2026, 12, 10, 18, 3),
      status: RawChatStatus.failed,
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
                status: RawChatStatus.sent,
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
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, message) in _thread.indexed)
              ApplianceContextMenu(
                key: ValueKey(message.id),
                entries: [
                  RawMenuEntry(
                    label: 'Copy',
                    onPressed: () =>
                        Clipboard.setData(ClipboardData(text: message.text)),
                  ),
                  RawMenuEntry(label: 'Reply', onPressed: () {}),
                  if (message.status == RawChatStatus.failed)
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
                child: ApplianceMessageBubble(
                  side: message.sender == null
                      ? RawChatSide.outgoing
                      : RawChatSide.incoming,
                  text: message.text,
                  position: positions[i],
                  sender: message.sender,
                  time: message.time,
                  status: message.status,
                  onRetry: message.status == RawChatStatus.failed
                      ? () => _retry(message)
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

void main() => runApp(
  const ApplianceApp(
    home: Center(child: ReadConversation()),
  ),
);
```

## Parameters

- `side`: Whose message: incoming at the start, outgoing (yours) at the end; mirrored right to left.
- `text`: The words.
- `position`: Where it stands in a run from one sender, from RawChatMessage.runPositionsOf: a run's messages sit close together.
- `sender`: Who sent an incoming message, over the first of a run.
- `time`: When it was sent, under the last of a run, in the reader's clock.
- `status`: For yours: sending, sent, delivered, read or failed, drawn in words.
- `onRetry`: Called by Try again on a message that failed.
- `ApplianceContextMenu`: Wraps a bubble: a long press, a right click, Shift+F10 or the Menu key opens its menu of RawMenuEntry rows (Copy, Reply, Delete, Try again).

API: [ApplianceMessageBubble](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceMessageBubble-class.html)

## Shared behaviour

- **Keyboard and focus.** Each message opens its menu from the keyboard with Shift+F10 or the Menu key; Escape closes it.
- **Screen readers.** Each message is one sentence: who sent it, the words, the time, and for your own its status, such as "You, See you at six, 6:02 PM, Read". A message that was not sent offers Try again as an action.
- **Direction and type.** In right-to-left text your messages sit on the left and others' on the right. At 200% text the bubbles grow and wrap; none is wider than about four fifths of the thread.
