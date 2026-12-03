import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:flutter_application_2/main.dart';
import 'package:flutter_application_2/model/team_model.dart';
import 'package:flutter_application_2/model/food_model.dart';
import 'package:flutter_application_2/controller/transaction_controller.dart';
import 'package:flutter_application_2/controller/login_controller.dart';
import 'package:flutter_application_2/controller/profile_controller.dart';
import 'package:flutter_application_2/controller/cart_controller.dart';
import 'package:flutter_application_2/pages/mainmenu.dart';
import 'package:flutter_application_2/pages/transaction_page.dart';
import 'package:flutter_application_2/pages/cart_page.dart';
import 'package:flutter_application_2/menu/profile_menu.dart';

void main() {
  setUp(() {
    Get.reset();
  });

  testWidgets(
    'App renders Login Page with required components and empty initial fields',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();

      expect(find.text('Kuliner & Liga Inggris'), findsOneWidget);
      expect(find.text('Username'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
      expect(find.byIcon(Icons.visibility_off), findsNothing);

      final LoginController controller = Get.find<LoginController>();
      expect(controller.txtUsername.text, isEmpty);
      expect(controller.txtPassword.text, isEmpty);
    },
  );

  test(
    'TeamModel parses JSON correctly according to PDF model specification',
    () {
      const sampleJson = '''{
      "teams": [
        {
          "idTeam": "133604",
          "strTeam": "Arsenal",
          "strStadium": "Emirates Stadium",
          "strBadge": "https://r2.thesportsdb.com/images/media/team/badge/arsenal.png",
          "strDescriptionEN": "Arsenal Football Club"
        }
      ]
    }''';

      final model = premierLeagueModelFromJson(sampleJson);
      expect(model.teams.length, 1);
      expect(model.teams[0].strTeam, 'Arsenal');
      expect(model.teams[0].strStadium, 'Emirates Stadium');
      expect(
        model.teams[0].strBadge,
        'https://r2.thesportsdb.com/images/media/team/badge/arsenal.png',
      );
      expect(model.teams[0].strDescriptionEn, 'Arsenal Football Club');
    },
  );

  test('Transaction calculation formula matches PDF specification', () {
    final food = FoodModel(
      id: 1,
      nama: 'Nasi Goreng Spesial',
      harga: 25000,
      deskripsi: 'Nasi goreng bumbu rempah...',
      gambarUrl: 'assets/images/nasi_goreng.jpg',
    );

    final controller = TransactionController(food: food);

    // Beli 2 porsi
    controller.hitungRincian(2);

    // Subtotal = 25.000 x 2 = 50.000
    expect(controller.subtotal.value, 50000.0);
    // Diskon (10%) = 50.000 x 0.10 = 5.000
    expect(controller.diskon.value, 5000.0);
    // PPN (5%) = 50.000 x 0.05 = 2.500
    expect(controller.ppn.value, 2500.0);
    // Total Bayar = 50.000 - 5.000 + 2.500 = 47.500
    expect(controller.totalBayar.value, 47500.0);
  });

  testWidgets(
    'TransactionPage calculates and displays payment breakdown on Bayar',
    (WidgetTester tester) async {
      final food = FoodModel(
        id: 99,
        nama: 'Mie Goreng Spesial',
        harga: 15000,
        deskripsi: 'Mie lezat dengan bumbu gurih',
        gambarUrl: 'https://example.com/mie.png',
      );

      await tester.pumpWidget(
        GetMaterialApp(home: TransactionPage(food: food)),
      );
      await tester.pump();

      expect(find.text('Transaksi Pembelian'), findsOneWidget);
      expect(find.text('Mie Goreng Spesial'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '2');
      await tester.tap(find.text('Bayar'));
      await tester.pump();

      expect(find.text('Rincian Pembayaran'), findsOneWidget);
      expect(find.text('Subtotal'), findsOneWidget);
      expect(find.text('Diskon (10%)'), findsOneWidget);
      expect(find.text('PPN (5%)'), findsOneWidget);
      expect(find.text('Total Bayar'), findsOneWidget);
      expect(find.text('Rp 30.000'), findsOneWidget);
      expect(find.text('- Rp 3.000'), findsOneWidget);
      expect(find.text('Rp 1.500'), findsOneWidget);
      expect(find.text('Rp 28.500'), findsOneWidget);
    },
  );

  testWidgets(
    'MainMenuPage shows BottomNavigationBar (Home, Feat, Profile) and 5 food items with images',
    (WidgetTester tester) async {
      await tester.pumpWidget(GetMaterialApp(home: MainMenuPage()));
      await tester.pump();

      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Feat'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);

      expect(find.byType(ListView), findsWidgets);
      expect(find.byType(Image), findsWidgets);
      expect(find.text('Nasi Goreng Spesial'), findsOneWidget);
      expect(find.text('Rp 25.000'), findsOneWidget);
    },
  );

  testWidgets('Food can be added to cart and opened from the main menu', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(GetMaterialApp(home: MainMenuPage()));
    await tester.pump();

    await tester.tap(find.text('Nasi Goreng Spesial'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '2');
    await tester.ensureVisible(find.text('Tambah ke Keranjang'));
    await tester.tap(find.text('Tambah ke Keranjang'));
    await tester.pump();

    expect(CartController.to.quantityOf(1), 2);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Keranjang'));
    await tester.pumpAndSettle();

    expect(find.byType(CartPage), findsOneWidget);
    expect(find.text('Nasi Goreng Spesial'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
  });

  testWidgets(
    'ProfileMenu displays Foto Profil, Nama, Kelas/Absen, and Bio Singkat without edit or logout buttons',
    (WidgetTester tester) async {
      await tester.pumpWidget(const GetMaterialApp(home: ProfileMenu()));
      await tester.pump();

      final controller = Get.find<ProfileController>();
      expect(find.byType(CircleAvatar), findsOneWidget);
      expect(find.text(controller.nama), findsOneWidget);
      expect(
        find.text('${controller.kelas} / No. Absen ${controller.noAbsen}'),
        findsOneWidget,
      );
      expect(find.text('Bio Singkat'), findsOneWidget);
      expect(find.text(controller.bio), findsOneWidget);
      expect(find.text('Ubah Identitas Pembuat'), findsNothing);
      expect(find.text('Logout'), findsNothing);
    },
  );
}
