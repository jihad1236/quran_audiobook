import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/zakat_entities.dart';
import '../models/zakat_models.dart';

abstract interface class ZakatRemoteDataSource {
  Future<ZakatNisabModel> fetchNisab(String currency);

  Future<ZakatResultModel> calculate(ZakatInput input);

  Future<UshrResultModel> calculateUshr(UshrInput input);
}

class ZakatRemoteDataSourceImpl implements ZakatRemoteDataSource {
  ZakatRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<ZakatNisabModel> fetchNisab(String currency) async =>
      ZakatNisabModel.fromJson(
        await _api.getJson(
          ApiEndpoints.zakatNisab,
          query: {'currency': currency},
        ),
      );

  @override
  Future<ZakatResultModel> calculate(ZakatInput input) async =>
      ZakatResultModel.fromJson(
        await _api.postJson(ApiEndpoints.zakatCalculate, {
          'currency': input.currency,
          'nisab_standard': input.nisabStandard,
          ...input.amounts,
        }),
      );

  @override
  Future<UshrResultModel> calculateUshr(UshrInput input) async =>
      UshrResultModel.fromJson(
        await _api.postJson(ApiEndpoints.zakatAgriculture, {
          'value': input.value,
          'water_source': input.waterSource,
        }),
      );
}
