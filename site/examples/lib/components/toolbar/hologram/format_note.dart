import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      HologramToolbar(
        semanticLabel: 'Text formatting',
        children: [
          HologramIconButton(
            icon: const Icon(LucideIcons.bold),
            semanticLabel: 'Bold',
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          HologramIconButton(
            icon: const Icon(LucideIcons.italic),
            semanticLabel: 'Italic',
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          HologramIconButton(
            icon: const Icon(LucideIcons.underline),
            semanticLabel: 'Underline',
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          const HologramToolbarDivider(),
          HologramButton.text(
            onPressed: () => setState(() => bold = italic = underline = false),
            child: const Text('Clear formatting'),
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
