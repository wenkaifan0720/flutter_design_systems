// The names studio_ui 0.3.0 renames that 2.0 keeps: field_words.dart calls them as before `dart fix --apply`,
// field_words.dart.expect as after. The field words' old names (label, hint, helper, error) are 2.0's Widget slots.
import 'package:studio_ui/studio_ui.dart';

void calls(BuildContext context) {
  final v13 = StudioHost(light: null, dark: null, child: const SizedBox());
  print(v13.light);
  print(v13.dark);
  final v15 = StudioStepProgress(steps: const [], current: 1);
  print(v15.current);
  print([v13, v15]);
}
