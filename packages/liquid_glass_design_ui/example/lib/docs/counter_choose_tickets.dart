import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ChooseTickets extends StatefulWidget {
  const ChooseTickets({super.key});

  @override
  State<ChooseTickets> createState() => _ChooseTicketsState();
}

class _ChooseTicketsState extends State<ChooseTickets> {
  int tickets = 2;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          const Text('Tickets'),
          GlassCounter(value: tickets),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          const Text('To pay'),
          GlassCounter(value: tickets * 14, format: (euros) => '€$euros'),
        ],
      ),
      const SizedBox(height: 12),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          GlassButton(
            onPressed: tickets == 1 ? null : () => setState(() => tickets--),
            child: const Text('Fewer'),
          ),
          GlassButton(
            onPressed: () => setState(() => tickets++),
            child: const Text('More'),
          ),
        ],
      ),
    ],
  );
}
