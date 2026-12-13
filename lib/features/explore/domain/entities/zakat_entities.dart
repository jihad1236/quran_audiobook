import 'package:equatable/equatable.dart';

/// Nisab thresholds expressed in the chosen currency.
class ZakatNisab extends Equatable {
  const ZakatNisab({required this.goldValue, required this.silverValue});

  final num goldValue;
  final num silverValue;

  @override
  List<Object?> get props => [goldValue, silverValue];
}

/// Inputs of the wealth calculator. [amounts] keys are the API field names
/// (`cash`, `gold_grams`, ...), only non-empty fields are present.
class ZakatInput extends Equatable {
  const ZakatInput({
    required this.currency,
    required this.nisabStandard,
    required this.amounts,
  });

  final String currency;
  final String nisabStandard;
  final Map<String, double> amounts;

  @override
  List<Object?> get props => [currency, nisabStandard, amounts];
}

class ZakatResult extends Equatable {
  const ZakatResult({
    required this.aboveNisab,
    required this.zakatDueFormatted,
    required this.note,
  });

  final bool aboveNisab;
  final String zakatDueFormatted;
  final String note;

  @override
  List<Object?> get props => [aboveNisab, zakatDueFormatted, note];
}

class UshrInput extends Equatable {
  const UshrInput({required this.value, required this.waterSource});

  final double value;

  /// `rain` or `irrigation`.
  final String waterSource;

  @override
  List<Object?> get props => [value, waterSource];
}

class UshrResult extends Equatable {
  const UshrResult({required this.zakatDue, required this.rate});

  final num zakatDue;
  final String rate;

  @override
  List<Object?> get props => [zakatDue, rate];
}
