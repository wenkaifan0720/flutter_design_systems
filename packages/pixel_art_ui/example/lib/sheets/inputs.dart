// The M2 inputs, live: each in its empty, filled, wrong and off forms.
// Tab moves the focus through them (the corner brackets show where).
import 'package:pixel_art_ui/pixel_art_parts.dart' show RawOtpController;
import 'package:pixel_art_ui/pixel_art_ui.dart';

/// The inputs sheet.
class InputsSheet extends StatefulWidget {
  /// The sheet.
  const InputsSheet({super.key});

  @override
  State<InputsSheet> createState() => _InputsSheetState();
}

class _InputsSheetState extends State<InputsSheet> {
  final _query = TextEditingController(text: 'dune');
  final _secret = TextEditingController(text: 'spice2049');
  final _site = TextEditingController(text: 'pixel.example');
  final _weight = TextEditingController(text: '2.5');
  final _code = RawOtpController(length: 6, initialValue: '314');
  final _full = RawOtpController(length: 6, initialValue: '271828');
  double? _copies = 3;
  double? _shelf = 1;
  String? _author;
  List<String> _genres = ['Sci-fi', 'Classic'];
  List<String> _files = ['cover.png', 'chapter-01.txt'];
  bool _mail = true;
  bool _push = false;

  static const _authors = [
    'Le Guin',
    'Herbert',
    'Butler',
    'Asimov',
    'Atwood',
    'Calvino',
  ];
  static const _allGenres = [
    'Sci-fi',
    'Classic',
    'Fantasy',
    'Mystery',
    'Poetry',
    'Travel',
  ];

  @override
  void dispose() {
    for (final c in [_query, _secret, _site, _weight]) {
      c.dispose();
    }
    _code.dispose();
    _full.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    final c = PixelTheme.of(context).colors;
    final words = PixelTheme.of(context).textTheme;
    Widget cell(String title, Widget child) => SizedBox(
      width: grid.art(150),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: words.caption.copyWith(color: c.textFaint)),
          const PixelGapY(3),
          child,
        ],
      ),
    );
    Widget row(String title, List<Widget> cells) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: words.title.copyWith(color: c.text)),
        const PixelGapY(4),
        Wrap(spacing: grid.art(10), runSpacing: grid.art(8), children: cells),
        const PixelGapY(10),
      ],
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row('Search', [
          cell('Empty', const PixelSearchField(hintText: 'Title or author')),
          cell(
            'With words',
            PixelSearchField(controller: _query, onChanged: (_) {}),
          ),
          cell(
            'Labelled, off',
            const PixelSearchField(
              labelText: 'Shelf',
              hintText: 'Search the shelf',
              enabled: false,
            ),
          ),
        ]),
        row('Password', [
          cell(
            'Hidden',
            PixelPasswordField(labelText: 'Password', controller: _secret),
          ),
          cell(
            'Wrong',
            const PixelPasswordField(
              labelText: 'Password',
              errorText: 'At least 8 characters',
            ),
          ),
          cell(
            'Required, help',
            const PixelPasswordField(
              labelText: 'New password',
              helperText: 'Letters and figures',
              required: true,
            ),
          ),
        ]),
        row('Prefix and suffix', [
          cell(
            'Address',
            PixelTextField(
              labelText: 'Site',
              prefixText: 'https://',
              controller: _site,
            ),
          ),
          cell(
            'Weight',
            PixelTextField(
              labelText: 'Parcel',
              suffixText: 'kg',
              controller: _weight,
              keyboardType: TextInputType.number,
            ),
          ),
        ]),
        row('One-time code', [
          cell('Empty', const PixelOtpField(labelText: 'Code', length: 4)),
          cell('Typing', PixelOtpField(labelText: 'Code', controller: _code)),
          cell(
            'Hidden, wrong',
            PixelOtpField(
              labelText: 'Code',
              controller: _full,
              obscureText: true,
              errorText: 'That code has run out',
            ),
          ),
        ]),
        row('Number', [
          cell(
            'Copies 1 to 9',
            PixelNumberField(
              labelText: 'Copies',
              value: _copies,
              min: 1,
              max: 9,
              onChanged: (v) => setState(() => _copies = v),
            ),
          ),
          cell(
            'At its least',
            PixelNumberField(
              labelText: 'Shelf',
              value: _shelf,
              min: 1,
              onChanged: (v) => setState(() => _shelf = v),
            ),
          ),
          cell(
            'Off',
            const PixelNumberField(
              labelText: 'Pages',
              value: 320,
              onChanged: null,
            ),
          ),
        ]),
        row('Combobox and tags', [
          cell(
            'Combobox',
            PixelCombobox<String>(
              labelText: 'Author',
              hintText: 'Type a name',
              options: _authors,
              value: _author,
              onSelected: (a) => setState(() => _author = a),
            ),
          ),
          cell(
            'Tags',
            PixelTagInput<String>(
              labelText: 'Genres',
              hintText: 'Add a genre',
              values: _genres,
              options: _allGenres,
              onCreate: (w) => w.trim().isEmpty ? null : w.trim(),
              onChanged: (v) => setState(() => _genres = v),
            ),
          ),
          cell(
            'Tags, off',
            PixelTagInput<String>(
              labelText: 'Genres',
              values: const ['Poetry'],
              enabled: false,
              onChanged: (_) {},
            ),
          ),
        ]),
        row('Files and groups', [
          cell(
            'File box',
            PixelFileUpload(
              labelText: 'Attachments',
              message: const Text('Images or text, 5 MB at most'),
              buttonLabel: const Text('Choose files'),
              files: _files,
              onPressed: () => setState(
                () => _files = [..._files, 'page-${_files.length + 1}.txt'],
              ),
              onRemoved: (i) =>
                  setState(() => _files = [..._files]..removeAt(i)),
            ),
          ),
          cell(
            'File box, wrong',
            PixelFileUpload(
              labelText: 'Cover',
              buttonLabel: const Text('Choose a cover'),
              errorText: 'Too large',
              onPressed: () {},
            ),
          ),
          cell(
            'Checkbox group',
            PixelCheckboxGroup(
              legendText: 'Remind me',
              helperText: 'Change it any time',
              children: [
                PixelCheckbox(
                  value: _mail,
                  onChanged: (v) => setState(() => _mail = v!),
                  label: const Text('By mail'),
                ),
                PixelCheckbox(
                  value: _push,
                  onChanged: (v) => setState(() => _push = v!),
                  label: const Text('On this device'),
                ),
                PixelCheckbox(
                  value: true,
                  onChanged: null,
                  label: const Text('Weekly digest'),
                ),
              ],
            ),
          ),
        ]),
      ],
    );
  }
}
