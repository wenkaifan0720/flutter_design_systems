import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// The date picker, the time field and the rating.
Widget kitPickersDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Date, time and rating',
  sections: const [_When(), _Rating()],
);

class _When extends StatefulWidget {
  const _When();

  @override
  State<_When> createState() => _WhenState();
}

class _WhenState extends State<_When> {
  DateTime? _day = DateTime(2026, 11, 2);
  CarbonTime? _at = const CarbonTime(hour: 20, minute: 30);

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Date picker and time',
    note: "Carbon's date picker opens its calendar under the field; the time field takes hours and minutes.",
    children: [
      CarbonDatePicker(
        labelText: 'Started on',
        value: _day,
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        clearable: true,
        onChanged: (v) => setState(() => _day = v),
      ),
      CarbonTimeField(
        labelText: 'Remind me at',
        value: _at,
        onChanged: (v) => setState(() => _at = v),
      ),
    ],
  );
}

class _Rating extends StatefulWidget {
  const _Rating();

  @override
  State<_Rating> createState() => _RatingState();
}

class _RatingState extends State<_Rating> {
  double _stars = 4;

  @override
  Widget build(BuildContext context) => KitSection(
    title: 'Rating',
    children: [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: CarbonRating(
          value: _stars,
          onChanged: (v) => setState(() => _stars = v),
          semanticLabel: 'Your rating',
        ),
      ),
    ],
  );
}
