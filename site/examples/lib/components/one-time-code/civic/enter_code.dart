import 'package:civic_ui/civic_ui.dart';

class EnterCode extends StatefulWidget {
  const EnterCode({super.key});
  @override
  State<EnterCode> createState() => _EnterCodeState();
}

class _EnterCodeState extends State<EnterCode> {
  int digits = 0;

  @override
  Widget build(BuildContext context) => CivicCodeField(
    length: 4,
    labelText: 'Verification code',
    helperText: digits == 4 ? 'Code complete' : 'Digits entered: $digits of 4',
    onChanged: (code) => setState(() => digits = code.length),
  );
}
