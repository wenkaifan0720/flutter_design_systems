# Password field

A password field hides what is typed into it, and shows it when asked.

**Use it** for a password or another secret people keep.

**Use instead:**

- [One-time code](https://wenkaifan0720.github.io/flutter_design_systems/docs/one-time-code.md) for a code that is used once.
- [Text field](https://wenkaifan0720.github.io/flutter_design_systems/docs/text-field.md) for anything that need not be hidden.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another look: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/lacquer.md), [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/backlit.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/password-field/cupertino.md).

## Check your typing

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class CheckSecret extends StatefulWidget {
  const CheckSecret({super.key});

  @override
  State<CheckSecret> createState() => _CheckSecretState();
}

class _CheckSecretState extends State<CheckSecret> {
  bool entered = false;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AntPassword(
          labelText: 'Sample password',
          hintText: 'Any word',
          onChanged: (value) => setState(() => entered = value.isNotEmpty),
        ),
        const SizedBox(height: 12),
        Text(entered ? 'Sample entered' : 'Enter a sample word'),
      ],
    ),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: CheckSecret()),
  ),
);
```

## Parameters

- `controller`: Its text; its own when null.
- `labelText`: Its name, over it.
- `hintText`: What stands in it while it is empty.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `onChanged`: Called with the text at each change.
- `onSubmitted`: Called with the text when the reader is done with it.
- `enabled`: Whether it can be used.
- `hideOnBlur`: Whether the letters are dots again when the field loses the focus.
- `autofillHints`: What a password manager can fill in; take `AutofillHints.newPassword` where an account is made.

API: [AntPassword](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntPassword-class.html)

## Shared behaviour

- **Keyboard and focus.** Type in the field, then use Tab to reach the reveal action. Activate it again to conceal the word.
- **Screen readers.** The field has a password label and the reveal control has its own action name. Read the confirmation below without repeating the sample word.
- **Direction and type.** The field and its reveal action share the available width. Try a narrow page with RTL and larger type.
