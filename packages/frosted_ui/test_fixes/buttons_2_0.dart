import 'package:frosted_ui/frosted_ui.dart';

void main() {
  FrostedButton('Save', onPressed: () {});
  FrostedButton('Add', onPressed: () {}, icon: FrostedGlyph(RawGlyph.add));
  FrostedButton(onPressed: () {}, child: Text('Done'));
}
