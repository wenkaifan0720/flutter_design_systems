import 'package:ledger_ui/ledger_ui.dart';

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
          LedgerSection(
            head: const LedgerHead(Text('Delivery')),
            child: LedgerRows(
              children: [
                LedgerRow(
                  title: Text('Email'),
                  selected: channel == 'Email',
                  onTap: () => setState(() => channel = 'Email'),
                ),
                LedgerRow(
                  title: Text('Post'),
                  selected: channel == 'Post',
                  onTap: () => setState(() => channel = 'Post'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text('Deliver by $channel'),
        ],
      ),
    ),
  );
}
