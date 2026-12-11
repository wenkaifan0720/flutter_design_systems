import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          PixelChatBubble(
            side: PixelChatSide.incoming,
            text: 'Are we still on for tonight?',
            position: PixelChatRunPosition.first,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 1),
          ),
          PixelChatBubble(
            side: PixelChatSide.incoming,
            text: 'I booked the table for six.',
            position: PixelChatRunPosition.last,
            sender: 'Ana',
            time: DateTime(2026, 11, 12, 18, 2),
          ),
          const PixelGapY(4),
          PixelChatBubble(
            side: PixelChatSide.outgoing,
            text: 'Yes, see you at six',
            position: PixelChatRunPosition.first,
            time: DateTime(2026, 11, 12, 18, 4),
            status: PixelChatStatus.read,
          ),
          PixelChatBubble(
            side: PixelChatSide.outgoing,
            text: "I'll bring the tickets",
            position: PixelChatRunPosition.last,
            time: DateTime(2026, 11, 12, 18, 5),
            status: sent ? PixelChatStatus.sent : PixelChatStatus.failed,
            onRetry: () => setState(() => sent = true),
          ),
        ],
      ),
    ),
  );
}
