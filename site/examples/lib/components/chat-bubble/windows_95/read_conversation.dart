import 'package:windows_95_ui/windows_95_ui.dart';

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
          Win95ChatBubble(
            side: Win95ChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: Win95ChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          Win95ChatBubble(
            side: Win95ChatSide.incoming,
            text: 'I booked the table for six.',
            position: Win95ChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          Win95ChatBubble(
            side: Win95ChatSide.outgoing,
            text: 'Yes, see you at six',
            position: Win95ChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: Win95ChatStatus.read,
          ),
          Win95ChatBubble(
            side: Win95ChatSide.outgoing,
            text: "I'll bring the tickets",
            position: Win95ChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? Win95ChatStatus.sent : Win95ChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}
