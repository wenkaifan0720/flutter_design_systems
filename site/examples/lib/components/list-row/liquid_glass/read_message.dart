import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
    child: SizedBox(
      height: 110,
      child: GlassList(
        children: [
          GlassListSection(
            children: [
              GlassListRow(
                title: const Text('Route change'),
                subtitle: Text(read ? 'Read' : 'Unread'),
                accessory: GlassRowAccessory.chevron,
                onTap: () => setState(() => read = !read),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
