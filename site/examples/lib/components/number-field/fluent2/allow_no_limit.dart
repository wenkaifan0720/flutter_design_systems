import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class AllowNoLimit extends StatefulWidget {
  const AllowNoLimit({super.key});

  @override
  State<AllowNoLimit> createState() => _AllowNoLimitState();
}

class _AllowNoLimitState extends State<AllowNoLimit> {
  num? guests = 2;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2SpinButton(
          semanticLabel: 'Most guests',
          hintText: 'No limit',
          min: 1,
          value: guests,
          onChanged: (value) => setState(() => guests = value),
          onClear: () => setState(() => guests = null),
        ),
        const SizedBox(height: 12),
        Text(
          guests == null
              ? 'Any number of guests can come'
              : 'At most $guests guests can come',
        ),
      ],
    ),
  );
}
