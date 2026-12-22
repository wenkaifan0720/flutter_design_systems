import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
    child: SizedBox(
      height: 220,
      child: GlassList(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GlassListSection(
                header: const Text('Delivery'),
                children: [
                  for (final option in ['Email', 'Post'])
                    GlassListRow(
                      title: Text(option),
                      accessory: channel == option
                          ? GlassRowAccessory.checkmark
                          : GlassRowAccessory.none,
                      onTap: () => setState(() => channel = option),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: GlassListSection.marginOf(context),
                child: Text('Deliver by $channel'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
