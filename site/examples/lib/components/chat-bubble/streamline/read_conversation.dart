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
