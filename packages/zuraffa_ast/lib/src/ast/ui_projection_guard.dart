/// The privacy boundary of a projected v8 document (#167).
///
/// Scraped content is hostile: a title can carry an inline `<script>`, an
/// attribute can carry a `Set-Cookie` header, a URL can carry a session token
/// in its query, and a seller-supplied blurb can carry someone's email. Every
/// string that enters a document goes through this guard, and
/// [ProjectionGuard.audit] re-scans the finished wire document as a second,
/// independent gate: a projection that leaks a credential, a cookie, raw HTML
/// or unauthorized PII fails before it is returned.
///
/// The domain policy is the caller's. `allowedAttributeKeys` is the set of
/// attribute names a projection may carry (an allowlist, empty by default:
/// pass the app's own), and `structuralKeys` are the wire keys whose text is
/// encoded identity rather than content, exempt from the PII scan.
library;

/// A value that could not cross the projection boundary.
final class ProjectionViolation implements Exception {
  /// Creates a violation for [field].
  const ProjectionViolation({required this.field, required this.reason});

  /// The document field the value was destined for.
  final String field;

  /// Why it was refused.
  final String reason;

  @override
  String toString() => 'ProjectionViolation($field): $reason';
}

/// Sanitizes and audits every value a projection emits.
final class ProjectionGuard {
  /// Creates a guard.
  const ProjectionGuard({
    this.allowedAttributeKeys = const <String>{},
    this.structuralKeys = defaultStructuralKeys,
  });

  /// The attribute names a projection may carry into a document.
  ///
  /// An allowlist, not a denylist: an unknown key is dropped, so a page
  /// cannot smuggle an arbitrary personal field through `attributes`.
  final Set<String> allowedAttributeKeys;

  /// The wire keys that carry structural identity rather than content, and so
  /// are exempt from [audit]'s PII scan (their text is an encoded key).
  final Set<String> structuralKeys;

  /// The structural keys every v8 document uses.
  static const Set<String> defaultStructuralKeys = <String>{
    'bind',
    'compareAtBind',
    'contractId',
    'screenId',
    'entityType',
    'slotName',
    'nodeType',
    'intent',
    'collectionType',
    'interactiveType',
    'variant',
    'fit',
    'axis',
    'valueType',
  };

  static final RegExp _htmlTag = RegExp('<[^>]*>');
  static final RegExp _email = RegExp(
    r'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}',
  );
  // A phone needs phone-shaped context: an international `+` prefix or a
  // parenthesised area code. A bare digit run matched dates (`2026-12-13`)
  // and model numbers (`1234-5678-9012`) as phones.
  static final RegExp _phone = RegExp(
    r'(?:\+\d[\d\s().-]{7,}\d|\(\d{2,4}\)[\d\s.-]{6,}\d)',
  );
  // Candidate digit runs for a payment card; [_looksLikeCard] then applies
  // the length and Luhn checks, so a GTIN (13/14 digits, an allowlisted
  // attribute) is never mistaken for one.
  static final RegExp _cardCandidate = RegExp(r'\b(?:\d[ -]?){12,18}\d\b');
  static final RegExp _credentialHeader = RegExp(
    r'\b(authorization|set-cookie|cookie)\s*:[^\r\n]*',
    caseSensitive: false,
  );
  static final RegExp _bearer = RegExp(
    r'\bbearer\s+[A-Za-z0-9._~+/=-]+',
    caseSensitive: false,
  );
  static final RegExp _secretAssignment = RegExp(
    r'\b(password|passwd|api[_-]?key|secret|access[_-]?token|refresh[_-]?token)\s*=\s*[^\s&]+',
    caseSensitive: false,
  );
  static final RegExp _forbiddenMarker = RegExp(
    r'(<script|<!doctype|<html|set-cookie\s*:|authorization\s*:|bearer\s+[A-Za-z0-9])',
    caseSensitive: false,
  );

