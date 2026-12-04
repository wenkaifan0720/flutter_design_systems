// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Questions that open one at a time, each answer under its question.
class NotesFaq extends StatelessWidget {
  const NotesFaq({super.key, required this.entries});

  /// Each question and its answer.
  final Map<String, String> entries;

  @override
  Widget build(BuildContext context) {
    return RawAccordion<String>(
      multiple: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final MapEntry(key: question, value: answer) in entries.entries)
            RawDisclosure(
              value: question,
              heading: true,
              regionLabel: question,
              headerBuilder: (context, details) => RawButton(
                onPressed: details.toggle,
                semanticLabel: question,
                excludeSemantics: true,
                builder: (context, states, _) => Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: states.contains(WidgetState.hovered)
                        ? const Color(0xFFF1F5F9)
                        : null,
                    border: states.contains(WidgetState.focused)
                        ? Border.all(color: const Color(0xFF2563EB), width: 2)
                        : null,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          question,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      AnimatedRotation(
                        turns: details.isExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Text('▾'),
                      ),
                    ],
                  ),
                ),
              ),
              bodyBuilder: (context, details) => SizeTransition(
                sizeFactor: details.animation,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  child: Text(answer),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
