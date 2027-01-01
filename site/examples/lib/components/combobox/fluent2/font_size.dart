import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class FontSize extends StatefulWidget {
  const FontSize({super.key});

  @override
  State<FontSize> createState() => _FontSizeState();
}

class _FontSizeState extends State<FontSize> {
  static const sizes = [8, 9, 10, 10.5, 12, 14, 18, 24, 36];
  num size = 12;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2Combobox<num>(
          semanticLabel: 'Font size',
          options: [for (final size in sizes) Fluent2Option(size, '$size')],
          value: size,
          onChanged: (value) => setState(() => size = value),
          onCreate: (text) => switch (num.tryParse(text)) {
            final size? when size >= 1 && size <= 72 => size,
            _ => null,
          },
        ),
        const SizedBox(height: 12),
        Text('Field notes', style: TextStyle(fontSize: size.toDouble())),
      ],
    ),
  );
}
