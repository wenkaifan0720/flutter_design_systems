import 'package:civic_ui/civic_ui.dart';

class CountCopies extends StatefulWidget {
  const CountCopies({super.key});
  @override
  State<CountCopies> createState() => _CountCopiesState();
}

class _CountCopiesState extends State<CountCopies> {
  double? copies = 2;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicNumberField(
        labelText: 'Copies',
        value: copies,
        min: 1,
        max: 10,
        onChanged: (next) => setState(() => copies = next),
      ),
      Text(copies == null ? 'No copies' : 'Copies: ${copies!.round()}'),
    ],
  );
}
