// 1.0.0: Fluent2Form's onSubmit is onSubmitted; dart fix renames it (form_submitted.dart.expect).
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

Widget form(VoidCallback save) =>
    Fluent2Form(onSubmit: save, child: const SizedBox());

VoidCallback? read(Fluent2Form form) => form.onSubmit;
