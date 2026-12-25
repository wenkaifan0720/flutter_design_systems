# Form field in Streamline

A form field puts a label, a hint and an error message around one input.

**Use it** around each input in a form.

**Use instead:**

- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/streamline.md) for several boxes under one question.
- [Tooltip](https://wenkaifan0720.github.io/flutter_design_systems/docs/tooltip/streamline.md) for a hint about a button.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Name a project

An error lights the red jewel at the end of the window and shows the message and its icon under the field.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class NameProject extends StatefulWidget {
  const NameProject({super.key});
  @override
  State<NameProject> createState() => _NameProjectState();
}

class _NameProjectState extends State<NameProject> {
  bool tooShort = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 400),
    child: SingleChildScrollView(
      child: StreamlineTextField(
        label: 'Project name',
        helperText: 'For example, Field notes.',
        errorText: tooShort ? 'Use at least two letters.' : null,
        onChanged: (value) =>
            setState(() => tooShort = value.trim().length == 1),
      ),
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: NameProject()),
  ),
);
```

## Parameters

- `label`: The field's name, over its window.
- `helperText`: Help under the field.
- `errorText`: An error under the field; the red jewel at the window's end lights.
- `onChanged`: Called with the text as it changes.

API: [StreamlineTextField](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineTextField-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab into the name field, type and edit without leaving the field. Focus stays with the entry as the validation message changes.
- **Screen readers.** Read the label and help, then inspect the message after entering one letter.
- **Direction and type.** Check how the help and validation text wrap at phone width and 200% text. Switch to RTL to find the start of the field.
