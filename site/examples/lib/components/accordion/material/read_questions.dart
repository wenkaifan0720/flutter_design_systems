import 'package:material_ui/material_ui.dart';

const _questions = [
  ('Delivery times', 'Orders placed before noon ship the same day.'),
  ('Returns', 'Return any item within 30 days for a full refund.'),
  ('Payment', 'We accept cards, bank transfers and gift cards.'),
];

class ReadQuestions extends StatelessWidget {
  const ReadQuestions({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 440,
    child: SingleChildScrollView(
      child: ExpansionPanelList.radio(
        initialOpenPanelValue: 'Delivery times',
        children: [
          for (final (title, answer) in _questions)
            ExpansionPanelRadio(
              value: title,
              canTapOnHeader: true,
              headerBuilder: (context, isExpanded) =>
                  ListTile(title: Text(title)),
              body: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(answer),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
