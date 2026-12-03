import 'package:flutter_application_2/model/food_model.dart';

/// Represents a single line item inside the shopping cart.
class CartItemModel {
  final FoodModel food;
  final int quantity;
  final bool isSelected;

  const CartItemModel({
    required this.food,
    this.quantity = 1,
    this.isSelected = true,
  });

  int get totalHarga => food.harga * quantity;

  CartItemModel copyWith({
    FoodModel? food,
    int? quantity,
    bool? isSelected,
  }) {
    return CartItemModel(
      food: food ?? this.food,
      quantity: quantity ?? this.quantity,
      isSelected: isSelected ?? this.isSelected,
    );
  }
}
