import 'package:get/get.dart';
import 'package:flutter_application_2/model/food_model.dart';

class HomeController extends GetxController {
  // 5 Data dummy lokal sesuai lampiran pada PDF
  final RxList<FoodModel> foodList = <FoodModel>[
    FoodModel(
      id: 1,
      nama: 'Nasi Goreng Spesial',
      harga: 25000,
      deskripsi:
          'Nasi goreng bumbu rempah dengan telur mata sapi, ayam suwir, dan kerupuk.',
      gambarUrl: 'assets/images/nasi_goreng.jpg',
    ),
    FoodModel(
      id: 2,
      nama: 'Ayam Bakar Madu',
      harga: 30000,
      deskripsi:
          'Ayam bakar olesan madu murni lengkap dengan sambal terasi dan lalapan.',
      gambarUrl: 'assets/images/ayam_bakar_madu.jpg',
    ),
    FoodModel(
      id: 3,
      nama: 'Sate Ayam Madura',
      harga: 28000,
      deskripsi:
          '10 tusuk sate ayam daging pilihan dengan siraman bumbu kacang kental.',
      gambarUrl: 'assets/images/sate_ayam_madura.jpg',
    ),
    FoodModel(
      id: 4,
      nama: 'Mie Ayam Bakso',
      harga: 20000,
      deskripsi:
          'Mie kenyal dengan topping ayam kecap, sawi hijau, dan 2 butir bakso sapi.',
      gambarUrl: 'assets/images/mie_ayam_bakso.jpg',
    ),
    FoodModel(
      id: 5,
      nama: 'Es Teh Manis Jumbo',
      harga: 8000,
      deskripsi:
          'Minuman teh melati segar dengan gula asli dan es batu kristal.',
      gambarUrl: 'assets/images/es_teh_manis.jpg',
    ),
  ].obs;
}
