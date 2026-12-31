import 'package:ant_design_ui/ant_design_ui.dart';

class ChooseChannel extends StatefulWidget {
  const ChooseChannel({super.key});

  @override
  State<ChooseChannel> createState() => _ChooseChannelState();
}

class _ChooseChannelState extends State<ChooseChannel> {
  String channel = 'Email';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AntList(
            bordered: true,
            header: const Text('Delivery'),
            children: [
              AntListItem(
                title: const Text('Email'),
                isSelected: channel == 'Email',
                arrow: false,
                onPressed: () => setState(() => channel = 'Email'),
              ),
              AntListItem(
                title: const Text('Post'),
                isSelected: channel == 'Post',
                arrow: false,
                onPressed: () => setState(() => channel = 'Post'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Deliver by $channel'),
        ],
      ),
    ),
  );
}
