import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_application_2/controller/cart_controller.dart';
import 'package:flutter_application_2/model/cart_item_model.dart';
import 'package:flutter_application_2/model/price_breakdown.dart';
import 'package:flutter_application_2/pages/checkout_page.dart';
import 'package:flutter_application_2/widgets/food_image.dart';

/// Tokopedia-style shopping cart page with select-all, per-item checkboxes,
/// quantity steppers, live price/discount/PPN preview, and checkout action.
class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  static const Color _tokopediaGreen = Color(0xFF00AA5B);
  final CartController controller = CartController.to;
  bool _showBreakdownPreview = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Keranjang'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.items.isEmpty) {
          return _EmptyCartState(onBrowseCatalog: () => Get.back());
        }

        final breakdown = controller.selectedBreakdown;
        final selectedQty = controller.selectedTotalQuantity;
        final hasSelected = controller.hasSelectedItems;

        return Column(
          children: [
            _SelectAllBar(
              totalItems: controller.items.length,
              isAllSelected: controller.isAllSelected,
              hasSelectedItems: hasSelected,
              onToggleAll: controller.toggleSelectAll,
              onRemoveSelected: controller.removeSelectedItems,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _StoreHeader(),
                          const Divider(height: 16),
                          for (var i = 0; i < controller.items.length; i++) ...[
                            _CartItemRow(
                              item: controller.items[i],
                              onToggleSelect: () => controller
                                  .toggleItemSelection(controller.items[i].food.id),
                              onIncrement: () => controller
                                  .incrementQuantity(controller.items[i].food.id),
                              onDecrement: () => controller
                                  .decrementQuantity(controller.items[i].food.id),
                              onRemove: () => controller
                                  .removeItem(controller.items[i].food.id),
                            ),
                            if (i < controller.items.length - 1)
                              const Divider(height: 16, indent: 14, endIndent: 14),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _CartBottomSummaryBar(
              breakdown: breakdown,
              selectedQuantity: selectedQty,
              hasSelectedItems: hasSelected,
              showBreakdownPreview: _showBreakdownPreview,
              onTogglePreview: () {
                setState(() {
                  _showBreakdownPreview = !_showBreakdownPreview;
                });
              },
              onCheckout: hasSelected
                  ? () => Get.to(() => CheckoutPage())
                  : null,
            ),
          ],
        );
      }),
    );
  }
}

class _EmptyCartState extends StatelessWidget {
  final VoidCallback onBrowseCatalog;

  const _EmptyCartState({required this.onBrowseCatalog});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 76,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'Wah, keranjang belanjamu kosong',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Yuk, pilih makanan favoritmu dari katalog untuk di-checkout!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: onBrowseCatalog,
              style: ElevatedButton.styleFrom(
                backgroundColor: _CartPageState._tokopediaGreen,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Mulai Belanja',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectAllBar extends StatelessWidget {
  final int totalItems;
  final bool isAllSelected;
  final bool hasSelectedItems;
  final ValueChanged<bool?> onToggleAll;
  final VoidCallback onRemoveSelected;

  const _SelectAllBar({
    required this.totalItems,
    required this.isAllSelected,
    required this.hasSelectedItems,
    required this.onToggleAll,
    required this.onRemoveSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 0.5,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            Checkbox(
              value: isAllSelected,
              activeColor: _CartPageState._tokopediaGreen,
              onChanged: onToggleAll,
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => onToggleAll(!isAllSelected),
                child: Text(
                  'Pilih Semua ($totalItems)',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            if (hasSelectedItems)
              TextButton(
                onPressed: onRemoveSelected,
                child: Text(
                  'Hapus',
                  style: TextStyle(
                    color: Colors.red.shade600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StoreHeader extends StatelessWidget {
  const _StoreHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F8F0),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(
              Icons.storefront,
              size: 16,
              color: _CartPageState._tokopediaGreen,
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'Kuliner Nusantara Official',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(width: 4),
          const Icon(
            Icons.verified,
            size: 15,
            color: _CartPageState._tokopediaGreen,
          ),
        ],
      ),
    );
  }
}

class _CartItemRow extends StatelessWidget {
  final CartItemModel item;
  final VoidCallback onToggleSelect;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  const _CartItemRow({
    required this.item,
    required this.onToggleSelect,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: item.isSelected,
            activeColor: _CartPageState._tokopediaGreen,
            onChanged: (_) => onToggleSelect(),
          ),
          FoodImage(
            imageUrl: item.food.gambarUrl,
            width: 68,
            height: 68,
            borderRadius: 8,
            fallbackIconSize: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.food.nama,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        item.food.formattedHarga,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F8F0),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Diskon 10%',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: _CartPageState._tokopediaGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          PriceBreakdown.formatRupiah(
                            item.totalHarga.toDouble(),
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Hapus barang',
                        onPressed: onRemove,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 32,
                          minHeight: 32,
                        ),
                        icon: Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      _QuantityStepper(
                        quantity: item.quantity,
                        onDecrement: onDecrement,
                        onIncrement: onIncrement,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _QuantityStepper({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    final canDecrement = quantity > 1;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: canDecrement ? onDecrement : null,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Icon(
                Icons.remove,
                size: 16,
                color: canDecrement
                    ? _CartPageState._tokopediaGreen
                    : Colors.grey.shade400,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '$quantity',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          InkWell(
            onTap: onIncrement,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(8),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Icon(
                Icons.add,
                size: 16,
                color: _CartPageState._tokopediaGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CartBottomSummaryBar extends StatelessWidget {
  final PriceBreakdown breakdown;
  final int selectedQuantity;
  final bool hasSelectedItems;
  final bool showBreakdownPreview;
  final VoidCallback onTogglePreview;
  final VoidCallback? onCheckout;

  const _CartBottomSummaryBar({
    required this.breakdown,
    required this.selectedQuantity,
    required this.hasSelectedItems,
    required this.showBreakdownPreview,
    required this.onTogglePreview,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasSelectedItems) ...[
                InkWell(
                  onTap: onTogglePreview,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Estimasi Ringkasan ($selectedQuantity barang)',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Icon(
                        showBreakdownPreview
                            ? Icons.keyboard_arrow_down
                            : Icons.keyboard_arrow_up,
                        size: 18,
                        color: Colors.grey.shade700,
                      ),
                    ],
                  ),
                ),
                if (showBreakdownPreview) ...[
                  const SizedBox(height: 8),
                  _PreviewRow(
                    label: 'Subtotal Harga',
                    value: PriceBreakdown.formatRupiah(breakdown.subtotal),
                  ),
                  const SizedBox(height: 4),
                  _PreviewRow(
                    label: 'Diskon (10%)',
                    value: '- ${PriceBreakdown.formatRupiah(breakdown.diskon)}',
                    valueColor: Colors.green.shade700,
                  ),
                  const SizedBox(height: 4),
                  _PreviewRow(
                    label: 'PPN (5%)',
                    value: PriceBreakdown.formatRupiah(breakdown.ppn),
                  ),
                ],
                const Divider(height: 16),
              ],
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Total Bayar',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          hasSelectedItems
                              ? PriceBreakdown.formatRupiah(
                                  breakdown.totalBayar,
                                )
                              : 'Rp 0',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: onCheckout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _CartPageState._tokopediaGreen,
                        disabledBackgroundColor: Colors.grey.shade300,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                      ),
                      child: Text(
                        hasSelectedItems
                            ? 'Checkout ($selectedQuantity)'
                            : 'Checkout',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _PreviewRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
