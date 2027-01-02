import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class AddPhoneNumber extends StatefulWidget {
  const AddPhoneNumber({super.key});

  @override
  State<AddPhoneNumber> createState() => _AddPhoneNumberState();
}

class _AddPhoneNumberState extends State<AddPhoneNumber> {
  RawPhoneNumber? phone;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Fluent2FormField(
            labelText: 'Phone',
            helperText: 'For a text when your parcel is near.',
            child: Fluent2PhoneField(
              value: phone,
              initialCountry: 'GB',
              onChanged: (value) => setState(() => phone = value),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            phone == null ? 'No number yet' : 'Your app gets ${phone!.number}',
          ),
        ],
      ),
    ),
  );
}
