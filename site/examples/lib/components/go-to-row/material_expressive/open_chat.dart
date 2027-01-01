import 'package:material_expressive_ui/material_expressive_ui.dart';

class OpenChat extends StatefulWidget {
  const OpenChat({super.key});

  @override
  State<OpenChat> createState() => _OpenChatState();
}

class _OpenChatState extends State<OpenChat> {
  // 600 messages, of which the last 40 are unread.
  static const count = 600, firstUnread = 560;
  static const _texts = [
    'Are we still on for tonight?',
    'I booked the table for six.',
    'Yes, see you there.',
    'The 9:40 train is full. Shall we take the next one, or drive and be there '
        'by noon?',
    'Let us drive.',
  ];

  final rows = RawListController(initialIndex: firstUnread);

  @override
  void dispose() {
    rows.dispose();
    super.dispose();
  }

  Widget message(BuildContext context, int index) {
    final bubble = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: ExpressiveMessageBubble(
        text: Text('${index + 1}. ${_texts[index % _texts.length]}'),
        side: index % 5 == 2
            ? ExpressiveMessageSide.outgoing
            : ExpressiveMessageSide.incoming,
      ),
    );
    if (index != firstUnread) return bubble;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('40 unread messages', textAlign: TextAlign.center),
        bubble,
      ],
    );
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      spacing: 12,
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              RawSliverList.builder(
                controller: rows,
                itemCount: count,
                itemBuilder: message,
              ),
            ],
          ),
        ),
        ListenableBuilder(
          listenable: rows,
          builder: (context, _) {
            final below = count - 1 - (rows.lastVisible ?? firstUnread);
            return ExpressiveOutlinedButton(
              onPressed: below == 0
                  ? null
                  : () => rows.show(
                      count - 1,
                      duration: const Duration(milliseconds: 400),
                    ),
              child: Text(
                below == 0 ? 'No more messages' : '$below more below',
              ),
            );
          },
        ),
      ],
    ),
  );
}
