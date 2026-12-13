import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/random_ayah_model.dart';

abstract interface class RandomAyahRemoteDataSource {
  Future<RandomAyahModel> fetchRandomAyah();
}

class RandomAyahRemoteDataSourceImpl implements RandomAyahRemoteDataSource {
  RandomAyahRemoteDataSourceImpl(this._api);

  final ApiClient _api;

  @override
  Future<RandomAyahModel> fetchRandomAyah() async => RandomAyahModel.fromJson(
    await _api.getJson(ApiEndpoints.randomAyah, cache: false),
  );
}
