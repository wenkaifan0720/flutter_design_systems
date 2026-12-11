import 'package:comic_ui/comic_ui.dart';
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
      ComicButtonGroup(
        semanticLabel: 'Text formatting',
        items: [
          ComicButtonGroupItem(
            'Bold',
            icon: const Icon(LucideIcons.bold),
            iconOnly: true,
            selected: bold,
            onPressed: () => setState(() => bold = !bold),
          ),
          ComicButtonGroupItem(
            'Italic',
            icon: const Icon(LucideIcons.italic),
            iconOnly: true,
            selected: italic,
            onPressed: () => setState(() => italic = !italic),
          ),
          ComicButtonGroupItem(
            'Underline',
            icon: const Icon(LucideIcons.underline),
            iconOnly: true,
            selected: underline,
            onPressed: () => setState(() => underline = !underline),
          ),
          ComicButtonGroupItem(
            'Clear formatting',
            onPressed: () => setState(() => bold = italic = underline = false),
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
