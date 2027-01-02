import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ReadGuide extends StatelessWidget {
  const ReadGuide({super.key});

  static const guide = [
    (
      level: 1,
      title: 'Start a timer',
      text:
          'Choose a project and press Start. The timer goes on when you close '
          'the app, and on your other devices too. Stop it when you take a '
          'break: the pause is no work, and your client sees that.',
    ),
    (
      level: 1,
      title: 'Write time down later',
      text:
          'Nobody starts a timer every time. In the evening, look at the day '
          'and fill its gaps while you still know what was in them.',
    ),
    (
      level: 2,
      title: 'From your calendar',
      text:
          'Each meeting of the day is a suggestion. Accept it with one press, '
          'and change its project or its length first if they are wrong.',
    ),
    (
      level: 2,
      title: 'On the way',
      text:
          'On a phone, hold the plus to say what you did. "Two hours for '
          'Lisbon, yesterday" is enough.',
    ),
    (
      level: 1,
      title: 'Send an invoice',
      text:
          'An invoice takes the open hours of a project. Look through them, '
          'round them if you agreed on it, and send it. What is on an invoice '
          'can no longer be changed.',
    ),
    (
      level: 2,
      title: 'Different rates',
      text:
          'A project has one rate, and a person or a task can have another. '
          'The rate of the task counts before that of the person.',
    ),
    (
      level: 1,
      title: 'When something is wrong',
      text:
          'Undo takes back the last change, also that of a whole week. For '
          'anything older, the history of a project has every change and who '
          'made it.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context).textTheme;
    return RetroDesktopScaffold(
      appBar: const RetroDesktopAppBar(title: Text('Guide')),
      scroll: false,
      body: RetroDesktopContents(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (:level, :title, :text) in guide)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      RawContentsHeading(
                        label: title,
                        level: level,
                        child: Text(title, style: level == 1 ? t.head : t.sub),
                      ),
                      Text(text, style: t.body),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
