import 'cart.dart';

abstract interface class CartStorage {
  Future<Cart> read();
  Future<void> write(Cart cart);
}
