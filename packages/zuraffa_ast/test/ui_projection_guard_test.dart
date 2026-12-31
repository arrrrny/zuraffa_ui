// #504: ProjectionGuard.audit must traverse Map/List values under
// structuralKeys, and the HTML marker source must cover
// <img>/<object>/<embed>/<style>/<form>/<base>/<link>/<meta> and the
// javascript:/data: URL schemes.
import 'package:test/test.dart';
import 'package:zuraffa_ast/zuraffa_ast.dart';

void main() {
  group('projection_guard: structuralKeys traversal and HTML markers', () {
    const guard = ProjectionGuard();

    Matcher violatesWithViolation() => throwsA(isA<ProjectionViolation>());

    test(
      'audit traverses a Map value under a structural key (reported payload)',
      () {
        // The exact payload from the issue: the whole bind subtree used to be
        // skipped, so neither the script nor the password was ever scanned.
        expect(
          () => guard.audit(<String, Object?>{
            'bind': <String, Object?>{
              'evil': '<script>alert(1)</script>',
              'password': 'secret',
            },
          }),
          violatesWithViolation(),
        );
      },
    );

    test('audit scans the content of a Map value under a structural key', () {
      expect(
        () => guard.audit(<String, Object?>{
          'bind': <String, Object?>{'evil': '<script>alert(1)</script>'},
        }),
        violatesWithViolation(),
      );
    });

    test('audit scans a List value under a structural key', () {
      expect(
        () => guard.audit(<String, Object?>{
          'slotName': <Object?>['<img src="x.png" onerror="alert(1)">'],
        }),
        violatesWithViolation(),
      );
    });

    test('audit still exempts a String value under a structural key', () {
      // Negative control: encoded identity strings stay exempt.
      expect(
        () => guard.audit(<String, Object?>{
          'bind': 'encoded.identity.value',
          'slotName': 'another.encoded.key',
        }),
        returnsNormally,
      );
    });

    test('text rejects the previously unmarked HTML tags', () {
      for (final payload in <String>[
        '<img src="x.png" alt="pic">',
        '<object data="movie.swf">',
        '<embed src="movie.swf">',
        '<style>.a{color:red}</style>',
        '<form action="/submit">',
        '<base href="https://evil.test/">',
        '<link rel="stylesheet" href="x.css">',
        '<meta name="viewport" content="width=device-width">',
      ]) {
        expect(
          () => guard.text(payload, field: 'title'),
          throwsA(isA<ProjectionViolation>()),
          reason: payload,
        );
      }
    });

    test('audit rejects javascript: and data: URL schemes', () {
      for (final payload in <String>[
        'javascript:alert(1)',
        'JaVaScRiPt:alert(1)',
        'data:text/plain;base64,aGVsbG8=',
        'x=data:text/html;base64,PHNjcmlwdD5hbGVydCgxKTwvc2NyaXB0Pg==',
      ]) {
        expect(
          () => guard.audit(<String, Object?>{'text': payload}),
          violatesWithViolation(),
          reason: payload,
        );
      }
    });

    test(
      'rejects javascript:/data: schemes split by browser-stripped controls',
      () {
        // WHATWG URL strips ASCII tab/newline/CR before scheme parsing, so
        // `java\nscript:` is parsed as `javascript:` by a browser. The marker
        // used to match a contiguous literal and missed these; both gates must
        // refuse them, and the fix must leave benign text and the `metadata:`
        // word intact.
        for (final payload in <String>[
          'java\nscript:alert(1)',
          'java\tscript:alert(1)',
          'java\rscript:alert(1)',
          'java\n\tscript:alert(1)',
          'd\nata:text/html;base64,PHNjcmlwdD5hbGVydCgxKTwvc2NyaXB0Pg==',
          'd\rata:text/html;base64,PHNjcmlwdD5hbGVydCgxKTwvc2NyaXB0Pg==',
          'da\rta:text/html;base64,PHNjcmlwdD5hbGVydCgxKTwvc2NyaXB0Pg==',
        ]) {
          expect(
            () => guard.audit(<String, Object?>{'text': payload}),
            violatesWithViolation(),
            reason: 'audit: $payload',
          );
          expect(
            () => guard.text(payload, field: 'title'),
            throwsA(isA<ProjectionViolation>()),
            reason: 'text: $payload',
          );
        }
        expect(
          guard.text('metadata: version 2', field: 'title'),
          'metadata: version 2',
        );
        expect(guard.text('plain text', field: 'title'), 'plain text');
      },
    );

    test('text does not treat the word "metadata:" as a data: scheme', () {
      // The scheme boundary must not fire on the substring inside "metadata:".
      expect(
        guard.text('metadata: version 2', field: 'title'),
        'metadata: version 2',
      );
      expect(
        () => guard.audit(<String, Object?>{'text': 'metadata: version 2'}),
        returnsNormally,
      );
    });

    test('audit accepts benign content and ordinary traversal', () {
      expect(
        () => guard.audit(<String, Object?>{
          'text': 'hello world',
          'bind': 'encoded.identity.value',
          'children': <Object?>[
            <String, Object?>{'text': 'plain'},
          ],
        }),
        returnsNormally,
      );
      expect(guard.text('<b>bold</b> ok', field: 'title'), 'bold ok');
    });
  });
}
