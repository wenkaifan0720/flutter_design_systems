// What a button opens goes as it came: with a movement if it came with one, and
// without standing still first.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/closing.dart';

void main() => testClosing(
  app: (home) => PolariscopeApp(home: home),
  parts: {
    'a dialog': () => Builder(
      builder: (context) => PolariscopeButton(
        onPressed: () => showPolariscopeDialog<void>(
          context: context,
          builder: (context) => const PolariscopeDialog(
            title: Text('Draft details'),
            content: Text('Only visible to you until you publish'),
          ),
        ),
        child: const Text('Details'),
      ),
    ),
    'a command palette': () => Builder(
      builder: (context) => PolariscopeButton(
        onPressed: () => showPolariscopeCommandPalette(
          context,
          commands: [
            PolariscopeCommand(label: 'Review note', onPressed: () {}),
          ],
        ),
        child: const Text('Commands'),
      ),
    ),
  },
);
