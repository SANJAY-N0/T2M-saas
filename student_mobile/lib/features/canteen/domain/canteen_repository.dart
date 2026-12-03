import 'canteen.dart';

abstract interface class CanteenRepository {
  Future<List<Canteen>> getCanteens();

  Future<Canteen> getCanteen(int id);
}
