import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class StartList extends StatefulWidget {
  const StartList({super.key});
  @override
  State<StartList> createState() => _StartListState();
}

class _StartListState extends State<StartList> {
  bool added = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: added
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('A Field Guide'),
                const SizedBox(height: 12),
                MacOs9Button(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : MacOs9StatusView(
              picture: const MacOs9Icon(MacOs9Icons.inbox),
              title: const Text('No books yet'),
              message: const Text('Books you save will appear here.'),
              actions: [
                MacOs9Button(
                  onPressed: () => setState(() => added = true),
                  child: const Text('Add book'),
                ),
              ],
            ),
    ),
  );
}
