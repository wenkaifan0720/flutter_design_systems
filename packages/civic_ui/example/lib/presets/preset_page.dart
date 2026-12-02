// The page a preset is seen on: a question page of a permit service with its fields, choices, a notice and a link,
// and beside it (under it on a phone) the account: tabs, chips, a card, a list of applications with their tags and
// its buttons. A desk's page fills Civic's page width, centred.
import 'package:civic_ui/civic_ui.dart';

/// A permit service's question page, in the theme above it.
class PresetPage extends StatefulWidget {
  /// The page.
  const PresetPage({super.key});

  @override
  State<PresetPage> createState() => _PresetPageState();
}

class _PresetPageState extends State<PresetPage> {
  String? vehicle = 'car';
  bool texts = true;
  int tab = 1;
  bool openNow = true;

  @override
  Widget build(BuildContext context) => CivicScaffold(
    topBar: const CivicTopBar(title: Text('Parking permits')),
    body: Builder(
      builder: (context) {
        // A desk's page fills Civic's page width, centred: the question and
        // the account side by side; a phone's stacks them.
        final wide = MediaQuery.sizeOf(context).width >= CivicLayout.expanded;
        final question = <Widget>[
          CivicTextField(
            labelText: 'Registration number',
            helperText: 'For example, CU57 ABC',
            widthInCharacters: 10,
            errorText: 'Enter the registration number',
          ),
          const SizedBox(height: CivicSpacing.s24),
          CivicRadioGroup<String>(
            labelText: 'What kind of vehicle is it?',
            groupValue: vehicle,
            onChanged: (v) => setState(() => vehicle = v),
            children: const [
              CivicRadio(value: 'car', labelText: 'Car or van'),
              CivicRadio(value: 'motorcycle', labelText: 'Motorcycle'),
            ],
          ),
          const SizedBox(height: CivicSpacing.s24),
          CivicCheckbox(
            value: texts,
            onChanged: (v) => setState(() => texts = v ?? false),
            labelText: 'Send me a text when it is ready',
          ),
          const SizedBox(height: CivicSpacing.s24),
          const CivicInset(
            child: Text('It can take up to 5 working days to decide.'),
          ),
          const SizedBox(height: CivicSpacing.s16),
          CivicLink(
            onPressed: () {},
            child: const Text('Read the guidance on permit zones'),
          ),
        ];
        final account = <Widget>[
          CivicTabBar(
            tabs: const [
              CivicTab(label: Text('Details')),
              CivicTab(label: Text('Files')),
              CivicTab(label: Text('History')),
            ],
            selectedIndex: tab,
            onTap: (i) => setState(() => tab = i),
          ),
          const SizedBox(height: CivicSpacing.s16),
          Wrap(
            spacing: CivicSpacing.s8,
            runSpacing: CivicSpacing.s8,
            children: [
              CivicChip(
                label: const Text('Open now'),
                selected: openNow,
                onSelected: (on) => setState(() => openNow = on),
              ),
              CivicChip(
                label: const Text('Zone B'),
                selected: false,
                onSelected: (_) {},
              ),
            ],
          ),
          const SizedBox(height: CivicSpacing.s16),
          const CivicCard(
            title: Text('Resident permit'),
            child: Text('Zone B. Runs out on 3 November 2027.'),
          ),
          const SizedBox(height: CivicSpacing.s16),
          CivicListGroup(
            title: const Text('Your applications'),
            children: [
              CivicListRow(
                title: const Text('Resident permit, Zone B'),
                subtitle: const Text('Sent 3 November'),
                trailing: const CivicTag(
                  label: Text('In review'),
                  tone: CivicTone.info,
                ),
                onTap: () {},
              ),
              CivicListRow(
                title: const Text('Visitor permits, 10 days'),
                trailing: const CivicTag(
                  label: Text('Approved'),
                  tone: CivicTone.success,
                ),
                selected: true,
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: CivicSpacing.s24),
          Wrap(
            spacing: CivicSpacing.s16,
            runSpacing: CivicSpacing.s16,
            children: [
              CivicButton.secondary(
                onPressed: () {},
                child: const Text('Save and come back later'),
              ),
              CivicButton(
                isDestructiveAction: true,
                onPressed: () {},
                child: const Text('Withdraw'),
              ),
            ],
          ),
        ];
        Widget column(List<Widget> children) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        );
        return CivicPageBody(
          caption: const Text('Question 2 of 5'),
          title: const Text('Your vehicle'),
          maxWidth: wide ? CivicLayout.pageWidth : null,
          action: CivicButton(onPressed: () {}, child: const Text('Continue')),
          children: wide
              ? [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: CivicSpacing.s40,
                    children: [
                      Expanded(child: column(question)),
                      Expanded(child: column(account)),
                    ],
                  ),
                ]
              : [
                  ...question,
                  const SizedBox(height: CivicSpacing.s32),
                  ...account,
                ],
        );
      },
    ),
  );
}
