import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_application_2/controller/cart_controller.dart';
import 'package:flutter_application_2/model/food_model.dart';
import 'package:flutter_application_2/model/price_breakdown.dart';

class TransactionController extends GetxController {
  final FoodModel food;
  final TextEditingController jumlahController = TextEditingController(
    text: '1',
  );

  final RxDouble subtotal = 0.0.obs;
  final RxDouble diskon = 0.0.obs;
  final RxDouble ppn = 0.0.obs;
  final RxDouble totalBayar = 0.0.obs;
  final RxBool sudahDihitung = false.obs;

  TransactionController({required this.food});

  void hitungRincian(int qty) {
    final breakdown = PriceBreakdown.fromSubtotal(
      (food.harga * qty).toDouble(),
    );
    subtotal.value = breakdown.subtotal;
    diskon.value = breakdown.diskon;
    ppn.value = breakdown.ppn;
    totalBayar.value = breakdown.totalBayar;
    sudahDihitung.value = true;
  }

  void bayar() {
    final qty = int.tryParse(jumlahController.text.trim()) ?? 0;
    if (qty <= 0) {
      Get.snackbar(
        'Peringatan',
        'Jumlah makanan minimal 1',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }
    hitungRincian(qty);
  }

  void tambahKeKeranjang() {
    final qty = int.tryParse(jumlahController.text.trim()) ?? 0;
    if (qty <= 0) {
      Get.snackbar(
        'Peringatan',
        'Jumlah makanan minimal 1',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    CartController.to.addItem(food, quantity: qty);
    Get.snackbar(
      'Berhasil',
      '$qty ${food.nama} ditambahkan ke keranjang',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  static String formatRupiah(double nominal) =>
      PriceBreakdown.formatRupiah(nominal);

  @override
  void onClose() {
    jumlahController.dispose();
    super.onClose();
  }
}
