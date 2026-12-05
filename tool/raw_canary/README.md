# raw_canary

`lib/raw_types.dart` names every Raw type ui_core exports beside Flutter's widgets library, `material_ui` and
`cupertino_ui`. When one of them adds a type of the same name, an app that imports both meets an `ambiguous_import`
error, and so does this file. CI analyzes it on Flutter's beta and master channels every week and whenever ui_core
changes. `generate.sh` rewrites the list; CI fails when the committed list is out of date.
