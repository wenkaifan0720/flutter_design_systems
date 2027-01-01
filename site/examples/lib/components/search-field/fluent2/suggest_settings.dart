import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SuggestSettings extends StatefulWidget {
  const SuggestSettings({super.key});

  @override
  State<SuggestSettings> createState() => _SuggestSettingsState();
}

class _SuggestSettingsState extends State<SuggestSettings> {
  static const settings = {
    'Background': 'Personalization',
    'Battery': 'System',
    'Bluetooth': 'Devices',
    'Display': 'System',
    'Night light': 'System',
  };
  String query = '';
  String? result;

  Iterable<Fluent2SearchSuggestion> suggest(String text) => [
    if (text.isNotEmpty)
      for (final MapEntry(key: name, value: page) in settings.entries)
        if (name.toLowerCase().contains(text.toLowerCase()))
          Fluent2SearchSuggestion(
            name,
            icon: const Fluent2Icon(Fluent2Icons.settings),
            secondary: page,
            onSelected: () => setState(() => result = 'Opened $name'),
          ),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Fluent2SearchBox(
          hintText: 'Search settings',
          value: query,
          onChanged: (text) => setState(() => query = text),
          onSubmitted: (text) =>
              setState(() => result = 'Searched for “$text”'),
          suggestions: suggest,
        ),
        const SizedBox(height: 12),
        Text(result ?? 'Nothing opened yet'),
      ],
    ),
  );
}
