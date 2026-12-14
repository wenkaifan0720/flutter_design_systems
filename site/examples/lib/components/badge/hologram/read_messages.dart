import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class ReadMessages extends StatefulWidget {
  const ReadMessages({super.key});

  @override
  State<ReadMessages> createState() => _ReadMessagesState();
}

class _ReadMessagesState extends State<ReadMessages> {
  int unread = 3;

  @override
  Widget build(BuildContext context) {
    // The glyph grows with the reader's text, as the count on it does.
    final inbox = Icon(
      LucideIcons.inbox,
      size: MediaQuery.textScalerOf(context).scale(24),
      semanticLabel: unread == 0 ? 'Inbox, no unread messages' : 'Inbox',
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // No count, no badge: a dot would still say something is unread.
          if (unread == 0)
            inbox
          else
            HologramBadge(
              label: '$unread',
              semanticLabel: '$unread unread',
              child: inbox,
            ),
          const SizedBox(height: 12),
          HologramButton(
            onPressed: () =>
                setState(() => unread = unread == 0 ? 3 : unread - 1),
            child: Text(unread == 0 ? 'Reset inbox' : 'Mark one read'),
          ),
        ],
      ),
    );
  }
}
