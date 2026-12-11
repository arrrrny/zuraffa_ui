// Deterministic, dependency-free digests for slice-preview evidence.
//
// Receipts must be comparable across agent candidates: the same inputs have
// to produce the same hash on every machine, and any changed input has to
// change it. `dart:convert` has no hash function, and pulling a crypto
// package in for a comparison token would be a dependency the UI package
// does not otherwise need, so this file defines one canonical encoding and
// one 32-bit FNV-1a digest over it.
//
// The digest is 32-bit on purpose: it stays exactly representable on the web
// (the package targets browsers as well as native), where a 64-bit literal
// cannot be.

import 'dart:convert';

/// Encodes [value] canonically: map entries are sorted by key, lists keep
/// their order, and every scalar uses its JSON form.
///
/// Two values that differ only in map insertion order encode identically;
/// two values that differ in any content encode differently.
String canonicalJson(Object? value) => jsonEncode(_canonicalize(value));

Object? _canonicalize(Object? value) {
  if (value is Map) {
    final entries = value.entries.toList()
      ..sort((a, b) => '${a.key}'.compareTo('${b.key}'));
    return <String, Object?>{
      for (final entry in entries) '${entry.key}': _canonicalize(entry.value),
    };
  }
  if (value is Iterable) {
    return value.map(_canonicalize).toList();
  }
  if (value is num || value is bool || value == null || value is String) {
    return value;
  }
  return '$value';
}

/// The 32-bit FNV-1a digest of [input]'s UTF-8 bytes, as 8 lowercase hex
/// digits.
///
/// It is a stable comparison token, not a cryptographic hash: it exists to
/// prove two receipts describe the same inputs, never to authenticate them.
String stableDigest(String input) {
  var hash = 0x811c9dc5;
  const prime = 0x01000193;
  for (final byte in utf8.encode(input)) {
    hash ^= byte;
    hash = (hash * prime) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}
