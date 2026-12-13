import 'package:equatable/equatable.dart';

import '../../../domain/entities/zakat_entities.dart';

class ZakatState extends Equatable {
  const ZakatState({
    this.currency = 'USD',
    this.nisabStandard = 'silver',
    this.waterSource = 'rain',
    this.nisab,
    this.result,
    this.ushrResult,
    this.calculating = false,
    this.errorMessage,
  });

  final String currency;
  final String nisabStandard;
  final String waterSource;
  final ZakatNisab? nisab;
  final ZakatResult? result;
  final UshrResult? ushrResult;
  final bool calculating;
  final String? errorMessage;

  /// Explicit copy; [errorMessage] and [nisab] are replaced as given so they
  /// can be cleared with `null`.
  ZakatState copyWith({
    String? currency,
    String? nisabStandard,
    String? waterSource,
    ZakatNisab? nisab,
    bool clearNisab = false,
    ZakatResult? result,
    UshrResult? ushrResult,
    bool? calculating,
    String? errorMessage,
  }) => ZakatState(
    currency: currency ?? this.currency,
    nisabStandard: nisabStandard ?? this.nisabStandard,
    waterSource: waterSource ?? this.waterSource,
    nisab: clearNisab ? null : (nisab ?? this.nisab),
    result: result ?? this.result,
    ushrResult: ushrResult ?? this.ushrResult,
    calculating: calculating ?? this.calculating,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [
    currency,
    nisabStandard,
    waterSource,
    nisab,
    result,
    ushrResult,
    calculating,
    errorMessage,
  ];
}
