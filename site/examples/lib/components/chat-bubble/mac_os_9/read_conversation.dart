import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9ChatBubble(
            side: MacOs9ChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: MacOs9ChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          MacOs9ChatBubble(
            side: MacOs9ChatSide.incoming,
            text: 'I booked the table for six.',
            position: MacOs9ChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          MacOs9ChatBubble(
            side: MacOs9ChatSide.outgoing,
            text: 'Yes, see you at six',
            position: MacOs9ChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: MacOs9ChatStatus.read,
          ),
          MacOs9ChatBubble(
            side: MacOs9ChatSide.outgoing,
            text: "I'll bring the tickets",
            position: MacOs9ChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? MacOs9ChatStatus.sent : MacOs9ChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}