  /// Cleans free text: strips HTML markup and redacts PII and credentials.
  String text(String value, {required String field}) {
    var clean = value.replaceAll(_htmlTag, ' ');
    // The credential value is redacted before the header that names it, so
    // `Authorization: Bearer <token>` cannot leave the token behind.
    clean = clean.replaceAll(_bearer, '[redacted-credential]');
    clean = clean.replaceAll(_secretAssignment, '[redacted-credential]');
    clean = clean.replaceAll(_credentialHeader, '[redacted-credential]');
    clean = clean.replaceAll(_email, '[redacted-email]');
    clean = _redactNumbers(clean);
    clean = clean.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (_forbiddenMarker.hasMatch(clean)) {
      throw ProjectionViolation(
        field: field,
        reason: 'a credential or raw HTML survived sanitization',
      );
    }
    return clean;
  }

  /// [text] when [value] is non-null.
  String? optionalText(String? value, {required String field}) =>
      value == null ? null : text(value, field: field);

  /// A safe absolute URL: http(s) only, no user info, no query, no fragment.
  String url(String value, {required String field}) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.host.isEmpty) {
      throw ProjectionViolation(
        field: field,
        reason: 'not an absolute http(s) URL',
      );
    }
    final safe = Uri(
      scheme: uri.scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      path: uri.path,
    );
    return safe.toString();
  }

  /// The allowlisted, sanitized subset of [raw].
  Map<String, String> attributes(Map<String, String> raw) {
    final clean = <String, String>{};
    for (final entry in raw.entries) {
      final key = entry.key.toLowerCase();
      if (!allowedAttributeKeys.contains(key)) continue;
      final value = text(entry.value, field: 'attributes.$key');
      if (value.isEmpty) continue;
      clean[key] = value;
    }
    return Map<String, String>.unmodifiable(clean);
  }

  /// Throws [ProjectionViolation] when [wire] carries forbidden content.
  ///
  /// It is the second gate, run on the finished document: it walks every
  /// value, skips the [structuralKeys] whose text is encoded identity, and
  /// checks both keys and content for credentials, raw HTML and PII.
  void audit(Map<String, Object?> wire) {
    final stack = <Object?>[wire];
    while (stack.isNotEmpty) {
      final value = stack.removeLast();
      if (value is Map) {
        for (final entry in value.entries) {
          final key = '${entry.key}';
          if (_forbiddenKey(key)) {
            throw ProjectionViolation(
              field: key,
              reason: 'a forbidden field name reached the document',
            );
          }
          if (structuralKeys.contains(key)) continue;
          stack.add(entry.value);
        }
      } else if (value is List) {
        stack.addAll(value);
      } else if (value is String) {
        if (_forbiddenMarker.hasMatch(value) ||
            _email.hasMatch(value) ||
            _hasSensitiveNumber(value)) {
          throw ProjectionViolation(
            field: 'document',
            reason: 'forbidden content in "$value"',
          );
        }
      }
    }
  }

  static String _redactNumbers(String value) {
    final cards = value.replaceAllMapped(
      _cardCandidate,
      (match) => _looksLikeCard(match[0]!) ? '[redacted-number]' : match[0]!,
    );
    return cards.replaceAll(_phone, '[redacted-phone]');
  }

  static bool _hasSensitiveNumber(String value) =>
      _phone.hasMatch(value) ||
      _cardCandidate
          .allMatches(value)
          .any((match) => _looksLikeCard(match[0]!));

  /// A 15–19-digit run passing Luhn. GTIN (8/12/13/14), MPN and model numbers
  /// stay below the length floor, so allowlisted identifiers survive.
  static bool _looksLikeCard(String candidate) {
    final digits = candidate.replaceAll(RegExp('[^0-9]'), '');
    if (digits.length < 15 || digits.length > 19) return false;
    var sum = 0;
    var doubling = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var digit = digits.codeUnitAt(i) - 0x30;
      if (doubling) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      sum += digit;
      doubling = !doubling;
    }
    return sum % 10 == 0;
  }

  static bool _forbiddenKey(String key) {
    final lower = key.toLowerCase();
    return lower == 'cookie' ||
        lower == 'set-cookie' ||
        lower == 'setcookie' ||
        lower == 'authorization' ||
        lower == 'password' ||
        lower == 'apikey' ||
        lower == 'api_key' ||
        lower == 'secret' ||
        lower == 'access_token' ||
        lower == 'refresh_token';
  }
}
