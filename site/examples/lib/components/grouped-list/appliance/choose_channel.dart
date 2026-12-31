import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceListGroup(
            header: Text('Delivery'),
            children: [
              ApplianceListTile(
                title: Text('Email'),
                selected: channel == 'Email',
                showChevron: false,
                onTap: () => setState(() => channel = 'Email'),
              ),
              ApplianceListTile(
                title: Text('Post'),
                selected: channel == 'Post',
                showChevron: false,
                onTap: () => setState(() => channel = 'Post'),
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
