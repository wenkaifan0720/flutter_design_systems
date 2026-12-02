// Making something new. The star is `ComicFormField`: a square label, one control, a line of help, in panels. A `ComicBalloon` asks the
// question, `ComicChoices` picks from a few, `ComicNumberField` counts, and one `ComicButton.filled` ends it. Copy it for a composer, a sign-up,
// any page whose job is one form.
import 'package:comic_ui/comic_ui.dart';

class FormPage extends StatefulWidget {
  const FormPage({super.key});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  var _kind = 'Out';
  var _people = 4;
  var _ask = true;
  var _late = false;

  @override
  Widget build(BuildContext context) {
    return ComicScaffold(
      topBar: ComicAppBar(
        title: const Text('Something new'),
        leading: ComicAppBar.autoLeading(context),
      ),
      body: ComicSections(
        children: [
          ComicTier(
            spans: const [7, 5],
            phone: ComicTierLayout.stack,
            children: [
              ComicPanel(
                caption: const Text('The basics'),
                child: ComicColumn(
                  gap: 14,
                  children: [
                    const ComicBalloon(Text("What's the plan?")),
                    const ComicFormField(
                      Text('A name for it'),
                      helperText: 'The first thing people will read.',
                      child: ComicTextField(hintText: 'The long weekend'),
                    ),
                    ComicFormField(
                      const Text('When'),
                      child: ComicSelectField(
                        value: 'Fri 4 – Sun 6',
                        helperText: 'Two nights',
                        onPressed: () {},
                      ),
                    ),
                    const ComicFormField(
                      Text('A few words'),
                      child: ComicTextField(
                        hintText: 'What should people bring?',
                        maxLines: 3,
                      ),
                    ),
                  ],
                ),
              ),
              ComicPanel(
                caption: const Text('The details'),
                child: ComicColumn(
                  gap: 14,
                  children: [
                    ComicFormField(
                      const Text('What kind'),
                      child: ComicChoices(
                        options: const [
                          ComicChoice('Out', note: 'Somewhere else'),
                          ComicChoice('In', note: 'At someone\'s'),
                          ComicChoice('Away', note: 'Overnight'),
                        ],
                        value: _kind,
                        onChanged: (kind) => setState(() => _kind = kind),
                      ),
                    ),
                    ComicFormField(
                      const Text('How many'),
                      child: ComicNumberField(
                        value: _people,
                        unit: 'people',
                        onChanged: (next) => setState(() => _people = next),
                        min: 1,
                      ),
                    ),
                    ComicSwitchRow(
                      isFirst: true,
                      label: const Text('Ask everyone'),
                      note: const Text('A vote goes out with it.'),
                      value: _ask,
                      onChanged: (on) => setState(() => _ask = on),
                    ),
                    ComicSwitchRow(
                      label: const Text('Late answers'),
                      note: const Text('Leave it open after the day.'),
                      value: _late,
                      onChanged: (on) => setState(() => _late = on),
                    ),
                    ComicButton.filled(
                      onPressed: () {},
                      child: const Text('Send it round'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
