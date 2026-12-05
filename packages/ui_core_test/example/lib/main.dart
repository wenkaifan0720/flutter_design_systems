// A settings screen on Material, whose tests (test/settings_test.dart) run
// ui_core_test's checks on it.
import 'package:material_ui/material_ui.dart';

void main() => runApp(const SettingsApp());

/// The example app: one settings screen.
class SettingsApp extends StatelessWidget {
  /// The app.
  const SettingsApp({super.key});

  @override
  Widget build(BuildContext context) =>
      const MaterialApp(title: 'Settings', home: SettingsScreen());
}

/// A name field and two switches.
class SettingsScreen extends StatefulWidget {
  /// The screen.
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _summary = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              decoration: InputDecoration(labelText: 'Display name'),
            ),
          ),
          SwitchListTile(
            title: const Text('Notifications'),
            value: _notifications,
            onChanged: (on) => setState(() => _notifications = on),
          ),
          SwitchListTile(
            title: const Text('Weekly summary'),
            value: _summary,
            onChanged: (on) => setState(() => _summary = on),
          ),
        ],
      ),
    ),
  );
}
