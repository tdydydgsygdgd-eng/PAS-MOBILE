import 'package:flutter_application_2/model/price_breakdown.dart';

class FoodModel {
  final int id;
  final String nama;
  final int harga;
  final String deskripsi;
  final String gambarUrl;

  FoodModel({
    required this.id,
    required this.nama,
    required this.harga,
    required this.deskripsi,
    required this.gambarUrl,
  });

  String get formattedHarga => PriceBreakdown.formatRupiah(harga.toDouble());
}
