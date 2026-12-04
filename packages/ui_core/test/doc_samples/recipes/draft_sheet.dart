// A sample from the package's README or doc/recipes.md, compiled here;
// readme_samples_test.dart checks the docs show it as written.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// A sheet holding a draft: while the draft has words, a drag, a tap
/// outside, Escape and Back leave it open, and only its own Save and
/// Discard close it.
Future<void> showDraftSheet(BuildContext context, TextEditingController draft) {
  return Navigator.of(context).push(
    RawBottomSheetRoute<void>(
      semanticLabel: 'Draft',
      onOpenChangeRequested: (request) =>
          request.reason == RawOpenChangeReason.close || draft.text.isEmpty,
      builder: (context, details) => DecoratedBox(
        decoration: const BoxDecoration(
          color: Color(0xFFFFFFFF),
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Text(draft.text),
              const Text('Save or discard the draft to close it.'),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 8,
                children: [
                  for (final (label, discard) in const [
                    ('Discard', true),
                    ('Save', false),
                  ])
                    RawButton(
                      onPressed: () {
                        if (discard) draft.clear();
                        details.close();
                      },
                      builder: (context, states, _) => Container(
                        constraints: const BoxConstraints(minHeight: 40),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: discard
                              ? const Color(0xFFE2E8F0)
                              : const Color(0xFF2563EB),
                          border: states.contains(WidgetState.focused)
                              ? Border.all(color: const Color(0xFF0F172A))
                              : null,
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            color: discard
                                ? const Color(0xFF0F172A)
                                : const Color(0xFFFFFFFF),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
