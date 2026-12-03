import 'package:get/get.dart';
import 'package:flutter_application_2/model/cart_item_model.dart';
import 'package:flutter_application_2/model/food_model.dart';
import 'package:flutter_application_2/model/price_breakdown.dart';

/// Immutable snapshot created when selected cart items are checked out.
class CheckoutReceipt {
  final List<CartItemModel> items;
  final int totalQuantity;
  final PriceBreakdown breakdown;
  final String paymentMethod;

  const CheckoutReceipt({
    required this.items,
    required this.totalQuantity,
    required this.breakdown,
    required this.paymentMethod,
  });
}

/// Manages Tokopedia-style cart items, item selection, quantities, and checkout totals.
class CartController extends GetxController {
  static CartController get to => Get.isRegistered<CartController>()
      ? Get.find<CartController>()
      : Get.put(CartController());

  static const List<String> paymentMethods = [
    'QRIS',
    'Transfer Bank',
    'COD (Bayar di Tempat)',
  ];

  final RxList<CartItemModel> items = <CartItemModel>[].obs;
  final RxString selectedPaymentMethod = paymentMethods.first.obs;

  List<CartItemModel> get selectedItems =>
      items.where((item) => item.isSelected).toList();

  bool get isAllSelected =>
      items.isNotEmpty && items.every((item) => item.isSelected);

  bool get hasSelectedItems => items.any((item) => item.isSelected);

  int get totalCartQuantity =>
      items.fold(0, (sum, item) => sum + item.quantity);

  int get selectedTotalQuantity =>
      selectedItems.fold(0, (sum, item) => sum + item.quantity);

  double get selectedSubtotal =>
      selectedItems.fold(0.0, (sum, item) => sum + item.totalHarga);

  PriceBreakdown get selectedBreakdown =>
      PriceBreakdown.fromSubtotal(selectedSubtotal);

  int quantityOf(int foodId) {
    final index = items.indexWhere((item) => item.food.id == foodId);
    return index == -1 ? 0 : items[index].quantity;
  }

  void addItem(FoodModel food, {int quantity = 1}) {
    if (quantity <= 0) return;

    final index = items.indexWhere((item) => item.food.id == food.id);
    if (index != -1) {
      final existing = items[index];
      items[index] = existing.copyWith(
        quantity: existing.quantity + quantity,
        isSelected: true,
      );
    } else {
      items.add(
        CartItemModel(
          food: food,
          quantity: quantity,
          isSelected: true,
        ),
      );
    }
  }

  void incrementQuantity(int foodId) {
    final index = items.indexWhere((item) => item.food.id == foodId);
    if (index == -1) return;

    final current = items[index];
    items[index] = current.copyWith(quantity: current.quantity + 1);
  }

  void decrementQuantity(int foodId) {
    final index = items.indexWhere((item) => item.food.id == foodId);
    if (index == -1) return;

    final current = items[index];
    if (current.quantity <= 1) return;

    items[index] = current.copyWith(quantity: current.quantity - 1);
  }

  void removeItem(int foodId) {
    items.removeWhere((item) => item.food.id == foodId);
  }

  void toggleItemSelection(int foodId) {
    final index = items.indexWhere((item) => item.food.id == foodId);
    if (index == -1) return;

    final current = items[index];
    items[index] = current.copyWith(isSelected: !current.isSelected);
  }

  void toggleSelectAll([bool? value]) {
    final targetState = value ?? !isAllSelected;
    items.assignAll(
      items.map((item) => item.copyWith(isSelected: targetState)).toList(),
    );
  }

  void removeSelectedItems() {
    items.removeWhere((item) => item.isSelected);
  }

  void selectPaymentMethod(String method) {
    if (paymentMethods.contains(method)) {
      selectedPaymentMethod.value = method;
    }
  }

  /// Finalizes checkout for all checked items and removes them from the cart.
  CheckoutReceipt? checkoutSelectedItems() {
    final checked = selectedItems;
    if (checked.isEmpty) return null;

    final receipt = CheckoutReceipt(
      items: List<CartItemModel>.unmodifiable(checked),
      totalQuantity: selectedTotalQuantity,
      breakdown: selectedBreakdown,
      paymentMethod: selectedPaymentMethod.value,
    );

    items.removeWhere((item) => item.isSelected);
    return receipt;
  }

  void clearCart() {
    items.clear();
  }
}
