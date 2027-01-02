import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveMessageBubble(
            text: Text('Are we still on for tonight?'),
            semanticText: 'Are we still on for tonight?',
            side: ExpressiveMessageSide.incoming,
            position: ExpressiveMessagePosition.first,
            author: const Text('Ana'),
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          ExpressiveMessageBubble(
            text: Text('I booked the table for six.'),
            semanticText: 'I booked the table for six.',
            side: ExpressiveMessageSide.incoming,
            position: ExpressiveMessagePosition.last,
            author: const Text('Ana'),
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const SizedBox(height: 8),
          ExpressiveMessageBubble(
            text: Text('Yes, see you at six'),
            semanticText: 'Yes, see you at six',
            side: ExpressiveMessageSide.outgoing,
            position: ExpressiveMessagePosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: ExpressiveMessageStatus.read,
          ),
          ExpressiveMessageBubble(
            text: Text("I'll bring the tickets"),
            semanticText: "I'll bring the tickets",
            side: ExpressiveMessageSide.outgoing,
            position: ExpressiveMessagePosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent
                ? ExpressiveMessageStatus.sent
                : ExpressiveMessageStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}
