/// A page of settings with its contents.
library;

import 'package:minimal_ui/minimal_ui.dart';

/// Settings that are longer than their frame.
class KitContentsDemo extends StatelessWidget {
  /// A page of settings with its contents.
  const KitContentsDemo({super.key});

  static const _pages = {
    'Display': ['Dark at night', 'Large numbers', 'Seconds'],
    'Reminders': ['In the evening', 'After an hour', 'Before the weekend'],
    'Privacy': ['Hide amounts', 'Ask for the code', 'Share with the team'],
    'Backup': ['Every day', 'Only on Wi-Fi'],
  };

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 300,
    child: MinimalContents(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: MinimalSpacing.s24,
          children: [
            for (final MapEntry(key: title, value: rows) in _pages.entries)
              MinimalFormSection(
                title: title,
                children: [
                  for (final row in rows)
                    MinimalFormRow(label: Text(row), onPressed: () {}),
                ],
              ),
          ],
        ),
      ),
    ),
  );
}
