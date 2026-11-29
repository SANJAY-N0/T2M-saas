import '../../core/utils/money_formatter.dart';

/// Immutable value object. Backend stores paise as integers; we keep that
/// invariant across the whole app and format only at the edge.
class Money {
  const Money(this.paise);

  final int paise;

  Money operator +(Money other) => Money(paise + other.paise);

  Money operator *(int factor) => Money(paise * factor);

  String get formatted => MoneyFormatter.inr(paise);

  @override
  bool operator ==(Object other) => other is Money && other.paise == paise;

  @override
  int get hashCode => paise.hashCode;

  @override
  String toString() => formatted;
}
