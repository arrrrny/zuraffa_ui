/// Typed interpolation for declarative UI action templates (ZUI-007).
///
/// A dynamic node carries its action as raw wire JSON:
///
/// ```json
/// {
///   "kind": "delete_product",
///   "productId": "${item.id}",
///   "reason": "${ui:/deleteReason}"
/// }
/// ```
///
/// [UiActionTemplate.resolve] substitutes the `${…}` references against a
/// [UiActionContext] and returns the payload with its JSON types intact: a
/// reference that occupies the whole string yields the bound value as it is
/// (a map, a list, a number, a boolean, a date string, or null), and a
/// reference embedded in surrounding text is only accepted when it resolves
/// to a scalar. Nothing is stringified and re-parsed.
///
/// The raw interpolated map exists only at the trust boundary: it is the
/// input of the registered `fromWire` intent decoder, never the renderer's
/// property model. Unresolved references and type mismatches are reported as
/// [FieldViolation]s at the intent payload path and dispatch nothing.
library;

import 'package:flutter/foundation.dart' show immutable;
import 'package:zorphy_annotation/zorphy_annotation.dart';

/// The bound values one action template interpolates against.
///
/// Each namespace resolves a reference prefix:
///
/// * `item` and `param` are addressed by dot path (`${item.id}`,
///   `${param.sku}`); a numeric segment indexes a list (`${item.tags.0}`).
/// * `ui` and `store` are addressed by JSON pointer (`${ui:/deleteReason}`,
///   `${store:/cart/items/0/qty}`), RFC 6901 escapes included.
///
/// A namespace with an empty path (`${item}`) resolves to the whole map.
@immutable
class UiActionContext {
  /// Creates a context; every namespace defaults to empty.
  const UiActionContext({
    this.item = const <String, Object?>{},
    this.ui = const <String, Object?>{},
    this.store = const <String, Object?>{},
    this.param = const <String, Object?>{},
  });

  /// The current row/item the action was triggered from.
  final Map<String, Object?> item;

  /// UI-local state (form drafts, local params) by JSON pointer.
  final Map<String, Object?> ui;

  /// Store state by JSON pointer.
  final Map<String, Object?> store;

  /// Route/initial params by dot path.
  final Map<String, Object?> param;
}

/// The outcome of resolving a [UiActionTemplate].
@immutable
sealed class UiActionTemplateResult {
  const UiActionTemplateResult();
}

/// Every reference resolved: [payload] is ready for the intent decoder.
@immutable
final class UiActionTemplateOk extends UiActionTemplateResult {
  /// Creates a resolved result.
  const UiActionTemplateOk(this.payload);

  /// The interpolated intent payload.
  final Map<String, Object?> payload;
}

/// At least one reference did not resolve; [violations] names every failure.
@immutable
final class UiActionTemplateViolations extends UiActionTemplateResult {
  /// Creates a rejected result.
  const UiActionTemplateViolations(this.violations);

  /// Every violation found, in traversal order.
  final List<FieldViolation> violations;
}

/// A raw intent map from the wire, resolved against a [UiActionContext].
@immutable
class UiActionTemplate {
  /// Wraps [raw]; the map is read only after construction.
  const UiActionTemplate(this.raw);

  /// The raw intent template exactly as it arrived on the wire.
  final Map<String, Object?> raw;

  /// Interpolates every `${…}` reference in [raw] against [context].
  ///
  /// Never throws: unresolved references, malformed placeholders and type
  /// mismatches are collected as [FieldViolation]s with a JSON-pointer path
  /// into the intent payload (e.g. `/productId`, `/lines[0]/sku`). A result
  /// with any violation carries no payload.
  UiActionTemplateResult resolve(UiActionContext context) {
    final violations = <FieldViolation>[];
    final payload = _interpolateMap(raw, '', context, violations);
    if (violations.isNotEmpty) {
      return UiActionTemplateViolations(
        List<FieldViolation>.unmodifiable(
          violations,
        ),
      );
    }
    return UiActionTemplateOk(payload);
  }
}

/// The marker distinguishing "no such path" from a bound `null`.
const Object _unbound = _Unbound();

final class _Unbound {
  const _Unbound();
}

@immutable
final class _Reference {
  const _Reference({
    required this.namespace,
    required this.source,
    this.pointer,
    this.dotPath,
  });

  final String namespace;
  final String source;
  final String? pointer;
  final String? dotPath;
}

@immutable
final class _Segment {
  const _Segment.literal(this.literal) : reference = null;

  const _Segment.reference(this.reference) : literal = null;

  final String? literal;
  final _Reference? reference;
}

Map<String, Object?> _interpolateMap(
  Map<String, Object?> map,
  String path,
  UiActionContext context,
  List<FieldViolation> violations,
) {
  final out = <String, Object?>{};
  for (final entry in map.entries) {
    out[entry.key] = _interpolateValue(
      entry.value,
      '$path/${_pointerToken(entry.key)}',
      context,
      violations,
    );
  }
  return out;
}

List<Object?> _interpolateList(
  List<Object?> list,
  String path,
  UiActionContext context,
  List<FieldViolation> violations,
) => <Object?>[
  for (var i = 0; i < list.length; i++)
    _interpolateValue(list[i], '$path[$i]', context, violations),
];

