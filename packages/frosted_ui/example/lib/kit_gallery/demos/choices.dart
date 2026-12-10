/// [FrostedRadioGroup], [FrostedCheckRow], [FrostedCheckboxGroup],
/// [FrostedChip], [FrostedChoices],
/// [FrostedRating] and [FrostedFileUpload]: one of many, several of many,
/// a score and a file.
library;

import 'package:frosted_ui/frosted_ui.dart';

import '../kit.dart';

Widget kitChoicesDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  measured: true,
  title: 'Radios, chips, rating & upload',
  sections: [
    kitSection(
      'Radio group',
      children: [
        KitHeld<String?>(
          'standard',
          (v, set) => FrostedRadioGroup<String>(
            labelText: 'Delivery',
            value: v,
            onChanged: set,
            options: const [
              FrostedRadio(
                'standard',
                Text('Standard'),
                note: Text('3 to 5 days'),
              ),
              FrostedRadio('express', Text('Express'), note: Text('Next day')),
              FrostedRadio(
                'pickup',
                Text('Pick up'),
                note: Text('Closed today'),
                enabled: false,
              ),
            ],
          ),
        ),
      ],
    ),
    kitSection(
      'Check rows',
      children: [
        KitHeld<bool?>(
          true,
          (v, set) => FrostedCheckRow(
            label: Text('Email me a receipt'),
            note: const Text('Sent to the address on file'),
            value: v,
            onChanged: set,
          ),
        ),
        const FrostedCheckRow(
          label: Text('Locked by your admin'),
          value: false,
          enabled: false,
        ),
      ],
    ),
    kitSection(
      'Checkbox group',
      children: [
        KitHeld<Set<String>>(
          const {'Bills'},
          (on, set) => FrostedCheckboxGroup<String>(
            labelText: 'Notify me about',
            helperText: 'Sent to this phone',
            selectAllLabel: 'Everything',
            options: const ['Bills', 'Budgets', 'Large purchases'],
            labelOf: (v) => v,
            value: on,
            onChanged: set,
          ),
        ),
        FrostedCheckboxGroup<String>(
          labelText: 'Accounts to sync',
          errorText: 'Choose at least one account.',
          required: true,
          options: const ['Checking', 'Savings'],
          labelOf: (v) => v,
          value: const {},
          onChanged: (_) {},
        ),
      ],
    ),
    kitSection(
      'Chips',
      children: [
        KitHeld<Set<String>>(
          const {'Design'},
          (on, set) => kitRow([
            for (final tag in const ['Design', 'Research', 'Writing'])
              FrostedChip(
                Text(tag),
                selected: on.contains(tag),
                onPressed: () => set(
                  on.contains(tag) ? ({...on}..remove(tag)) : {...on, tag},
                ),
              ),
            FrostedChip(
              Text('Ines Park'),
              onDeleted: () {},
              deleteLabel: 'Remove Ines Park',
            ),
          ]),
        ),
      ],
    ),
    kitSection(
      'Choices',
      children: [
        KitHeld<String?>(
          'm',
          (v, set) => FrostedChoices<String>(
            semanticLabel: 'Size',
            value: v,
            onChanged: set,
            options: const [
              FrostedSelectOption('s', Text('Small')),
              FrostedSelectOption('m', Text('Medium')),
              FrostedSelectOption('l', Text('Large')),
              FrostedSelectOption('xl', Text('Extra large'), enabled: false),
            ],
          ),
        ),
      ],
    ),
    kitSection(
      'Rating',
      children: [
        KitHeld<double>(
          4,
          (v, set) => FrostedRating(
            value: v,
            semanticLabel: 'Your rating',
            onChanged: set,
          ),
        ),
        const FrostedRating(
          value: 3.5,
          semanticLabel: 'Average',
          allowHalf: true,
        ),
      ],
    ),
    kitSection(
      'File upload',
      children: [
        FrostedFileUpload(
          labelText: 'Attachments',
          hintText: 'PDF or image, up to 10 MB',
          onPressed: () {},
          onRemoved: (_) {},
          files: const [
            FrostedUploadFile(Text('brief.pdf'), bytes: 248000),
            FrostedUploadFile(Text('cover.png'), bytes: 1820000, progress: 0.4),
          ],
        ),
      ],
    ),
  ],
);

/// A receipt by email, ticked.
Widget kitSpecimenCheckRow() => FrostedCheckRow(
  label: Text('Email me a receipt'),
  note: Text('Sent to maren@harbor.app'),
  value: true,
  onChanged: (_) {},
);

/// Two filters, one on.
Widget kitSpecimenChip() => Center(
  heightFactor: 1,
  child: Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      FrostedChip(Text('Dining out'), selected: true, onPressed: () {}),
      FrostedChip(Text('Groceries'), onPressed: () {}),
    ],
  ),
);

/// Round up to: one of three.
Widget kitSpecimenChoices() => FrostedChoices<String>(
  semanticLabel: 'Round up to',
  options: const [
    FrostedSelectOption('1', Text(r'$1')),
    FrostedSelectOption('2', Text(r'$2')),
    FrostedSelectOption('5', Text(r'$5')),
  ],
  value: '2',
  onChanged: (_) {},
);

/// Receipts, one attached.
Widget kitSpecimenFileUpload() => FrostedFileUpload(
  labelText: 'Receipts',
  hintText: 'PDF or photos, up to 10 MB',
  onPressed: () {},
  files: const [FrostedUploadFile(Text('blue-fern-receipt.pdf'))],
  onRemoved: (_) {},
);

/// When it arrives, each with its fee.
Widget kitSpecimenRadioGroup() => FrostedRadioGroup<String>(
  labelText: 'Arrives',
  value: 'thu',
  onChanged: (_) {},
  options: const [
    FrostedRadio('now', Text('Today'), note: Text(r'$1.50 fee')),
    FrostedRadio('thu', Text('Thursday'), note: Text('Free')),
  ],
);

/// Four stars for a visit.
Widget kitSpecimenRating() => Center(
  heightFactor: 1,
  child: FrostedRating(
    value: 4,
    semanticLabel: 'How was Blue Fern Café?',
    onChanged: (_) {},
  ),
);
