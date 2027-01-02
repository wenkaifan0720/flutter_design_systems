import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class ReadMessage extends StatefulWidget {
  const ReadMessage({super.key});
  @override
  State<ReadMessage> createState() => _ReadMessageState();
}

class _ReadMessageState extends State<ReadMessage> {
  bool read = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: MacOs9ListTile(
      title: const Text('Route change'),
      description: Text(read ? 'Read' : 'Unread'),
      onPressed: () => setState(() => read = !read),
    ),
  );
}
