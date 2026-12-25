# zuraffa_ast

The pure-Dart half of the zuraffa v8 UI AST: the document/node/patch wire API
(`UiScreenDocument`, `UiNode`, both patch frames, `ContractId`,
`IntentTemplate`, `LocalizationKey`/`LocalizationCatalog`, `ProjectionGuard`,
the `WireViolation`/`WireResult` vocabulary, `ZfaBreakpoint`).

```dart
import 'package:zuraffa_ast/zuraffa_ast.dart';

final document = UiScreenDocument.fromWire(wire).getOrThrow();
```

No Flutter dependency, so a headless consumer can run `dart test`. The
Flutter-bound theme tokens (`ZfaThemeTokens`, `ZfaResolvedStyle`) stay in
`zuraffa_ui`, which re-exports every declaration here through its `ast.dart`;
`zuraffa_ui`'s `ast.dart` entrypoint is itself Flutter-free, and the theme
tokens are exported by its `zfa.dart`/`dynamic_ui.dart` instead (#199).
