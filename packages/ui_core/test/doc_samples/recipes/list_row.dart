// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A list row that opens something: one press for the whole row, its title
/// and subtitle read as one.
class NotesListRow extends StatelessWidget {
  const NotesListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    required this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    return RawButton(
      onPressed: onTap,
      builder: (context, states, child) => DecoratedBox(
        decoration: BoxDecoration(
          color: states.contains(WidgetState.pressed)
              ? const Color(0x140F172A)
              : states.contains(WidgetState.hovered)
              ? const Color(0x0A0F172A)
              : null,
          border: states.contains(WidgetState.focused)
              ? Border.all(color: const Color(0xFF2563EB), width: 2)
              : null,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: RawControlBox(
            minHeight: subtitle == null ? 48 : 64,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              spacing: 16,
              children: [
                ?leading,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 16)),
                      if (subtitle != null)
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF64748B),
                          ),
                        ),
                    ],
                  ),
                ),
                // A chevron the screen reader need not hear.
                const ExcludeSemantics(child: Text('›')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
