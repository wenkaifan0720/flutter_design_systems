import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class FormatNote extends StatefulWidget {
  const FormatNote({super.key});

  @override
  State<FormatNote> createState() => _FormatNoteState();
}

class _FormatNoteState extends State<FormatNote> {
  bool bold = false;
  bool italic = false;
  bool underline = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      GlassToolbar(
        semanticLabel: 'Text formatting',
        children: [
          GlassButtonGroup(
            items: [
              GlassBarItem(
                label: const Text(
                  'B',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                semanticLabel: bold ? 'Bold, on' : 'Bold',
                onPressed: () => setState(() => bold = !bold),
              ),
              GlassBarItem(
                label: const Text(
                  'I',
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
                semanticLabel: italic ? 'Italic, on' : 'Italic',
                onPressed: () => setState(() => italic = !italic),
              ),
              GlassBarItem(
                label: const Text(
                  'U',
                  style: TextStyle(decoration: TextDecoration.underline),
                ),
                semanticLabel: underline ? 'Underline, on' : 'Underline',
                onPressed: () => setState(() => underline = !underline),
              ),
            ],
          ),
          const GlassBarSpacer(),
          GlassButtonGroup(
            items: [
              GlassBarItem(
                label: const Text('Clear'),
                onPressed: () =>
                    setState(() => bold = italic = underline = false),
              ),
            ],
          ),
        ],
      ),
      const SizedBox(height: 16),
      Text(
        'Pack the tent before Friday.',
        style: TextStyle(
          fontWeight: bold ? FontWeight.w700 : null,
          fontStyle: italic ? FontStyle.italic : null,
          decoration: underline ? TextDecoration.underline : null,
        ),
      ),
    ],
  );
}
