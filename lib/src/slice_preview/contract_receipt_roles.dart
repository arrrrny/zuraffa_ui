// The semantic role names a contract receipt can carry (ZUI-016).
//
// They live apart from `ContractReceipt` so a surface that is not itself a
// test (the slice-preview receipt) can name a role without importing
// `flutter_test`.

/// The role names shared by the contract runner and its consumers.
abstract final class ContractReceiptRoles {
  /// A tap interaction.
  static const String tap = 'tap';

  /// A text entry.
  static const String enterText = 'enterText';

  /// A text assertion.
  static const String expectText = 'expectText';

  /// A visibility assertion.
  static const String expectVisible = 'expectVisible';

  /// The contract test itself.
  static const String test = 'test';
}
