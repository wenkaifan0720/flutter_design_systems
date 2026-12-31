// The large parts as Polariscope draws them: they behave as in every design system.
@Tags(['alone'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/program.dart';
import 'package:ui_core_test/large_parts.dart';

void main() {
  // The colours are a shader's: without it nothing is lit.
  setUpAll(() async {
    programAsset = 'shaders/polariscope.frag';
    await warmUpPolariscope();
    expect(PolariscopeMaterial.isLoaded, isTrue);
  });
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) => PolariscopeApp(
        brightness: brightness,
        locale: locale,
        supportedLocales: RawWidgetsLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        home: child,
      ),
      // Nothing fills behind its knob.
      slideFillInset: null,
      slideToConfirm: (label, onConfirm) =>
          PolariscopeSlideToConfirm(label: label, onConfirm: onConfirm),
      holdToConfirm: (label, onConfirm) =>
          PolariscopeHoldToConfirm(label: label, onConfirm: onConfirm),
      mentions: (triggers, child) =>
          PolariscopeMentions(triggers: triggers, child: child),
      thumbnail: (images, index) =>
          PolariscopeThumbnail(images: images, index: index),
      board: (columns, onMove, canMove, itemBuilder) =>
          PolariscopeBoard<String>(
            columns: columns,
            labelOf: (item) => item,
            itemBuilder: itemBuilder,
            onMove: onMove,
            canMove: canMove,
          ),
      textField: (label, controller, suggestion) => PolariscopeTextField(
        label: label,
        controller: controller,
        suggestion: suggestion,
      ),
      textArea: (label, controller, suggestion) => PolariscopeTextField(
        label: label,
        controller: controller,
        minLines: 3,
        maxLines: 6,
        suggestion: suggestion,
      ),
      dataTable: (controller, detailBuilder) => PolariscopeDataTable<String>(
        controller: controller,
        cellBuilder: (context, row, column) =>
            Text(column.id == 'name' ? row : '40'),
        detailBuilder: detailBuilder,
        selectable: false,
      ),
      meter: (parts, total, freeLabel, formatValue, onActivePartChanged) =>
          PolariscopeMeter.parts(
            parts,
            semanticLabel: 'Storage',
            total: total,
            freeLabel: freeLabel,
            formatValue: formatValue,
            onActivePartChanged: onActivePartChanged,
          ),
    ),
    loadFonts: polariscopeLoadFonts,
  );
}
