import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_application_2/menu/home_menu.dart';
import 'package:flutter_application_2/menu/feat_menu.dart';
import 'package:flutter_application_2/menu/profile_menu.dart';

class MainMenuController extends GetxController {
  final RxInt selectedIndex = 0.obs;

  void changePage(int index) {
    selectedIndex.value = index;
  }

  // 3 Menu Utama sesuai spesifikasi soal:
  // 1. Home (Katalog Makanan & Transaksi Pembelian)
  // 2. Feat (Daftar Klub Premier League - REST API)
  // 3. Profile (Desain UI/UX Identitas Pembuat Aplikasi)
  final List<Widget> listPages = [
    HomeMenu(),
    FeatMenu(),
    const ProfileMenu(),
  ];

  String get currentTitle {
    switch (selectedIndex.value) {
      case 0:
        return 'Katalog Makanan (Home)';
      case 1:
        return 'Premier League (Feat)';
      case 2:
        return 'Profil Pembuat (Profile)';
      default:
        return 'Aplikasi Kuliner & Bola';
    }
  }
}
