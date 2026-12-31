# Chat bubble: `BrutalMessageBubble`

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [`BrutalListTile`](list-row.md) for a list of conversations.
- [`BrutalTimeline`](timeline.md) for events that are not messages.
- [`BrutalArrivingText`](arriving-text.md) for words that are still being written.

## How it is made

`BrutalMessageBubble(…)`

- `required RawChatSide side`: Who sent it.
- `required String text`: The text.
- `Widget? child`: The content instead of `text`, such as a photo.
- `RawChatRunPosition position = RawChatRunPosition.single`: Where it is among several from the same person.
- `String? sender`: The name above the first of several that came in.
- `DateTime? time`: When it was sent, shown below the last of several.
- `RawChatStatus? status`: What became of a message of the user, such as sent or read.
- `VoidCallback? onRetry`: Sends a failed message again; null shows no button.

## Its pieces

`BrutalMenuItem(…)`

- `required Widget label`: The label.
- `required VoidCallback? onPressed`: Called when the item is chosen; null disables it.
- `Widget? icon`: An icon before the label.
- `bool? checked`: Whether the item is the current choice; its text is then bold, with a mark at the end.
- `String? shortcut`: The shortcut shown at the end, as a text such as `⌘S`.
- `MenuSerializableShortcut? activator`: The shortcut shown at the end when there is no `shortcut`, as the platform writes it: `⌘S` on a Mac and `Ctrl+S` elsewhere.
- `bool isDestructiveAction = false`: Whether the item destroys something.

Used with it: [`BrutalButton`](button.md), [`BrutalContextMenu`](over-the-page.md), [`BrutalIconButton`](icon-button.md).

## Read a conversation

Ana sends two messages, then you reply twice. Your second reply was not sent and offers Try again. In some design systems the example also has a menu on each message, which opens with a long press or a right click: Copy, Reply, Delete, and Try again for the one that failed.

```dart
import 'package:flutter/services.dart';
import 'package:brutal_ui/brutal_ui.dart';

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
              BrutalContextMenu(
                key: ValueKey(message.id),
                items: [
                  BrutalMenuItem(
                    label: Text('Copy'),
                    onPressed: () =>
                        Clipboard.setData(ClipboardData(text: message.text)),
                  ),
                  BrutalMenuItem(label: Text('Reply'), onPressed: () {}),
                  if (message.status == RawChatStatus.failed)
                    BrutalMenuItem(
                      label: Text('Try again'),
                      onPressed: () => _retry(message),
                    ),
                  BrutalMenuItem(
                    label: Text('Delete'),
                    onPressed: () => _delete(message),
                    isDestructiveAction: true,
                  ),
                ],
                child: BrutalMessageBubble(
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
```

## Compare answers

An answer from an assistant keeps its earlier versions. Try again adds one and shows it, and the arrows under the message go between them. Your app decides what a version is; the row is a few buttons and a text.

```dart
import 'package:brutal_ui/brutal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CompareAnswers extends StatefulWidget {
  const CompareAnswers({super.key});

  @override
  State<CompareAnswers> createState() => _CompareAnswersState();
}

class _CompareAnswersState extends State<CompareAnswers> {
  // Your app asks its assistant; here the next answer is ready.
  static const _answers = [
    'Take the 9:40 train. You are there by noon, with one change.',
    'The 10:15 train is direct. It arrives at 12:30.',
    'Leave at 8:55 for the quietest train. You arrive at 11:20.',
  ];

  // How many answers there are, and which one shows.
  var count = 2;
  var shown = 1;

  void tryAgain() => setState(() => shown = count++);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BrutalMessageBubble(
            side: RawChatSide.outgoing,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          BrutalMessageBubble(
            side: RawChatSide.incoming,
            text: _answers[shown % _answers.length],
            sender: 'Assistant',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              BrutalIconButton.plain(
                icon: const Icon(LucideIcons.chevronLeftDir),
                tooltip: 'Previous answer',
                onPressed: shown == 0 ? null : () => setState(() => shown--),
              ),
              // A screen reader hears it whenever it changes.
              Semantics(
                liveRegion: true,
                child: Text(
                  '${shown + 1} of $count',
                  semanticsLabel: 'Answer ${shown + 1} of $count',
                ),
              ),
              BrutalIconButton.plain(
                icon: const Icon(LucideIcons.chevronRightDir),
                tooltip: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              BrutalButton.text(
                onPressed: tryAgain,
                child: const Text('Try again'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```
