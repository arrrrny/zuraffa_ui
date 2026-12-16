// #196: the document schema-version policy runs pure-Dart, without Flutter.
//
// Ported from zuraffa_ui's test/schema/ui_screen_schema_validation_test.dart.
import 'package:test/test.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart';

void main() {
  group('UiScreenSchemaVersion', () {
    test(
      'the v8 document schema is current, and v1 documents stay readable',
      () {
        expect(UiScreenSchemaVersion.current, 8);
        expect(UiScreenSchemaVersion.minimum, 1);
        expect(UiScreenSchemaVersion.legacyV7, 1);
        expect(UiScreenSchemaVersion.supports(1), isTrue);
        expect(UiScreenSchemaVersion.supports(8), isTrue);
        expect(UiScreenSchemaVersion.supports(0), isFalse);
        expect(UiScreenSchemaVersion.supports(9), isFalse);
      },
    );

    test(
      'negotiate names the version, the range and a machine-readable code',
      () {
        final violations = UiScreenSchemaVersion.negotiate(9);
        expect(violations, hasLength(1));
        expect(violations.single.path, '/schemaVersion');
        expect(violations.single.actual, '9');
        expect(violations.single.expected, contains('1..8'));
        expect(violations.single.code, 'unsupported_schema_version');
      },
    );

    test('negotiate rejects a non-integer version instead of casting', () {
      expect(
        UiScreenSchemaVersion.negotiate(8.0).single.code,
        'invalid_schema_version',
      );
      expect(
        UiScreenSchemaVersion.negotiate('8').single.code,
        'invalid_schema_version',
      );
      expect(
        UiScreenSchemaVersion.negotiate(null).single.code,
        'missing_schema_version',
      );
    });
  });
}
