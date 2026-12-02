// A form. Star: pressed fields with a printed edge, big choice wells with an LED, a stepper, one act. Copy it for anything a person fills in. Every field
// holds its edge with no shadow; what's selected carries the pigment and bold words, so a flat screen still tells you.
import 'package:neumorphism_ui/neumorphism_ui.dart';
// ignore: unnecessary_import
import 'package:neumorphism_ui/src/neumorphism/helpers/part_layout.dart';

class FormPage extends StatelessWidget {
  const FormPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final act = NeumorphicButton.filled(
      icon: const Icon(NeumorphicGlyphs.send),
      wide: true,
      onPressed: () {},
      child: const Text('Send it'),
    );
    final who = NeumorphicCard(
      title: const Text('Who'),
      children: [
        const NeumorphicFormGroup(
          labelText: 'Name',
          child: NeumorphicTextField(hintText: 'A name'),
        ),
        const NeumorphicFormGroup(
          labelText: 'Email',
          helperText: 'Only for this. We send one note.',
          child: NeumorphicTextField(
            hintText: 'name@example.com',
            keyboardType: TextInputType.emailAddress,
          ),
        ),
        NeumorphicFormGroup(
          labelText: 'Where',
          child: NeumorphicSelectField(
            value: const Text('A town'),
            onPressed: () {},
          ),
        ),
      ],
    );
    final what = NeumorphicCard(
      title: const Text('What'),
      children: [
        NeumorphicFormGroup(
          labelText: 'Which one',
          child: NeumorphicChoices(
            options: const [
              NeumorphicChoice(
                label: Text('The small one'),
                note: Text('For one or two'),
              ),
              NeumorphicChoice(
                label: Text('The middle one'),
                note: Text('For a team'),
              ),
              NeumorphicChoice(
                label: Text('The large one'),
                note: Text('For a building'),
              ),
            ],
            value: 'The middle one',
            onChanged: (_) {},
          ),
        ),
        NeumorphicFormGroup(
          labelText: 'How many',
          child: NeumorphicNumberField(
            value: 3,
            unit: const Text('people'),
            helperText: 'Up to 12',
            onChanged: (_) {},
          ),
        ),
        NeumorphicSwitchRow(
          label: const Text('Send a copy'),
          subtitle: const Text('To the same address'),
          value: true,
          onChanged: (_) {},
        ),
      ],
    );
    final note = NeumorphicCard(
      title: const Text('Anything else'),
      children: [
        NeumorphicTextField(hintText: 'A note', maxLines: t.desk ? 6 : 3),
      ],
    );
    const summary = NeumorphicCard(
      title: Text('So far'),
      children: [
        NeumorphicList(
          children: [
            NeumorphicKvRow(
              label: Text('Which one'),
              value: Text('The middle one'),
              isFirst: true,
            ),
            NeumorphicKvRow(label: Text('People'), value: Text('3')),
            NeumorphicTotalRow(label: Text('Total'), value: Text('€60')),
          ],
        ),
      ],
    );
    return NeumorphicScaffold(
      topBar: NeumorphicAppBar(
        title: const Text('A form'),
        leading: NeumorphicAppBar.autoLeading(context),
      ),
      footer: t.desk ? null : act,
      body: t.desk
          ? NeumorphicRow(
              spans: const [6, 6],
              children: [
                NeumorphicColumn(
                  gap: 28,
                  children: [
                    who,
                    NeumorphicGrow(child: note),
                  ],
                ),
                NeumorphicColumn(gap: 28, children: [what, summary, act]),
              ],
            )
          : NeumorphicSections(children: [who, what, note, summary]),
    );
  }
}
