// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

class NotesPagination extends StatelessWidget {
  const NotesPagination({
    super.key,
    required this.page,
    required this.count,
    required this.onChanged,
  });

  // The page shown, from 0, of count.
  final int page;
  final int count;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    return RawPagination(
      page: page,
      count: count,
      onChanged: onChanged,
      semanticLabel: 'Pages',
      itemBuilder: (context, details) {
        final item = details.item;
        if (item.isGap) {
          return const SizedBox(width: 32, child: Center(child: Text('…')));
        }
        final states = details.states;
        return Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: details.current
                ? const Color(0xFF2563EB)
                : states.contains(WidgetState.hovered)
                ? const Color(0xFFE2E8F0)
                : null,
            borderRadius: BorderRadius.circular(8),
            border: states.contains(WidgetState.focused)
                ? Border.all(color: const Color(0xFF0F172A), width: 2)
                : null,
          ),
          child: Text(
            '${item.first + 1}',
            style: TextStyle(
              color: details.current
                  ? const Color(0xFFFFFFFF)
                  : details.enabled
                  ? const Color(0xFF0F172A)
                  : const Color(0xFF94A3B8),
            ),
          ),
        );
      },
      // The way back and the way on, off at the ends; the angle quotes
      // mirror in right to left.
      stepBuilder: (context, details) => SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: Text(
            details.step == RawPageStep.previous ? '‹' : '›',
            style: TextStyle(
              color: details.enabled
                  ? const Color(0xFF0F172A)
                  : const Color(0xFF94A3B8),
            ),
          ),
        ),
      ),
    );
  }
}
