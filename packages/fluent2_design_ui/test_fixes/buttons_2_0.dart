import 'package:fluent2_design_ui/fluent2_design_ui.dart';

void main() {
  Fluent2Button('Save', onPressed: () {});
  Fluent2Button('Add', onPressed: () {}, icon: Fluent2Icon(Fluent2Icons.add));
  Fluent2ToggleButton('Bold', value: true, onChanged: (_) {});
  Fluent2CompoundButton(
    'Send',
    secondary: Text('To the team'),
    onPressed: () {},
  );
  Fluent2MenuButton('Sort', onPressed: () {});
  Fluent2SplitButton('Publish', onPressed: () {}, actions: const []);
  Fluent2Button(onPressed: () {}, child: Text('Done'));
  Fluent2Button(onPressed: () {});
}
