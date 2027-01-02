import 'package:windows_95_ui/windows_95_ui.dart';

class ReviewChange extends StatelessWidget {
  const ReviewChange({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Win95CodeBlock.lines(
        const [
          Win95CodeLine('void main() {', number: 1),
          Win95CodeLine("  print('Hello');", change: Win95LineChange.removed),
          Win95CodeLine(
            "  print('Good morning');",
            change: Win95LineChange.added,
          ),
          Win95CodeLine('}'),
        ],
        label: 'main.dart',
        lineNumbers: true,
      ),
    ),
  );
}
