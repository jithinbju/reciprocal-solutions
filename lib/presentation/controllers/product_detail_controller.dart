import '../../data/models/product_model.dart';
import 'cart_controller.dart';

class ProductDetailController {
  ProductDetailController({
    required CartController cartController,
  }) : _cartController = cartController;

  final CartController _cartController;

  Future<void> addToCart(ProductModel product) async {
    await _cartController.addToCart(product);
  }
}

