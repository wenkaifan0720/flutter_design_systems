import 'package:civic_ui/civic_ui.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});
  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  int unread = 3;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicBadge(
        count: unread,
        noun: 'message',
        nouns: 'messages',
        child: const Text('Inbox'),
      ),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        alignment: WrapAlignment.center,
        children: [
          CivicButton.secondary(
            expand: false,
            onPressed: unread == 0 ? null : () => setState(() => unread--),
            child: const Text('Mark one read'),
          ),
          CivicButton.secondary(
            expand: false,
            onPressed: unread == 0 ? () => setState(() => unread = 3) : null,
            child: const Text('Reset inbox'),
          ),
        ],
      ),
    ],
  );
}
