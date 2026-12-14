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

  void clear() => setState(() => bold = italic = underline = false);

  @override
  Widget build(BuildContext context) {
    // Each key, once as a key and once as a menu row for when it no longer
    // fits on the line.
    final toggles = [
      (LucideIcons.bold, 'Bold', bold, () => setState(() => bold = !bold)),
      (
        LucideIcons.italic,
        'Italic',
        italic,
        () => setState(() => italic = !italic),
      ),
      (
        LucideIcons.underline,
        'Underline',
        underline,
        () => setState(() => underline = !underline),
      ),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HologramToolbar(
          semanticLabel: 'Text formatting',
          // What does not fit folds into a More menu at the end.
          overflowBuilder: (context, hidden) => HologramMenu(
            semanticLabel: 'More formatting',
            entries: [
              for (final i in hidden)
                if (i < toggles.length)
                  RawMenuEntry(
                    label: toggles[i].$2,
                    checked: toggles[i].$3,
                    onPressed: toggles[i].$4,
                  )
                else if (i == toggles.length + 1)
                  RawMenuEntry(label: 'Clear formatting', onPressed: clear),
            ],
            builder: (context, anchor) => HologramIconButton(
              icon: const Icon(LucideIcons.ellipsis),
              semanticLabel: 'More formatting',
              onPressed: anchor.toggle,
            ),
          ),
          children: [
            for (final (icon, label, on, toggle) in toggles)
              HologramIconButton(
                icon: Icon(icon),
                semanticLabel: label,
                selected: on,
                onPressed: toggle,
              ),
            const HologramToolbarDivider(),
            HologramButton.text(
              onPressed: clear,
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
}
