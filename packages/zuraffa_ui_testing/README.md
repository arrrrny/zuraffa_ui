# zuraffa_ui_testing

Test-only harness for [`zuraffa_ui`](https://pub.dev/packages/zuraffa_ui):
contract-id finders, a slice-preview verifier and catalog test helpers.

Consumer apps and `zfa verify` import it from `dev_dependencies`:

```yaml
dev_dependencies:
  zuraffa_ui_testing: ^8.0.0-dev.66
```

```dart
import 'package:zuraffa_ui_testing/zuraffa_ui_testing.dart';
```

It is never a production dependency: everything here is built on
`flutter_test` and exists to assert the identified surface of `zuraffa_ui`
components from widget tests.
