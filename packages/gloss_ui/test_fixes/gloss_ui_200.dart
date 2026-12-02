import 'package:gloss_ui/gloss_ui.dart';

void parts() {
  GlossButton('Save', onPressed: () {});
  GlossSectionHeader('Week');
  GlossListTile(title: Text('Week'), trailingText: '3');
}
