import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeChatBubble(
            side: PolariscopeChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: PolariscopeChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          PolariscopeChatBubble(
            side: PolariscopeChatSide.incoming,
            text: 'I booked the table for six.',
            position: PolariscopeChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          PolariscopeChatBubble(
            side: PolariscopeChatSide.outgoing,
            text: 'Yes, see you at six',
            position: PolariscopeChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: PolariscopeChatStatus.read,
          ),
          PolariscopeChatBubble(
            side: PolariscopeChatSide.outgoing,
            text: "I'll bring the tickets",
            position: PolariscopeChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent
                ? PolariscopeChatStatus.sent
                : PolariscopeChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}
