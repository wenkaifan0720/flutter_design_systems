import 'package:flutter/widgets.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

/// The parts are the same plastic: one plate of parts by night and by day,
/// side by side (`#/material`). Press and drag them.
class MaterialSheet extends StatelessWidget {
  const MaterialSheet({super.key});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(24),
    child: Wrap(
      spacing: 18,
      runSpacing: 18,
      children: [
        for (final b in [Brightness.dark, Brightness.light])
          PolariscopeHost(
            brightness: b,
            child: const SizedBox(width: 583, child: _Plate()),
          ),
      ],
    ),
  );
}

class _Plate extends StatefulWidget {
  const _Plate();

  @override
  State<_Plate> createState() => _PlateState();
}

class _PlateState extends State<_Plate> {
  String _repeat = 'weekdays';
  double _quiet = 0.33;
  bool _silence = true;
  bool _favourite = true;
  late final TextEditingController _title = TextEditingController(
    text: 'Quiet hours',
  );

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PolariscopeCard(
    padding: const EdgeInsets.all(22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            PolariscopeButton.primary(
              icon: const PolariscopeIcon(PolariscopeIcons.check),
              onPressed: () {},
              child: const Text('Save schedule'),
            ),
            PolariscopeButton(onPressed: () {}, child: const Text('Export')),
            PolariscopeIconButton(
              icon: const PolariscopeIcon(PolariscopeIcons.bookmark),
              semanticLabel: 'Save',
              onPressed: () {},
            ),
          ],
        ),
        const SizedBox(height: 16),
        PolariscopeSegmented<String>(
          expanded: true,
          semanticLabel: 'Repeat',
          options: const [
            PolariscopeToggleOption(value: 'daily', label: 'Daily'),
            PolariscopeToggleOption(value: 'weekdays', label: 'Weekdays'),
            PolariscopeToggleOption(value: 'custom', label: 'Custom'),
          ],
          value: _repeat,
          onChanged: (v) => setState(() => _repeat = v),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: 330,
          child: PolariscopeSlider(
            value: _quiet,
            semanticLabel: 'Quiet from',
            onChanged: (v) => setState(() => _quiet = v),
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            PolariscopeSwitch(
              value: _silence,
              onChanged: (v) => setState(() => _silence = v),
              label: const Text('Silence calls'),
            ),
            PolariscopeCheckbox(
              value: _favourite,
              onChanged: (v) => setState(() => _favourite = v ?? false),
              label: const Text('Favourites'),
            ),
            const PolariscopeChip(
              label: 'Ready',
              icon: PolariscopeIcon(PolariscopeIcons.success),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: 330,
          child: PolariscopeTextField(label: 'Title', controller: _title),
        ),
      ],
    ),
  );
}
