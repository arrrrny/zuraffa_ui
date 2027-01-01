import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_ui/src/theme/theme.dart';

final RegExp _bearerPattern = RegExp(r'Bearer\s+\S+', caseSensitive: false);
final RegExp _secretPairPattern = RegExp(
  r'''\b(password|passwd|secret|token|api[_-]?key|authorization|credential)\b\s*[=:]\s*("[^"]*"|'[^']*'|\S+)''',
  caseSensitive: false,
);
final RegExp _tokenRunPattern = RegExp(r'[A-Za-z0-9_\-+/=]{16,}');
final RegExp _quotedDoublePattern = RegExp(r'"[^"\s]{16,}"');
final RegExp _quotedSinglePattern = RegExp(r"'[^'\s]{16,}'");

/// Redacts a [FieldViolation.actual] before it is rendered.
///
/// The actual value is raw wire content, so it can echo whatever the payload
/// carried. Masking is a best-effort heuristic, not a guarantee: bearer
/// credentials, secret-looking `key=value` / `key: value` pairs, token-length
/// runs and long quoted values are masked, and the text is truncated.
/// Anything shorter or shaped unlike a secret can still be rendered.
String redactBoundaryActual(String actual, {int maxLength = 160}) {
  final limit = maxLength < 0 ? 0 : maxLength;
  var redacted = actual
      .replaceAll(_bearerPattern, 'Bearer ***')
      .replaceAllMapped(_secretPairPattern, (match) => '${match[1]}=***')
      .replaceAll(_tokenRunPattern, '***')
      .replaceAll(_quotedDoublePattern, '***')
      .replaceAll(_quotedSinglePattern, '***');
  if (redacted.length > limit) {
    redacted = '${redacted.substring(0, limit)}…';
  }
  return redacted;
}

/// A non-crashing diagnostic card for a failed v8 UI boundary decode.
///
/// Renders the structured [FieldViolation]s of a [BoundaryErr] in
/// debug/agent-preview mode ([agentPreview], or `kDebugMode`); in release it
/// degrades to a one-line message. It never renders the raw payload and
/// never throws, whatever it is given.
///
/// ```dart
/// switch (UiScreenBoundaryParser().parse(raw)) {
///   case BoundaryOk<UiScreenDocument>(:final value):
///     return UiScreenView(document: value);
///   case final BoundaryErr<UiScreenDocument> error:
///     return UiBoundaryErrorCard.fromBoundaryError(error);
/// }
/// ```
class UiBoundaryErrorCard extends StatelessWidget {
  /// Creates a card from already-extracted violations.
  const UiBoundaryErrorCard({
    super.key,
    required this.violations,
    this.targetType = 'UiScreenDocument',
    this.agentPreview = false,
    this.showDetails,
    this.maxViolations = 50,
  }) : assert(maxViolations >= 0, 'maxViolations must not be negative');

  /// Creates a card from a failed boundary result.
  factory UiBoundaryErrorCard.fromBoundaryError(
    BoundaryErr<Object?> error, {
    Key? key,
    bool agentPreview = false,
    bool? showDetails,
    int maxViolations = 50,
  }) {
    return UiBoundaryErrorCard(
      key: key,
      violations: error.violations,
      targetType: error.targetType,
      agentPreview: agentPreview,
      showDetails: showDetails,
      maxViolations: maxViolations,
    );
  }

  /// Every field violation the boundary reported.
  final List<FieldViolation> violations;

  /// The type the payload was decoded into.
  final String targetType;

  /// Whether this render is an agent preview (details shown outside debug).
  final bool agentPreview;

  /// Overrides the debug/agent-preview decision when non-null.
  final bool? showDetails;

  /// The maximum number of violations rendered before the rest are counted.
  final int maxViolations;

  /// Fallback palette used when no [ShadTheme] is in scope.
  static const Color _fallbackBackground = Color(0xFFFFF1F0);
  static const Color _fallbackAccent = Color(0xFFB42318);
  static const Color _fallbackText = Color(0xFF501313);

  @override
  Widget build(BuildContext context) {
    final scheme = ShadTheme.maybeOf(context)?.colorScheme;
    final accent = scheme?.destructive ?? _fallbackAccent;
    final background = scheme == null
        ? _fallbackBackground
        : Color.alphaBlend(
            accent.withValues(alpha: 0.08),
            scheme.background,
          );
    final text = scheme?.foreground ?? _fallbackText;
    final details = showDetails ?? (agentPreview || kDebugMode);
    final limit = maxViolations < 0 ? 0 : maxViolations;
    final shown = violations.take(limit).toList(growable: false);
    final hidden = violations.length - shown.length;
    return Semantics(
      container: true,
      label: 'UI boundary error for $targetType',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          border: Border(left: BorderSide(color: accent, width: 4)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: DefaultTextStyle(
            style: TextStyle(
              color: text,
              fontFamily: 'monospace',
              fontSize: 12,
              height: 1.4,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'UI boundary error ($targetType)',
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                if (!details)
                  Text(
                    '${violations.length} field '
                    'violation${violations.length == 1 ? '' : 's'} '
                    'hidden outside debug/agent-preview mode.',
                  )
                else if (violations.isEmpty)
                  const Text('No field violations were reported.')
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          for (final violation in shown)
                            _ViolationTile(violation: violation),
                          if (hidden > 0)
                            Text(
                              '… $hidden more '
                              'violation${hidden == 1 ? '' : 's'}',
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ViolationTile extends StatelessWidget {
  const _ViolationTile({required this.violation});

  final FieldViolation violation;

  @override
  Widget build(BuildContext context) {
    final code = violation.code;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            violation.path.isEmpty ? '/' : violation.path,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text('expected: ${violation.expected}'),
          Text('actual: ${redactBoundaryActual(violation.actual)}'),
          if (code != null) Text('code: $code'),
        ],
      ),
    );
  }
}
