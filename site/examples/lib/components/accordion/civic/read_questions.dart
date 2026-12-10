import 'package:civic_ui/civic_ui.dart';

const _questions = [
  ('Delivery times', 'Orders placed before noon ship the same day.'),
  ('Returns', 'Return any item within 30 days for a full refund.'),
  ('Payment', 'We accept cards, bank transfers and gift cards.'),
];

class ReadQuestions extends StatelessWidget {
  const ReadQuestions({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: CivicAccordion(
        initiallyExpanded: const {0},
        sections: [
          for (final (title, answer) in _questions)
            CivicAccordionSection(title: title, child: Text(answer)),
        ],
      ),
    ),
  );
}
