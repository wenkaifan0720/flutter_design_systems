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
