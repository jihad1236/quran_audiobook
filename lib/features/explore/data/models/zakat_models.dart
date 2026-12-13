import '../../../../core/network/api_client.dart';
import '../../domain/entities/zakat_entities.dart';

class ZakatNisabModel extends ZakatNisab {
  const ZakatNisabModel({required super.goldValue, required super.silverValue});

  factory ZakatNisabModel.fromJson(Json json) => ZakatNisabModel(
    goldValue: (json['gold'] as Map)['monetary_value'] as num,
    silverValue: (json['silver'] as Map)['monetary_value'] as num,
  );
}

class ZakatResultModel extends ZakatResult {
  const ZakatResultModel({
    required super.aboveNisab,
    required super.zakatDueFormatted,
    required super.note,
  });

  factory ZakatResultModel.fromJson(Json json) => ZakatResultModel(
    aboveNisab: json['above_nisab'] == true,
    zakatDueFormatted: '${json['zakat_due_formatted']}',
    note: '${json['note']}',
  );
}

class UshrResultModel extends UshrResult {
  const UshrResultModel({required super.zakatDue, required super.rate});

  factory UshrResultModel.fromJson(Json json) => UshrResultModel(
    zakatDue: json['zakat_due'] as num,
    rate: '${json['rate']}',
  );
}
