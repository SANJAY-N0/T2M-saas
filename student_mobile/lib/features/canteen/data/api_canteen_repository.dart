import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/canteen.dart';
import '../domain/canteen_repository.dart';

class ApiCanteenRepository implements CanteenRepository {
  const ApiCanteenRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Canteen>> getCanteens() async {
    final Map<String, dynamic> json = await _api.getJson(ApiEndpoints.canteens);
    final Object? rows = json['canteens'];
    if (rows is! List<dynamic>) return <Canteen>[];
    return rows
        .whereType<Map<String, dynamic>>()
        .map(Canteen.fromJson)
        .toList(growable: false);
  }

  @override
  Future<Canteen> getCanteen(int id) async {
    final Map<String, dynamic> json =
        await _api.getJson(ApiEndpoints.canteen(id));
    final Object? canteen = json['canteen'];
    if (canteen is! Map<String, dynamic>) {
      throw const FormatException('Malformed canteen response');
    }
    return Canteen.fromJson(canteen);
  }
}