Object? _interpolateValue(
  Object? value,
  String path,
  UiActionContext context,
  List<FieldViolation> violations,
) {
  if (value is String) {
    return _interpolateString(value, path, context, violations);
  }
  if (value is Map<String, Object?>) {
    return _interpolateMap(value, path, context, violations);
  }
  if (value is List) {
    return _interpolateList(value, path, context, violations);
  }
  return value;
}

Object? _interpolateString(
  String input,
  String path,
  UiActionContext context,
  List<FieldViolation> violations,
) {
  final segments = _segmentsOf(input, path, violations);
  if (segments == null) {
    return null;
  }
  // A lone reference keeps the bound value's type; embedded references can
  // only be stringified when they are scalars.
  final loneReference =
      segments.length == 1 && segments.single.reference != null;
  final buffer = StringBuffer();
  for (final segment in segments) {
    final reference = segment.reference;
    if (reference == null) {
      buffer.write(segment.literal);
      continue;
    }
    final resolved = _resolve(reference, context);
    if (identical(resolved, _unbound)) {
      violations.add(
        FieldViolation(
          path: path,
          expected: 'bound value',
          actual: 'unbound reference \${${reference.source}}',
          code: 'unbound_reference',
        ),
      );
      return null;
    }
    if (loneReference) {
      return resolved;
    }
    if (resolved is String || resolved is num || resolved is bool) {
      buffer.write(resolved);
    } else {
      violations.add(
        FieldViolation(
          path: path,
          expected: 'String, num or bool inside interpolated text',
          actual: _describe(resolved),
          code: 'interpolation_type_mismatch',
        ),
      );
      return null;
    }
  }
  return buffer.toString();
}

List<_Segment>? _segmentsOf(
  String input,
  String path,
  List<FieldViolation> violations,
) {
  final segments = <_Segment>[];
  var cursor = 0;
  while (cursor < input.length) {
    final start = input.indexOf(r'${', cursor);
    if (start < 0) {
      segments.add(_Segment.literal(input.substring(cursor)));
      break;
    }
    if (start > cursor) {
      segments.add(_Segment.literal(input.substring(cursor, start)));
    }
    final end = input.indexOf('}', start + 2);
    if (end < 0) {
      violations.add(
        FieldViolation(
          path: path,
          expected: r'closed ${…} placeholder',
          actual: 'unterminated placeholder',
          code: 'malformed_reference',
        ),
      );
      return null;
    }
    final reference = _parseReference(
      input.substring(start + 2, end),
      path,
      violations,
    );
    if (reference == null) {
      return null;
    }
    segments.add(_Segment.reference(reference));
    cursor = end + 1;
  }
  return segments;
}

_Reference? _parseReference(
  String source,
  String path,
  List<FieldViolation> violations,
) {
  final trimmed = source.trim();
  if (trimmed.isEmpty) {
    violations.add(
      FieldViolation(
        path: path,
        expected: r'non-empty ${…} reference',
        actual: 'empty reference',
        code: 'malformed_reference',
      ),
    );
    return null;
  }
  final colon = trimmed.indexOf(':');
  if (colon > 0) {
    final scheme = trimmed.substring(0, colon);
    final target = trimmed.substring(colon + 1);
    if (scheme == 'ui' || scheme == 'store') {
      if (!target.startsWith('/')) {
        violations.add(
          FieldViolation(
            path: path,
            expected: 'JSON pointer starting with /',
            actual: 'pointer for "$scheme" without a leading /',
            code: 'malformed_reference',
          ),
        );
        return null;
      }
      return _Reference(namespace: scheme, source: trimmed, pointer: target);
    }
  }
  final dot = trimmed.indexOf('.');
  final namespace = dot < 0 ? trimmed : trimmed.substring(0, dot);
  if (namespace == 'item' || namespace == 'param') {
    return _Reference(
      namespace: namespace,
      source: trimmed,
      dotPath: dot < 0 ? '' : trimmed.substring(dot + 1),
    );
  }
  violations.add(
    FieldViolation(
      path: path,
      expected: r'one of ${item.…}, ${ui:/…}, ${store:/…}, ${param.…}',
      actual: 'unknown namespace "$namespace"',
      code: 'unknown_reference_namespace',
    ),
  );
  return null;
}

Object? _resolve(_Reference reference, UiActionContext context) {
  final root = switch (reference.namespace) {
    'item' => context.item,
    'ui' => context.ui,
    'store' => context.store,
    'param' => context.param,
    _ => const <String, Object?>{},
  };
  final pointer = reference.pointer;
  if (pointer != null) {
    return _descend(root, pointer.substring(1).split('/'), unescape: true);
  }
  final dotPath = reference.dotPath;
  if (dotPath == null || dotPath.isEmpty) {
    return root;
  }
  return _descend(root, dotPath.split('.'), unescape: false);
}

Object? _descend(
  Object? root,
  List<String> tokens, {
  required bool unescape,
}) {
  var current = root;
  for (final rawToken in tokens) {
    final token = unescape
        ? rawToken.replaceAll('~1', '/').replaceAll('~0', '~')
        : rawToken;
    if (current is Map<String, Object?>) {
      if (!current.containsKey(token)) {
        return _unbound;
      }
      current = current[token];
    } else if (current is List) {
      final index = int.tryParse(token);
      if (index == null || index < 0 || index >= current.length) {
        return _unbound;
      }
      current = current[index];
    } else {
      return _unbound;
    }
  }
  return current;
}

String _describe(Object? value) =>
    value == null ? 'null' : '${value.runtimeType}';

String _pointerToken(String key) =>
    key.replaceAll('~', '~0').replaceAll('/', '~1');
