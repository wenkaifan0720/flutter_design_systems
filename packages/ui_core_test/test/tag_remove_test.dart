// testTagRemove on tag inputs drawn here.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/tag_remove.dart';

void main() {
  Widget app(Widget home) => WidgetsApp(
    color: const Color(0xFFFFFFFF),
    textStyle: const TextStyle(color: Color(0xFF101010), fontSize: 14),
    pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (context, _, _) => builder(context),
    ),
    home: RawTapTargetScope(targets: RawTapTargets.material, child: home),
  );

  Widget field(
    List<String> tags,
    ValueChanged<List<String>> onChanged,
    RawTagBuilder<String> tag,
  ) => RawTagInput<String>(
    values: tags,
    onChanged: onChanged,
    fieldBuilder: (context, field) => EditableText(
      controller: field.controller,
      focusNode: field.focusNode,
      style: const TextStyle(fontSize: 14),
      cursorColor: const Color(0xFF101010),
      backgroundCursorColor: const Color(0xFF101010),
    ),
    tagBuilder: tag,
    optionBuilder: (context, option, states) => Text(option),
    surfaceBuilder: (context, list) => list,
    layoutBuilder: (context, tags, field) => Padding(
      padding: const EdgeInsets.all(12),
      child: RawChipGroup(runSpacing: 24, children: [...tags, field]),
    ),
  );

  group('a button with a name', () {
    testTagRemove(
      app: app,
      field: (tags, onChanged) => field(
        tags,
        onChanged,
        (context, value, tag) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(value),
            RawTapTargetPadding(
              child: RawButton(
                onPressed: tag.onDeleted,
                semanticLabel: 'Remove $value',
                builder: (context, _, _) =>
                    const SizedBox.square(dimension: 14),
              ),
            ),
          ],
        ),
      ),
    );
  });

  group("a small button, and the tag's own action", () {
    testTagRemove(
      app: app,
      least: const Size(48, 32),
      field: (tags, onChanged) => field(
        tags,
        onChanged,
        (context, value, tag) => tag.withRemoveTarget(
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 20),
            child: Text(value),
          ),
          minSize: const Size(48, 32),
        ),
      ),
    );
  });
}
