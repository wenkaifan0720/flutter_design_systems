import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: MacOs9CodeBlock.lines(
        const [
          MacOs9CodeLine('void main() {', number: 1),
          MacOs9CodeLine("  print('Hello');", change: MacOs9LineChange.removed),
          MacOs9CodeLine(
            "  print('Good morning');",
            change: MacOs9LineChange.added,
          ),
          MacOs9CodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}
