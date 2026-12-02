// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// One choice of three, in even segments across the row.
class NotesViewChoice extends StatelessWidget {
  const NotesViewChoice({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF94A3B8)),
      ),
      child: RawSegmentedButton<String>(
        options: const ['Day', 'Week', 'Month'],
        selected: {value},
        onSelectionChanged: (next) => onChanged(next.single),
        semanticLabel: 'View',
        // Each Expanded gives its item a tight, even share of the row.
        layoutBuilder: (context, items) =>
            Row(children: [for (final item in items) Expanded(child: item)]),
        itemBuilder: (context, option, states) {
          final selected = states.contains(WidgetState.selected);
          return Container(
            width: double.infinity,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? const Color(0xFF2563EB) : null,
              border: states.contains(WidgetState.focused)
                  ? Border.all(color: const Color(0xFF0F172A), width: 2)
                  : null,
            ),
            child: Text(
              option,
              style: TextStyle(
                color: selected
                    ? const Color(0xFFFFFFFF)
                    : const Color(0xFF0F172A),
              ),
            ),
          );
        },
      ),
    );
  }
}
