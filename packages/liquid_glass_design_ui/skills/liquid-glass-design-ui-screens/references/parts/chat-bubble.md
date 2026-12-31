# Chat bubble: `GlassChatBubble`

A chat bubble holds one message of a conversation, on the side of the person who sent it.

**Use it** for messages people write to each other, and for what a person and an assistant say.

**Use instead:**

- [`GlassListRow`](list-row.md) for a list of conversations.
- [`GlassTimeline`](timeline.md) for events that are not messages.
- [`GlassArrivingText`](arriving-text.md) for words that are still being written.

## How it is made

`GlassChatBubble(…)`

- `required RawChatSide side`: Who sent it: someone else, or the app's user.
- `required String text`: The text, which a screen reader reads; `child` can show something else in its place.
- `Widget? child`: What the bubble holds instead of `text`, such as a photograph's description with a picture.
- `RawChatRunPosition position = RawChatRunPosition.single`: Where it sits in a run of one sender's messages.
- `String? sender`: Who sent a message that came in, for a screen reader.
- `DateTime? time`: When it was sent, for a screen reader.
- `RawChatStatus? status`: What became of a message I sent; shown under the last of a run.
- `VoidCallback? onRetry`: Sends a message that failed again, from the red mark beside it.
- `VoidCallback? onPressed`: Called after a tap, Enter or Space.
- `List<GlassMenuItem>? menu`: What can be done with it, in a `GlassContextMenu`.
- `String? semanticLabel`: The sentence a screen reader hears instead of the one made of the sender, `text`, the time and the status.
- `Brightness? brightness`: Light or dark; null follows the platform.

## Its pieces

`GlassMenuItem(…)`

- `required String label`: What the row says, and what a screen reader says; null for a divider and for `GlassMenuItem.icons`.
- `String? subtitle`: A second line under the `label`, smaller and grey, as an iOS menu's subtitle: what the row stands for now, such as how many filters are on.
- `Widget? icon`: Comes before the `label`.
- `required VoidCallback? onPressed`: Called when the row is chosen, once the menu has begun to close; see `closeOnActivate`.
- `bool isDestructiveAction = false`: Whether it destroys something: it is red in the iOS menu; a desktop's menu draws it as any row, as a Mac does.
- `bool? checked`: Whether it is on, for a row that toggles: a check before it, and a screen reader hears it checked.
- `MenuSerializableShortcut? shortcut`: Its keys, which a desktop's menu shows at its end ("⌘ R" on a Mac).
- `bool closeOnActivate = true`: Whether the menu closes as the row is chosen.

`GlassMenuItem.submenu(…)`: A row named `label` that opens `items`: over a phone's menu, under a heading of the same name; on a wider screen and on a desktop, beside the row. Also takes `required List<GlassMenuItem> items`. Without `onPressed`, `isDestructiveAction`, `checked`, `shortcut`, `closeOnActivate`.

`GlassMenuItem.icons(…)`: The `items` side by side, by their icons, as the few that a menu is opened for most. Also takes `List<GlassMenuItem> items`. Without `label`, `subtitle`, `icon`, `onPressed`, `isDestructiveAction`, `checked`, `shortcut`, `closeOnActivate`.

`GlassMenuItem.heading(…)`: What the rows after it have in common, small and grey over them, up to the next heading or divider. Without `subtitle`, `icon`, `onPressed`, `isDestructiveAction`, `checked`, `shortcut`, `closeOnActivate`.

`GlassMenuItem.divider(…)`: A line that sets the rows before it apart from the rows after it. Without `label`, `subtitle`, `icon`, `onPressed`, `isDestructiveAction`, `checked`, `shortcut`, `closeOnActivate`.

Used with it: [`GlassButton`](icon-button.md).

## Read a conversation

Ana sends two messages, then you reply twice. Your second reply was not sent and offers Try again. In some design systems the example also has a menu on each message, which opens with a long press or a right click: Copy, Reply, Delete, and Try again for the one that failed.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassChatBubble(
          side: RawChatSide.incoming,
          text: 'Are we still on for tonight?',
          position: RawChatRunPosition.first,
          sender: 'Ana',
          time: DateTime(2026, 11, 12, 18, 1),
        ),
        GlassChatBubble(
          side: RawChatSide.incoming,
          text: 'I booked the table for six.',
          position: RawChatRunPosition.last,
          sender: 'Ana',
          time: DateTime(2026, 11, 12, 18, 2),
        ),
        const SizedBox(height: 8),
        GlassChatBubble(
          side: RawChatSide.outgoing,
          text: 'Yes, see you at six',
          position: RawChatRunPosition.first,
          time: DateTime(2026, 11, 12, 18, 4),
          status: RawChatStatus.read,
        ),
        GlassChatBubble(
          side: RawChatSide.outgoing,
          text: "I'll bring the tickets",
          position: RawChatRunPosition.last,
          time: DateTime(2026, 11, 12, 18, 5),
          status: sent ? RawChatStatus.sent : RawChatStatus.failed,
          onRetry: () => setState(() => sent = true),
        ),
      ],
    ),
  );
}
```

## Compare answers

An answer from an assistant keeps its earlier versions. Try again adds one and shows it, and the arrows under the message go between them. Your app decides what a version is; the row is a few buttons and a text.

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
          GlassChatBubble(
            side: RawChatSide.outgoing,
            text: 'Which train do I take on Friday?',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          const SizedBox(height: 8),
          GlassChatBubble(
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
              GlassButton.round(
                icon: const Icon(CupertinoIcons.chevron_back),
                semanticLabel: 'Previous answer',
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
              GlassButton.round(
                icon: const Icon(CupertinoIcons.chevron_forward),
                semanticLabel: 'Next answer',
                onPressed: shown == count - 1
                    ? null
                    : () => setState(() => shown++),
              ),
              GlassButton.plain(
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
