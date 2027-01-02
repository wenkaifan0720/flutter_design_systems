/// Fluent 2's Field by its spec: a label (required, with an info
/// button), a hint, the validation messages (error, warning, success),
/// the horizontal orientation, the sizes, and a form section holding a
/// Northwind workspace's settings, each live.
library;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import '../kit.dart';

class _Live<T> extends StatefulWidget {
  const _Live(this.initial, this.builder);

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<_Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<_Live<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_value, (v) => setState(() => _value = v));
}

Widget kitFormsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Forms',
  sections: [
    kitSection('Field', children: [kitSpecimenField()]),
    kitSection('Validation', children: [kitSpecimenFieldValidation()]),
    kitSection(
      'A form that checks its fields',
      children: [kitSpecimenValidatedForm()],
    ),
    kitSection(
      'Horizontal (vertical under 400 wide)',
      children: [
        _Live<String>(
          'Northwind',
          (v, set) => Fluent2FormField(
            labelText: 'Workspace name',
            orientation: Fluent2FieldOrientation.horizontal,
            helperText: 'Shown on invites and the sign-in page.',
            child: Fluent2TextField(value: v, onChanged: set),
          ),
        ),
        _Live<String?>(
          'eu',
          (v, set) => Fluent2FormField(
            labelText: 'Data region',
            orientation: Fluent2FieldOrientation.horizontal,
            child: Fluent2Select<String>(
              options: const [
                Fluent2Option('eu', 'Europe'),
                Fluent2Option('us', 'United States'),
                Fluent2Option('apac', 'Asia Pacific'),
              ],
              value: v,
              onChanged: set,
            ),
          ),
        ),
      ],
    ),
    kitSection(
      'Sizes',
      children: [
        for (final size in Fluent2InputSize.values)
          _Live<String>(
            '',
            (v, set) => Fluent2FormField(
              labelText: 'Display name, ${kitSay(size)}',
              size: size,
              child: Fluent2TextField(value: v, size: size, onChanged: set),
            ),
          ),
      ],
    ),
    kitSection(
      'Labels',
      children: [
        kitRow([
          const Fluent2Label(Text('Display name')),
          const Fluent2Label(Text('Email'), required: true),
          const Fluent2Label(
            Text('Owner'),
            weight: Fluent2LabelWeight.semibold,
          ),
          const Fluent2Label(Text('Archived'), enabled: false),
          const Fluent2InfoLabel(
            Text('Retention'),
            info: Text('Files in the bin are deleted after 30 days.'),
          ),
        ]),
      ],
    ),
    kitSection('Form section', children: [kitSpecimenFormSection()]),
  ],
);

Widget kitSpecimenField() => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: Fluent2Spacing.l,
  children: [
    _Live<String>(
      '',
      (v, set) => Fluent2FormField(
        labelText: 'Email',
        required: true,
        helperText: 'We send the invite here.',
        child: Fluent2TextField(
          value: v,
          hintText: 'name@northwind.example',
          onChanged: set,
        ),
      ),
    ),
    _Live<String>(
      '30',
      (v, set) => Fluent2FormField(
        labelText: 'Keep deleted files',
        info: Text('After this many days, files in the bin are gone for good.'),
        child: Fluent2TextField(value: v, onChanged: set),
      ),
    ),
  ],
);

Widget kitSpecimenFieldValidation() => Column(
  mainAxisSize: MainAxisSize.min,
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: Fluent2Spacing.l,
  children: [
    _Live<String>(
      'northwind launch',
      (v, set) => Fluent2FormField(
        labelText: 'Channel name',
        validationMessage: 'Use letters, numbers and dashes only.',
        child: Fluent2TextField(value: v, onChanged: set),
      ),
    ),
    _Live<String>(
      'design',
      (v, set) => Fluent2FormField(
        labelText: 'Channel name',
        validationMessage: 'A channel named design already exists.',
        validationState: Fluent2ValidationState.warning,
        child: Fluent2TextField(value: v, onChanged: set),
      ),
    ),
    _Live<String>(
      'launch-2026',
      (v, set) => Fluent2FormField(
        labelText: 'Channel name',
        validationMessage: 'The name is free.',
        validationState: Fluent2ValidationState.success,
        child: Fluent2TextField(value: v, onChanged: set),
      ),
    ),
  ],
);

/// A form whose Save checks its fields: an empty title shows its error and
/// takes the focus; the select and the date field span the form's column.
Widget kitSpecimenValidatedForm() => Fluent2Form(
  child: Fluent2FormSection(
    title: Text('New channel'),
    children: [
      Fluent2TextFormField(
        labelText: 'Channel name',
        required: true,
        hintText: 'launch-2026',
        validator: (value) =>
            (value ?? '').trim().isEmpty ? 'Enter a channel name.' : null,
      ),
      const Fluent2TextFormField(
        labelText: 'Purpose',
        helperText: 'Shown under the name in the channel list.',
      ),
      const Fluent2PhoneFormField(
        labelText: 'Phone for questions',
        initialCountry: 'GB',
      ),
      const Fluent2MoneyFormField(
        labelText: 'Budget',
        currencies: ['EUR', 'GBP'],
        max: RawMoney(500000, 'EUR'),
      ),
      _Live<String?>(
        'public',
        (v, set) => Fluent2FormField(
          labelText: 'Who can join',
          child: Fluent2Select<String>(
            value: v,
            options: const [
              Fluent2Option('public', 'Anyone in Northwind'),
              Fluent2Option('private', 'Invited people only'),
            ],
            onChanged: set,
          ),
        ),
      ),
      Builder(
        builder: (context) => Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Fluent2Button(
            appearance: Fluent2ButtonAppearance.primary,
            onPressed: () => Fluent2Form.submit(context),
            child: Text('Create channel'),
          ),
        ),
      ),
    ],
  ),
);

Widget kitSpecimenFormSection() =>
    _Live<(String, bool, String)>(('Ines Duarte', true, 'weekly'), (v, set) {
      final (name, push, digest) = v;
      return Fluent2FormSection(
        title: Text('Notifications'),
        description: Text('How Northwind reaches you about files and chats.'),
        footnote: Text('Admins can turn off email for the whole workspace.'),
        children: [
          Fluent2FormField(
            labelText: 'Display name',
            required: true,
            child: Fluent2TextField(
              value: name,
              onChanged: (n) => set((n, push, digest)),
            ),
          ),
          Fluent2Switch(
            value: push,
            label: Text('Push notifications'),
            onChanged: (p) => set((name, p, digest)),
          ),
          Fluent2FormField(
            labelText: 'Email digest',
            child: Fluent2RadioGroup<String>(
              value: digest,
              onChanged: (d) => set((name, push, d)),
              options: const [
                Fluent2Radio('daily', Text('Daily')),
                Fluent2Radio('weekly', Text('Weekly')),
                Fluent2Radio('never', Text('Never')),
              ],
            ),
          ),
        ],
      );
    });
