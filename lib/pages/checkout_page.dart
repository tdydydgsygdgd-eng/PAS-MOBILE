import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_application_2/controller/cart_controller.dart';
import 'package:flutter_application_2/model/cart_item_model.dart';
import 'package:flutter_application_2/model/price_breakdown.dart';
import 'package:flutter_application_2/widgets/food_image.dart';
import 'package:flutter_application_2/widgets/payment_breakdown_card.dart';

/// Displays all selected cart items, payment method, and total breakdown
/// (Subtotal, Diskon 10%, PPN 5%, Total Tagihan) before payment confirmation.
class CheckoutPage extends StatelessWidget {
  CheckoutPage({super.key});

  static const Color tokopediaGreen = Color(0xFF00AA5B);
  final CartController controller = CartController.to;

  Future<void> _handlePayNow(BuildContext context) async {
    final receipt = controller.checkoutSelectedItems();
    if (receipt == null) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _CheckoutSuccessDialog(
        receipt: receipt,
        onFinish: () {
          Navigator.of(dialogContext).pop();
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        final selectedItems = controller.selectedItems;
        if (selectedItems.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_bag_outlined,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Tidak ada barang yang dipilih untuk checkout.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Get.back(),
                    child: const Text('Kembali ke Keranjang'),
                  ),
                ],
              ),
            ),
          );
        }

        final breakdown = controller.selectedBreakdown;
        final totalQty = controller.selectedTotalQuantity;

        return Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _StoreDeliveryBanner(),
                    const SizedBox(height: 10),
                    _OrderItemsCard(
                      items: selectedItems,
                      totalQty: totalQty,
                    ),
                    const SizedBox(height: 10),
                    _PaymentMethodCard(
                      selectedMethod: controller.selectedPaymentMethod.value,
                      onSelect: controller.selectPaymentMethod,
                    ),
                    const SizedBox(height: 10),
                    PaymentBreakdownCard(
                      breakdown: breakdown,
                      title: 'Ringkasan Belanja',
                      subtotalLabel: 'Total Harga ($totalQty Barang)',
                      totalLabel: 'Total Tagihan',
                      totalColor: tokopediaGreen,
                    ),
                  ],
                ),
              ),
            ),
            _CheckoutBottomBar(
              totalTagihan: breakdown.totalBayar,
              onPayNow: () => _handlePayNow(context),
            ),
          ],
        );
      }),
    );
  }
}

class _StoreDeliveryBanner extends StatelessWidget {
  const _StoreDeliveryBanner();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F8F0),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.local_shipping_outlined,
                color: CheckoutPage.tokopediaGreen,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pengiriman Instan',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Kuliner Nusantara Official • Estimasi 15-25 menit',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderItemsCard extends StatelessWidget {
  final List<CartItemModel> items;
  final int totalQty;

  const _OrderItemsCard({
    required this.items,
    required this.totalQty,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.storefront,
                  size: 18,
                  color: CheckoutPage.tokopediaGreen,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Pesanan ($totalQty Barang)',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 18),
            for (var i = 0; i < items.length; i++) ...[
              _CheckoutItemRow(item: items[i]),
              if (i < items.length - 1) const Divider(height: 18),
            ],
          ],
        ),
      ),
    );
  }
}

class _CheckoutItemRow extends StatelessWidget {
  final CartItemModel item;

  const _CheckoutItemRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FoodImage(
          imageUrl: item.food.gambarUrl,
          width: 56,
          height: 56,
          borderRadius: 8,
          fallbackIconSize: 24,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.food.nama,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${item.quantity} x ${item.food.formattedHarga}',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          PriceBreakdown.formatRupiah(item.totalHarga.toDouble()),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final String selectedMethod;
  final ValueChanged<String> onSelect;

  const _PaymentMethodCard({
    required this.selectedMethod,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Metode Pembayaran',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            for (final method in CartController.paymentMethods)
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => onSelect(method),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 4,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selectedMethod == method
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: selectedMethod == method
                            ? CheckoutPage.tokopediaGreen
                            : Colors.grey,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          method,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: selectedMethod == method
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutBottomBar extends StatelessWidget {
  final double totalTagihan;
  final VoidCallback onPayNow;

  const _CheckoutBottomBar({
    required this.totalTagihan,
    required this.onPayNow,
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
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Total Tagihan',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      PriceBreakdown.formatRupiah(totalTagihan),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: CheckoutPage.tokopediaGreen,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 46,
                child: ElevatedButton(
                  onPressed: onPayNow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CheckoutPage.tokopediaGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                  ),
                  child: const Text(
                    'Bayar Sekarang',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckoutSuccessDialog extends StatelessWidget {
  final CheckoutReceipt receipt;
  final VoidCallback onFinish;

  const _CheckoutSuccessDialog({
    required this.receipt,
    required this.onFinish,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 28,
              backgroundColor: Color(0xFFE8F8F0),
              child: Icon(
                Icons.check_circle,
                color: CheckoutPage.tokopediaGreen,
                size: 36,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Pembayaran Berhasil!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              '${receipt.totalQuantity} barang via ${receipt.paymentMethod}',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const Divider(height: 22),
            _ReceiptRow(
              label: 'Total Harga (${receipt.totalQuantity} Barang)',
              value: PriceBreakdown.formatRupiah(receipt.breakdown.subtotal),
            ),
            const SizedBox(height: 6),
            _ReceiptRow(
              label: 'Diskon (10%)',
              value:
                  '- ${PriceBreakdown.formatRupiah(receipt.breakdown.diskon)}',
              valueColor: Colors.green.shade700,
            ),
            const SizedBox(height: 6),
            _ReceiptRow(
              label: 'PPN (5%)',
              value: PriceBreakdown.formatRupiah(receipt.breakdown.ppn),
            ),
            const Divider(height: 18),
            _ReceiptRow(
              label: 'Total Dibayar',
              value: PriceBreakdown.formatRupiah(receipt.breakdown.totalBayar),
              isBold: true,
              valueColor: CheckoutPage.tokopediaGreen,
            ),
          ],
        ),
      ),
      actions: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onFinish,
            style: ElevatedButton.styleFrom(
              backgroundColor: CheckoutPage.tokopediaGreen,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Kembali ke Katalog'),
          ),
        ),
      ],
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;

  const _ReceiptRow({
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 15 : 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
